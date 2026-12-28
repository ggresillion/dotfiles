"""Print Zen's folder tree and tab names as JSON, for zen-paths.js.

Only folder names, custom tab names and hosts are printed: the session file also
holds full URLs, form data and page storage, which must not leave this script.
"""

import glob
import json
import os
import re
import struct
import sys
from urllib.parse import urlsplit

PROFILES = (
    "~/Library/Application Support/zen/Profiles/*/zen-sessions.jsonlz4",
    "~/.zen/*/zen-sessions.jsonlz4",
    "~/.config/zen/*/zen-sessions.jsonlz4",
)


def decompress(data):
    if data[:8] != b"mozLz40\0":
        raise ValueError("not a mozLz4 file")
    size = struct.unpack("<I", data[8:12])[0]
    out = bytearray()
    i, end = 12, len(data)

    def extended(length, i):
        if length == 15:
            while True:
                byte = data[i]
                i += 1
                length += byte
                if byte != 255:
                    break
        return length, i

    while i < end:
        token = data[i]
        literal, i = extended(token >> 4, i + 1)
        out += data[i : i + literal]
        i += literal
        if i >= end:
            break
        offset = data[i] | data[i + 1] << 8
        match, i = extended(token & 15, i + 2)
        match += 4
        start = len(out) - offset
        if offset >= match:
            out += out[start : start + match]
        else:
            chunk = bytes(out[start:])
            out += (chunk * (match // offset + 1))[:match]
    if len(out) != size:
        raise ValueError("truncated mozLz4 file")
    return bytes(out)


def ext_id(group_id):
    """Convert a group id the way Firefox does for tabs.Tab.groupId."""
    parts = re.fullmatch(r"(\d{13})-(\d{1,3})", group_id or "")
    return int(parts[1]) * 1000 + int(parts[2]) if parts else -1


def host(tab):
    entries = tab.get("entries") or []
    if not entries:
        return ""
    index = min(max(tab.get("index") or len(entries), 1), len(entries)) - 1
    return urlsplit(entries[index].get("url") or "").hostname or ""


def main():
    files = [f for p in PROFILES for f in glob.glob(os.path.expanduser(p))]
    if not files:
        sys.exit("no Zen session file")
    with open(max(files, key=os.path.getmtime), "rb") as f:
        session = json.loads(decompress(f.read()))
    folders = {
        ext_id(f["id"]): {"name": f.get("name") or "", "parent": ext_id(f.get("parentId"))}
        for f in session.get("folders", [])
    }
    tabs = [
        {
            "group": ext_id(t.get("groupId")),
            "pinned": bool(t.get("pinned")),
            "name": t.get("zenStaticLabel") or "",
            "host": host(t),
        }
        for t in session.get("tabs", [])
        if not t.get("zenIsEmpty")
    ]
    json.dump({"folders": folders, "tabs": tabs}, sys.stdout)


main()

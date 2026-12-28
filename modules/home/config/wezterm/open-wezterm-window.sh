#!/bin/bash

# Bound to Cmd+T in omniwm/init.luau.
# Opens a window in the running WezTerm. Without --no-auto-start, the CLI retries
# a dead socket for over 2s on a cold start before falling back to `open`.
/opt/homebrew/bin/wezterm cli --no-auto-start spawn --new-window --cwd "$HOME" >/dev/null 2>&1 ||
  /usr/bin/open -a WezTerm

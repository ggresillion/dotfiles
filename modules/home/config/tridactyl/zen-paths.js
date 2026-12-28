// Loaded in Tridactyl's background page by tridactylrc (jsb -r).
// Shows Zen's folder path as the tab title in completions (Work/Project/
// console) and moves between folders. Zen exposes each tab's folder as
// its groupId (-1 = none); names and nesting come from zen-paths.py.
(() => {
  const REFRESH_MS = 10000;
  // Kept across :source, so the wrapper never wraps itself.
  const query = tri.zen?.query ?? browser.tabs.query;
  let data = tri.zen?.data ?? { folders: {}, tabs: [] };
  let loadedAt = 0;
  let loading = null;

  const load = () => {
    if (loading) return loading;
    loadedAt = Date.now();
    loading = (async () => {
      try {
        const rc = await tri.native.getrcpath("unix");
        const script = rc.slice(0, rc.lastIndexOf("/")) + "/zen-paths.py";
        const res = await tri.native.run(`python3 '${script}'`);
        if (res.code !== 0) throw new Error(res.content);
        data = JSON.parse(res.content);
        tri.zen.data = data;
      } catch (e) {
        console.warn("zen-paths: keeping page titles", e);
      } finally {
        loading = null;
      }
    })();
    return loading;
  };

  const folderPath = id => {
    const names = [];
    for (let f = data.folders[id]; f && names.length < 20; f = data.folders[f.parent])
      names.unshift(f.name);
    return names;
  };

  const hostOf = url => {
    try {
      return new URL(url).hostname;
    } catch (_) {
      return "";
    }
  };

  const groupBy = (items, key) => {
    const groups = new Map();
    for (const item of items) {
      const k = key(item);
      if (!groups.has(k)) groups.set(k, []);
      groups.get(k).push(item);
    }
    return groups;
  };

  // The session has no extension tab id. Tabs keep their order within a folder,
  // so pair them by position; if the counts differ (session not saved yet),
  // only pair hosts that are unique on both sides.
  const customNames = tabs => {
    const names = new Map();
    const saved = groupBy(data.tabs, t => `${t.group} ${t.pinned}`);
    const live = groupBy(tabs, t => `${t.windowId} ${t.groupId} ${t.pinned}`);
    for (const group of live.values()) {
      group.sort((a, b) => a.index - b.index);
      const entries = saved.get(`${group[0].groupId} ${group[0].pinned}`) ?? [];
      group.forEach((tab, i) => {
        let entry = entries[i];
        if (entries.length !== group.length) {
          const host = hostOf(tab.url);
          const same = entries.filter(e => e.host === host);
          const unique = group.filter(t => hostOf(t.url) === host).length === 1;
          entry = host && unique && same.length === 1 ? same[0] : null;
        }
        if (entry?.name) names.set(tab.id, entry.name);
      });
    }
    return names;
  };

  const queryWithPaths = async (...args) => {
    const tabs = await query.apply(browser.tabs, args);
    // Lookups of the active tab (bookmarks, yanks) need the real page title.
    if (args[0]?.active !== undefined) return tabs;
    if (loadedAt === 0) await load();
    else if (Date.now() - loadedAt > REFRESH_MS) load();
    try {
      const names = customNames(await query.call(browser.tabs, {}));
      return tabs.map(tab => ({
        ...tab,
        title: [...folderPath(tab.groupId), names.get(tab.id) ?? tab.title].join("/"),
      }));
    } catch (e) {
      console.warn("zen-paths: keeping page titles", e);
      return tabs;
    }
  };

  const go = async where => {
    const tabs = await query.call(browser.tabs, { currentWindow: true, hidden: false });
    tabs.sort((a, b) => a.index - b.index);
    const n = tabs.length;
    const cur = tabs.findIndex(t => t.active);
    const folder = tabs[cur].groupId;
    const isFirst = t => tabs.find(u => u.groupId === t.groupId) === t;
    const otherFolder = t => t.groupId !== -1 && t.groupId !== folder && isFirst(t);
    const find = (step, ok) => {
      for (let k = 1; k < n; k++) {
        const tab = tabs[(cur + step * k + n) % n];
        if (ok(tab)) return tab;
      }
    };

    let target;
    if (where === "next") target = find(1, t => t.groupId === folder);
    else if (where === "prev") target = find(-1, t => t.groupId === folder);
    else if (where === "nextFolder") target = find(1, otherFolder);
    else if (where === "prevFolder") target = find(-1, otherFolder);
    else if (where === "parent" && folder !== -1) {
      if (loadedAt === 0) await load();
      // Skip ancestors that only hold subfolders: there is no tab to land on.
      let up = folder;
      do {
        up = data.folders[up]?.parent ?? -1;
        target = find(1, t => t.groupId === up);
      } while (!target && up !== -1);
    }
    if (target) await browser.tabs.update(target.id, { active: true });
  };

  tri.zen = { query, data, go };
  browser.tabs.query = queryWithPaths;
  load();
})();

export interface TabInfo {
  id: number;
  title: string;
  url: string;
  glyph: string;
  color: string;
  incognito: boolean;
  lastVisited: number;
}

export interface StoredTab {
  title: string;
  url: string;
  glyph: string;
  color: string;
  lastVisited?: number;
}

export interface PersistedTabs {
  tabs: StoredTab[];
  activeIndex: number;
}

export interface RestoredTabs {
  infos: TabInfo[];
  nextId: number;
}

export function parseStoredTabs(raw: string): StoredTab[] {
  if (raw.length === 0) {
    return [];
  }
  const parsed: StoredTab[] = JSON.parse(raw) as StoredTab[];
  return Array.isArray(parsed) ? parsed : [];
}

export function shouldRestoreTabs(stored: StoredTab[], untouched: boolean, startupMode: string): boolean {
  return stored.length > 0 && untouched && startupMode === 'restore';
}

export function buildRestoredTabs(stored: StoredTab[], startId: number, now: number = Date.now()): RestoredTabs {
  let nextId: number = startId;
  const infos: TabInfo[] = [];
  for (let i = 0; i < stored.length; i++) {
    const id: number = nextId;
    nextId = nextId + 1;
    const itemUrl: string = stored[i].url.length > 0 ? stored[i].url : '';
    let visited: number = now;
    const savedVisited: number | undefined = stored[i].lastVisited;
    if (savedVisited !== undefined && savedVisited > 0) {
      visited = savedVisited;
    }
    infos.push({
      id: id,
      title: stored[i].title,
      url: itemUrl,
      glyph: stored[i].glyph,
      color: stored[i].color,
      incognito: false,
      lastVisited: visited
    });
  }
  return { infos: infos, nextId: nextId };
}

export function normalizeActiveTabIndex(savedIdx: number, count: number): number {
  if (savedIdx < 0 || savedIdx >= count) {
    return 0;
  }
  return savedIdx;
}

export function serializeNormalTabs(tabs: TabInfo[], activeId: number): PersistedTabs {
  const stored: StoredTab[] = [];
  let activeIndex: number = 0;
  let normalCount: number = 0;
  for (let i = 0; i < tabs.length; i++) {
    const t: TabInfo = tabs[i];
    if (t.incognito) {
      continue;
    }
    if (t.id === activeId) {
      activeIndex = normalCount;
    }
    normalCount = normalCount + 1;
    stored.push({ title: t.title, url: t.url, glyph: t.glyph, color: t.color, lastVisited: t.lastVisited });
  }
  return { tabs: stored, activeIndex: activeIndex };
}

// 返回超过截止时间未访问的可关闭标签（始终保留当前活动标签和至少一个标签）
export function staleTabIds(tabs: TabInfo[], activeId: number, cutoff: number): number[] {
  const ids: number[] = [];
  if (tabs.length <= 1) {
    return ids;
  }
  for (let i = 0; i < tabs.length; i++) {
    const t: TabInfo = tabs[i];
    if (t.id === activeId || t.incognito) {
      continue;
    }
    if (t.lastVisited > 0 && t.lastVisited < cutoff) {
      ids.push(t.id);
    }
  }
  return ids;
}

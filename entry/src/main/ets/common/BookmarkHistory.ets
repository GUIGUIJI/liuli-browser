import { AppColors } from './AppColors';
import { hostOf } from './BrowserUtils';

export interface BookmarkExportItem {
  title: string;
  url: string;
}

export interface BookmarkExportFile {
  version?: number;
  bookmarks?: BookmarkExportItem[];
}

export interface FavItem {
  name: string;
  url: string;
  glyph: string;
  color: string;
}

export interface HistoryItem {
  title: string;
  url: string;
  time: string;
  color: string;
}

export const DEFAULT_BOOKMARKS: FavItem[] = [
  { name: 'Apple', url: 'https://www.apple.com', glyph: 'A', color: AppColors.SWATCH_1 },
  { name: 'GitHub', url: 'https://github.com', glyph: 'G', color: AppColors.SWATCH_2 },
  { name: 'Bilibili', url: 'https://www.bilibili.com', glyph: 'B', color: AppColors.SWATCH_3 },
  { name: '酷安', url: 'https://www.coolapk.com', glyph: '酷', color: AppColors.SWATCH_4 },
  { name: '华为开发者', url: 'https://developer.huawei.com', glyph: '华', color: AppColors.PALE_BLUE }
];

export const MAX_HISTORY_ITEMS: number = 300;

export const HISTORY_COLORS: string[] = [
  AppColors.HISTORY_PINK,
  AppColors.HISTORY_BLUE,
  AppColors.HISTORY_ORANGE,
  AppColors.HISTORY_PURPLE,
  AppColors.HISTORY_GREEN,
  AppColors.HISTORY_APRICOT
];

export function parseBookmarksStorage(raw: string): FavItem[] {
  if (raw.length === 0) {
    return [];
  }
  const parsed: FavItem[] = JSON.parse(raw) as FavItem[];
  return Array.isArray(parsed) ? parsed : [];
}

export function parseHistoryStorage(raw: string): HistoryItem[] {
  if (raw.length === 0) {
    return [];
  }
  const parsed: HistoryItem[] = JSON.parse(raw) as HistoryItem[];
  return Array.isArray(parsed) ? parsed : [];
}

export function serializeBookmarks(bookmarks: FavItem[]): string {
  const data: BookmarkExportItem[] = [];
  for (let i = 0; i < bookmarks.length; i++) {
    data.push({ title: bookmarks[i].name, url: bookmarks[i].url });
  }
  return JSON.stringify({ version: 1, bookmarks: data });
}

// 解析导入文件并按 URL 去重，只返回新增的书签
export function parseImportedBookmarks(text: string, existingBookmarks: FavItem[],
  titleResolver: (url: string) => string): FavItem[] {
  const raw: Object = JSON.parse(text) as Object;
  let list: BookmarkExportItem[] = [];
  if (Array.isArray(raw)) {
    list = raw as BookmarkExportItem[];
  } else {
    const obj: BookmarkExportFile = raw as BookmarkExportFile;
    if (obj.bookmarks !== undefined && Array.isArray(obj.bookmarks)) {
      list = obj.bookmarks;
    }
  }
  const existing: Set<string> = new Set<string>();
  for (let i = 0; i < existingBookmarks.length; i++) {
    existing.add(existingBookmarks[i].url);
  }
  const added: FavItem[] = [];
  for (let i = 0; i < list.length; i++) {
    const url: string = list[i] !== undefined && list[i].url !== undefined ? list[i].url : '';
    const title: string = list[i] !== undefined && list[i].title !== undefined ? list[i].title : '';
    const lower: string = url.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0) || existing.has(url)) {
      continue;
    }
    existing.add(url);
    const name: string = title.length > 0 ? title : titleResolver(url);
    added.push({
      name: name,
      url: url,
      glyph: name.substring(0, 1),
      color: HISTORY_COLORS[(existingBookmarks.length + added.length) % HISTORY_COLORS.length]
    });
  }
  return added;
}

export function addHistoryItem(history: HistoryItem[], url: string, title: string,
  time: string): HistoryItem[] {
  const item: HistoryItem = {
    title: title,
    url: url,
    time: time,
    color: HISTORY_COLORS[history.length % HISTORY_COLORS.length]
  };
  const rest: HistoryItem[] = history.filter((h: HistoryItem) => h.url !== url);
  rest.unshift(item);
  return rest.slice(0, MAX_HISTORY_ITEMS);
}

export function removeHistoryItem(history: HistoryItem[], idx: number): HistoryItem[] {
  if (idx < 0 || idx >= history.length) {
    return history;
  }
  const next: HistoryItem[] = [];
  for (let i = 0; i < history.length; i++) {
    if (i !== idx) {
      next.push(history[i]);
    }
  }
  return next;
}

export function removeHistoryByHost(history: HistoryItem[], host: string): HistoryItem[] {
  return history.filter((x: HistoryItem) => hostOf(x.url) !== host);
}

export function findBookmarkIndex(bookmarks: FavItem[], url: string): number {
  for (let i = 0; i < bookmarks.length; i++) {
    if (bookmarks[i].url === url) {
      return i;
    }
  }
  return -1;
}

export function filterBookmarks(bookmarks: FavItem[], query: string): FavItem[] {
  const q: string = query.trim().toLowerCase();
  if (q.length === 0) {
    return bookmarks;
  }
  return bookmarks.filter((b: FavItem) =>
    b.name.toLowerCase().indexOf(q) >= 0 || b.url.toLowerCase().indexOf(q) >= 0
  );
}

export function sortBookmarksByName(bookmarks: FavItem[]): FavItem[] {
  const arr: FavItem[] = bookmarks.slice();
  arr.sort((a: FavItem, b: FavItem) => {
    const an: string = a.name.toLowerCase();
    const bn: string = b.name.toLowerCase();
    if (an < bn) {
      return -1;
    }
    if (an > bn) {
      return 1;
    }
    return 0;
  });
  return arr;
}

export function moveBookmark(bookmarks: FavItem[], idx: number, to: number): FavItem[] {
  if (idx < 0 || to < 0 || idx >= bookmarks.length || to >= bookmarks.length) {
    return bookmarks;
  }
  const arr: FavItem[] = bookmarks.slice();
  const tmp: FavItem = arr[idx];
  arr[idx] = arr[to];
  arr[to] = tmp;
  return arr;
}

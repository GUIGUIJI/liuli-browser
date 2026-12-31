// 下载数据与路径工具：不依赖页面状态，供下载流程与下载列表复用

import { fileIo, fileUri } from '@kit.CoreFileKit';
import { joinPath } from './BrowserUtils';

export interface DownloadItem {
  id: string;
  name: string;
  percent: number;
  speed: string;
  status: string;
  path: string;
  error: string;
  url?: string;
}

// 判断目标文件是否已存在，或已被其他下载任务占用
function pathTaken(path: string, reserved?: Set<string>): boolean {
  if (reserved !== undefined && reserved.has(path)) {
    return true;
  }
  try {
    if (fileIo.accessSync(path)) {
      return true;
    }
  } catch (e) {
    // accessSync 查询失败时继续用 statSync 兜底
  }
  try {
    fileIo.statSync(path);
    return true;
  } catch (e) {
    return false;
  }
}

// 每次下载都生成带时间戳的新文件名，不再依赖能否探测到旧文件；仍冲突时继续加序号
export function uniqueDownloadPath(dir: string, name: string, stamp: string, reserved?: Set<string>): string {
  const dot: number = name.lastIndexOf('.');
  const stem: string = dot > 0 ? name.substring(0, dot) : name;
  const ext: string = dot > 0 ? name.substring(dot) : '';
  let seq: number = 1;
  let candidate: string = joinPath(dir, stem + '_' + stamp + ext);
  while (pathTaken(candidate, reserved)) {
    seq++;
    candidate = joinPath(dir, stem + '_' + stamp + '_' + seq.toString() + ext);
  }
  return candidate;
}

// 自选文件夹里的文件优先用持久化目录 URI 拼出公共文件 URI，其余走沙箱 URI
export function fileUriForDownload(folderUri: string, path: string): string {
  if (folderUri.length > 0) {
    try {
      const folderPath: string = new fileUri.FileUri(folderUri).path;
      const prefix: string = folderPath.endsWith('/') ? folderPath : folderPath + '/';
      if (path.indexOf(prefix) === 0) {
        const name: string = path.substring(prefix.length);
        const base: string = folderUri.endsWith('/') ? folderUri : folderUri + '/';
        return base + encodeURIComponent(name);
      }
    } catch (e) {
      // 目录 URI 失效时退回沙箱 URI 解析，由调用方决定后续打开方式
    }
  }
  return fileUri.getUriFromPath(path);
}


export function parseDownloadsStorage(raw: string): DownloadItem[] {
  if (raw.length === 0) {
    return [];
  }
  const parsed: DownloadItem[] = JSON.parse(raw) as DownloadItem[];
  if (!Array.isArray(parsed)) {
    return [];
  }
  return parsed.map((d: DownloadItem) => {
    if (d.status === 'downloading' || d.status === 'paused') {
      return {
        id: d.id, name: d.name, percent: d.percent, speed: '', status: 'failed',
        path: d.path, error: '应用上次退出，下载已中断，请重试', url: d.url
      };
    }
    return d;
  });
}

export function createDownloadRecord(id: string, name: string, url: string): DownloadItem {
  return {
    id: id,
    name: name,
    percent: 0,
    speed: '',
    status: 'downloading',
    path: '',
    error: '',
    url: url
  };
}

export function downloadsForStorage(downloads: DownloadItem[]): DownloadItem[] {
  // 进行中的任务也保留记录：应用被系统回收后重新打开可显示为可重试，而不是凭空消失
  return downloads.filter((d: DownloadItem) => d.id.length > 0);
}

export function updateDownloadProgress(downloads: DownloadItem[], id: string, pct: number,
  speed: string): DownloadItem[] {
  let changed: boolean = false;
  const next: DownloadItem[] = downloads.map((d: DownloadItem) => {
    if (d.id !== id) {
      return d;
    }
    if (d.status !== 'downloading' && d.status !== 'paused') {
      return d;
    }
    if (d.percent === pct && d.speed === speed) {
      return d;
    }
    changed = true;
    return { id: d.id, name: d.name, percent: pct, speed: speed, status: d.status, path: d.path, error: d.error, url: d.url };
  });
  return changed ? next : downloads;
}

export function setDownloadPath(downloads: DownloadItem[], id: string, path: string): DownloadItem[] {
  let changed: boolean = false;
  const next: DownloadItem[] = downloads.map((d: DownloadItem) => {
    if (d.id !== id) {
      return d;
    }
    if (d.path === path) {
      return d;
    }
    changed = true;
    return { id: d.id, name: d.name, percent: d.percent, speed: d.speed, status: d.status, path: path, error: d.error, url: d.url };
  });
  return changed ? next : downloads;
}

export function setDownloadStatus(downloads: DownloadItem[], id: string, status: string,
  error: string): DownloadItem[] {
  let changed: boolean = false;
  const next: DownloadItem[] = downloads.map((d: DownloadItem) => {
    if (d.id !== id) {
      return d;
    }
    if (d.status === 'canceled' && status !== 'canceled') {
      return d;
    }
    if (d.status === status && d.error === error && (status !== 'done' || d.percent === 100)) {
      return d;
    }
    changed = true;
    const pct: number = status === 'done' ? 100 : d.percent;
    return { id: d.id, name: d.name, percent: pct, speed: '', status: status, path: d.path, error: error, url: d.url };
  });
  return changed ? next : downloads;
}

export function removeDownloadRecord(downloads: DownloadItem[], id: string): DownloadItem[] {
  return downloads.filter((d: DownloadItem) => d.id !== id);
}

export function clearFinishedDownloadRecords(downloads: DownloadItem[]): DownloadItem[] {
  return downloads.filter((d: DownloadItem) => d.status === 'downloading' || d.status === 'paused');
}

export function filterDownloads(downloads: DownloadItem[], filter: string): DownloadItem[] {
  if (filter === 'downloading') {
    return downloads.filter((d: DownloadItem) => d.status === 'downloading' || d.status === 'paused');
  }
  if (filter === 'done') {
    return downloads.filter((d: DownloadItem) => d.status === 'done');
  }
  if (filter === 'failed') {
    return downloads.filter((d: DownloadItem) => d.status === 'failed' || d.status === 'canceled');
  }
  return downloads;
}


export function downloadModeText(mode: string): string {
  if (mode === 'folder') {
    return '自选文件夹';
  }
  if (mode === 'ask') {
    return '每次询问';
  }
  return '浏览器目录';
}

export function downloadSaveSummaryText(mode: string, folderLabel: string, dirPath: string): string {
  if (mode === 'ask') {
    return '每次下载时弹窗选择';
  }
  if (mode === 'folder') {
    const label: string = folderLabel.length > 0 ? folderLabel : '已选文件夹';
    return '文件管理可见 · ' + label;
  }
  return dirPath + ' · 仅本应用可见';
}

export function shouldUseChosenFolder(mode: string, folderUri: string): boolean {
  return mode === 'folder' && folderUri.length > 0;
}

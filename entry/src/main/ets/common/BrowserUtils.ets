// 基础纯函数工具：不依赖组件状态，便于单测与复用

export function hostOf(u: string): string {
  let s: string = u.trim();
  const sep: number = s.indexOf('://');
  if (sep >= 0) {
    s = s.substring(sep + 3);
  }
  let cut: number = s.length;
  const slash: number = s.indexOf('/');
  const query: number = s.indexOf('?');
  const hash: number = s.indexOf('#');
  if (slash >= 0 && slash < cut) {
    cut = slash;
  }
  if (query >= 0 && query < cut) {
    cut = query;
  }
  if (hash >= 0 && hash < cut) {
    cut = hash;
  }
  let authority: string = s.substring(0, cut);
  const at: number = authority.lastIndexOf('@');
  if (at >= 0) {
    authority = authority.substring(at + 1);
  }
  if (authority.indexOf('www.') === 0) {
    authority = authority.substring(4);
  }
  return authority.toLowerCase();
}

export function sanitizeFileName(raw: string): string {
  let n: string = raw.trim();
  if (n.length === 0) {
    return 'download.bin';
  }
  let clean: string = '';
  for (let i = 0; i < n.length; i++) {
    const c: number = n.charCodeAt(i);
    if (c < 32 || c === 127) {
      continue;
    }
    const ch: string = n.charAt(i);
    clean += (ch === '/' || ch === '\\') ? '_' : ch;
  }
  n = clean.trim();
  if (n === '.' || n === '..' || n.length === 0) {
    return 'download.bin';
  }
  if (n.length > 120) {
    n = n.substring(0, 120);
  }
  return n.length > 0 ? n : 'download.bin';
}

function schemeOf(url: string): string {
  const s: string = url.trim();
  const sep: number = s.indexOf(':');
  if (sep <= 0) {
    return '';
  }
  return s.substring(0, sep).toLowerCase();
}

const AUTO_LAUNCH_SCHEMES: string[] = ['bilibili', 'bilibilihd', 'youku', 'iqiyi', 'qiyi', 'tenvideo',
  'taobao', 'tmall', 'alipay', 'alipays', 'weixin', 'wechat', 'qq', 'mqq', 'weibo', 'sinaweibo',
  'zhihu', 'coolapk', 'meituan', 'dianping', 'amapuri', 'baidumap', 'iosamap', 'openapp.jdmobile'];

export function isAutoLaunchExternalUrl(url: string): boolean {
  return AUTO_LAUNCH_SCHEMES.indexOf(schemeOf(url)) >= 0;
}

export function isSafeExternalUrl(url: string): boolean {
  const s: string = url.trim();
  if (s.length < 5 || s.length > 8192) {
    return false;
  }
  const sep: number = s.indexOf(':');
  if (sep <= 0) {
    return false;
  }
  const scheme: string = s.substring(0, sep).toLowerCase();
  const firstCode: number = scheme.charCodeAt(0);
  if (!(firstCode >= 97 && firstCode <= 122)) {
    return false;
  }
  for (let i = 1; i < scheme.length; i++) {
    const c: number = scheme.charCodeAt(i);
    const ok: boolean = (c >= 97 && c <= 122) || (c >= 48 && c <= 57) || c === 43 || c === 45 || c === 46;
    if (!ok) {
      return false;
    }
  }
  const blocked: string[] = ['file', 'content', 'fileshare', 'filemanager', 'filepicker', 'internal',
    'settings', 'system', 'resource', 'ohos', 'want', 'ability', 'security', 'permission', 'datashare',
    'device', 'bundle', 'hap', 'hilog'];
  return blocked.indexOf(scheme) < 0;
}

export function joinPath(dir: string, name: string): string {
  let base: string = dir;
  while (base.length > 0 && base.charAt(base.length - 1) === '/') {
    base = base.substring(0, base.length - 1);
  }
  return base.length > 0 ? base + '/' + name : name;
}

export function looksLikeDirectUrl(q: string): boolean {
  const lower: string = q.toLowerCase();
  if (lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0 ||
    lower.indexOf('localhost') === 0 || lower.indexOf('127.0.0.1') === 0) {
    return true;
  }
  if (lower.indexOf(' ') >= 0) {
    return false;
  }
  return lower.indexOf('.') >= 0;
}

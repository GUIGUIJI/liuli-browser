import { hostOf } from './BrowserUtils';

export interface MaliciousHit {
  host: string;
  reason: string;
}

// 内置基础规则：演示与常见测试域名，后续可接入订阅更新
const MALICIOUS_HOSTS: string[] = [
  'malware.test',
  'phishing.test',
  'malicious.test',
  'scam.test',
  'bad-site.test'
];

export function checkMaliciousUrl(rawUrl: string): MaliciousHit | null {
  const url: string = rawUrl.trim().toLowerCase();
  if (url.length === 0) {
    return null;
  }
  let host: string = hostOf(url).toLowerCase();
  if (host.length === 0) {
    return null;
  }
  if (host.indexOf('www.') === 0) {
    host = host.substring(4);
  }
  // Google 官方安全浏览测试页：仅路径命中时提醒，用于验证拦截弹窗
  if (host === 'testsafebrowsing.appspot.com' && url.indexOf('/s/phishing.html') >= 0) {
    return { host: host, reason: '疑似钓鱼测试页' };
  }
  for (let i = 0; i < MALICIOUS_HOSTS.length; i++) {
    const rule: string = MALICIOUS_HOSTS[i];
    if (host === rule || host.endsWith('.' + rule)) {
      return { host: host, reason: '规则库命中：恶意 / 钓鱼域名' };
    }
  }
  return null;
}

export interface MaliciousBlockRecord {
  host: string;
  reason: string;
  time: string;
}

export function isMaliciousWhitelisted(host: string, list: string[]): boolean {
  const h: string = host.trim().toLowerCase();
  if (h.length === 0) {
    return false;
  }
  for (let i = 0; i < list.length; i++) {
    const w: string = list[i].trim().toLowerCase();
    if (w.length === 0) {
      continue;
    }
    if (h === w || h.endsWith('.' + w)) {
      return true;
    }
  }
  return false;
}

export function normalizeWhitelistHost(input: string): string {
  let s: string = input.trim().toLowerCase();
  if (s.length === 0) {
    return '';
  }
  let host: string = hostOf(s).toLowerCase();
  if (host.length === 0) {
    host = s;
  }
  if (host.indexOf('www.') === 0) {
    host = host.substring(4);
  }
  return host;
}

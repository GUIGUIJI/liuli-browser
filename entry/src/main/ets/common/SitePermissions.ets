// 网站权限规则：数据结构、旧版迁移、查找、保存/删除与筛选文案

export interface SitePermissionRule {
  host: string;
  resource: string;
  decision: string;
}

export interface LegacyPermissionRule {
  host: string;
  resource?: string;
  resources?: string[];
  decision: string;
}

// 兼容旧版“一条规则含多个资源”的存储格式，统一展开为单资源规则
export function normalizeSitePermissions(rawList: LegacyPermissionRule[]): SitePermissionRule[] {
  const out: SitePermissionRule[] = [];
  for (let i = 0; i < rawList.length; i++) {
    const pr: LegacyPermissionRule = rawList[i];
    if (pr === null || pr === undefined || typeof pr.host !== 'string' || pr.host.length === 0) {
      continue;
    }
    const host: string = pr.host.trim().toLowerCase();
    const decision: string = pr.decision === 'deny' ? 'deny' : 'allow';
    if (typeof pr.resource === 'string' && pr.resource.length > 0) {
      out.push({ host: host, resource: pr.resource, decision: decision });
    } else if (pr.resources !== undefined && Array.isArray(pr.resources)) {
      for (let j = 0; j < pr.resources.length; j++) {
        if (typeof pr.resources[j] === 'string' && pr.resources[j].length > 0) {
          out.push({ host: host, resource: pr.resources[j], decision: decision });
        }
      }
    }
  }
  return out;
}

export function permissionLabel(resource: string): string {
  const lower: string = resource.toLowerCase();
  if (lower.indexOf('camera') >= 0 || lower.indexOf('video') >= 0) {
    return '摄像头';
  }
  if (lower.indexOf('microphone') >= 0 || lower.indexOf('audio') >= 0) {
    return '麦克风';
  }
  if (lower.indexOf('location') >= 0) {
    return '位置';
  }
  if (lower.indexOf('clipboard') >= 0) {
    return '剪贴板';
  }
  if (lower.indexOf('notification') >= 0) {
    return '通知';
  }
  if (lower.indexOf('bluetooth') >= 0) {
    return '蓝牙';
  }
  if (lower.indexOf('download') >= 0 || lower.indexOf('file') >= 0) {
    return '文件';
  }
  if (lower.indexOf('accelerometer') >= 0 || lower.indexOf('gyroscope') >= 0 || lower.indexOf('sensor') >= 0) {
    return '运动传感器';
  }
  if (lower.indexOf('midi') >= 0) {
    return 'MIDI';
  }
  return resource;
}

export function permissionNames(resources: string[]): string {
  const names: string[] = [];
  for (let i = 0; i < resources.length; i++) {
    const n: string = permissionLabel(resources[i]);
    if (names.indexOf(n) < 0) {
      names.push(n);
    }
  }
  return names.join('、');
}

export function findSitePermission(list: SitePermissionRule[], host: string, resource: string): SitePermissionRule | undefined {
  for (let i = 0; i < list.length; i++) {
    const r: SitePermissionRule = list[i];
    if (r.host === host && r.resource === resource) {
      return r;
    }
  }
  return undefined;
}

export function sitePermissionHostCount(list: SitePermissionRule[]): number {
  const hosts: string[] = [];
  for (let i = 0; i < list.length; i++) {
    if (hosts.indexOf(list[i].host) < 0) {
      hosts.push(list[i].host);
    }
  }
  return hosts.length;
}

export function saveSitePermission(list: SitePermissionRule[], host: string, resource: string, decision: string): SitePermissionRule[] {
  if (host.length === 0 || resource.length === 0) {
    return list;
  }
  const rule: SitePermissionRule = { host: host, resource: resource, decision: decision };
  const rest: SitePermissionRule[] = list.filter((r: SitePermissionRule) =>
    !(r.host === host && r.resource === resource));
  return [rule].concat(rest);
}

export function removeSitePermission(list: SitePermissionRule[], host: string, resource: string): SitePermissionRule[] {
  return list.filter((r: SitePermissionRule) => !(r.host === host && r.resource === resource));
}

export function filterSitePermissions(list: SitePermissionRule[], query: string): SitePermissionRule[] {
  const q: string = query.trim().toLowerCase();
  if (q.length === 0) {
    return list;
  }
  const out: SitePermissionRule[] = [];
  for (let i = 0; i < list.length; i++) {
    const r: SitePermissionRule = list[i];
    if (r.host.toLowerCase().indexOf(q) >= 0 || permissionLabel(r.resource).toLowerCase().indexOf(q) >= 0) {
      out.push(r);
    }
  }
  return out;
}

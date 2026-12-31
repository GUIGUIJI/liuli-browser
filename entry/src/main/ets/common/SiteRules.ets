// 站点独立设置的数据结构与纯逻辑：默认值、规范化、覆盖项读写、生效判断与选项文案

export interface SiteOverride {
  host: string;
  fontZoom: number;
  desktop: string;
  js: string;
  images: string;
  ua: string;
  cookies: string;
  popups: string;
  back: string;
}

export function emptySiteOverride(host: string): SiteOverride {
  return {
    host: host.toLowerCase(),
    fontZoom: 0,
    desktop: 'inherit',
    js: 'inherit',
    images: 'inherit',
    ua: 'inherit',
    cookies: 'inherit',
    popups: 'inherit',
    back: 'inherit'
  };
}

export function cloneSiteOverride(o: SiteOverride): SiteOverride {
  return {
    host: o.host,
    fontZoom: o.fontZoom > 0 ? o.fontZoom : 0,
    desktop: o.desktop !== undefined && o.desktop.length > 0 ? o.desktop : 'inherit',
    js: o.js !== undefined && o.js.length > 0 ? o.js : 'inherit',
    images: o.images !== undefined && o.images.length > 0 ? o.images : 'inherit',
    ua: o.ua !== undefined && o.ua.length > 0 ? o.ua : 'inherit',
    cookies: o.cookies !== undefined && o.cookies.length > 0 ? o.cookies : 'inherit',
    popups: o.popups !== undefined && o.popups.length > 0 ? o.popups : 'inherit',
    back: o.back !== undefined && o.back.length > 0 ? o.back : 'inherit'
  };
}

export function normalizeSiteOverrides(rawList: SiteOverride[]): SiteOverride[] {
  const out: SiteOverride[] = [];
  for (let i = 0; i < rawList.length; i++) {
    const o: SiteOverride = rawList[i];
    if (o === null || o === undefined || typeof o.host !== 'string') {
      continue;
    }
    const host: string = o.host.trim().toLowerCase();
    if (host.length === 0) {
      continue;
    }
    const clean: SiteOverride = emptySiteOverride(host);
    clean.fontZoom = typeof o.fontZoom === 'number' && Number.isFinite(o.fontZoom) && o.fontZoom > 0 ?
      Math.round(o.fontZoom) : 0;
    clean.desktop = typeof o.desktop === 'string' && (o.desktop === 'on' || o.desktop === 'off') ? o.desktop : 'inherit';
    clean.js = typeof o.js === 'string' && (o.js === 'on' || o.js === 'off') ? o.js : 'inherit';
    clean.images = typeof o.images === 'string' && (o.images === 'on' || o.images === 'off') ? o.images : 'inherit';
    clean.cookies = typeof o.cookies === 'string' && (o.cookies === 'on' || o.cookies === 'off') ? o.cookies : 'inherit';
    clean.popups = typeof o.popups === 'string' && (o.popups === 'on' || o.popups === 'off') ? o.popups : 'inherit';
    clean.back = typeof o.back === 'string' && (o.back === 'on' || o.back === 'off') ? o.back : 'inherit';
    const ua: string = typeof o.ua === 'string' ? o.ua : 'inherit';
    const validUa: string[] = ['inherit', 'default', 'android', 'androidTablet', 'iphone', 'ipad', 'winChrome', 'winIE11', 'macos'];
    clean.ua = validUa.indexOf(ua) >= 0 ? ua : 'inherit';
    // 同 host 只保留第一条，避免备份里重复项导致后续查找行为不确定
    let existed: boolean = false;
    for (let j = 0; j < out.length; j++) {
      if (out[j].host === host) {
        existed = true;
      }
    }
    if (!existed) {
      out.push(clean);
    }
  }
  return out;
}

export function findSiteOverride(list: SiteOverride[], host: string): SiteOverride {
  const h: string = host.toLowerCase();
  for (let i = 0; i < list.length; i++) {
    if (list[i].host === h) {
      return list[i];
    }
  }
  return emptySiteOverride(h);
}

// 合并单个配置项，返回新数组，不修改传入列表
export function applySiteOverrideValue(list: SiteOverride[], host: string, kind: string, value: string): SiteOverride[] {
  const h: string = host.toLowerCase();
  let found: boolean = false;
  let target: SiteOverride = emptySiteOverride(h);
  for (let i = 0; i < list.length; i++) {
    const o: SiteOverride = list[i];
    if (o.host === h) {
      found = true;
      target = cloneSiteOverride(o);
    }
  }
  if (kind === 'font') {
    target.fontZoom = parseInt(value, 10);
  } else if (kind === 'desktop') {
    target.desktop = value;
  } else if (kind === 'js') {
    target.js = value;
  } else if (kind === 'images') {
    target.images = value;
  } else if (kind === 'ua') {
    target.ua = value;
  } else if (kind === 'cookies') {
    target.cookies = value;
  } else if (kind === 'popups') {
    target.popups = value;
  } else if (kind === 'back') {
    target.back = value;
  }
  const next: SiteOverride[] = [];
  if (!found) {
    next.push(target);
  }
  for (let i = 0; i < list.length; i++) {
    const o: SiteOverride = list[i];
    if (o.host === h) {
      next.push(target);
    } else {
      next.push(o);
    }
  }
  return next;
}

export function isSiteOverrideCustomized(o: SiteOverride): boolean {
  return o.fontZoom > 0 || o.desktop !== 'inherit' || o.js !== 'inherit' || o.images !== 'inherit' ||
    o.ua !== 'inherit' || o.cookies !== 'inherit' || o.popups !== 'inherit' || o.back !== 'inherit';
}

export function activeSiteOverrides(list: SiteOverride[]): SiteOverride[] {
  const out: SiteOverride[] = [];
  for (let i = 0; i < list.length; i++) {
    if (isSiteOverrideCustomized(list[i])) {
      out.push(list[i]);
    }
  }
  return out;
}

export function filterSiteOverrides(list: SiteOverride[], query: string): SiteOverride[] {
  const q: string = query.trim().toLowerCase();
  if (q.length === 0) {
    return list;
  }
  const out: SiteOverride[] = [];
  for (let i = 0; i < list.length; i++) {
    if (list[i].host.toLowerCase().indexOf(q) >= 0) {
      out.push(list[i]);
    }
  }
  return out;
}

export function effectiveToggle(ovValue: string, globalValue: boolean): boolean {
  if (ovValue === 'on') {
    return true;
  }
  if (ovValue === 'off') {
    return false;
  }
  return globalValue;
}

export function effectiveFontZoom(ovFontZoom: number, globalZoom: number, host: string, exceptions: string[]): number {
  if (ovFontZoom > 0) {
    return ovFontZoom;
  }
  let z: number = globalZoom;
  const h: string = host.toLowerCase();
  if (h.length > 0 && exceptions.indexOf(h) >= 0) {
    z = 100;
  }
  return Math.round(z);
}

export function uaKeyLabel(key: string): string {
  if (key === 'android') {
    return '安卓手机';
  }
  if (key === 'androidTablet') {
    return '安卓平板';
  }
  if (key === 'iphone') {
    return 'iPhone';
  }
  if (key === 'ipad') {
    return 'iPad';
  }
  if (key === 'winChrome') {
    return 'Windows Chrome';
  }
  if (key === 'winIE11') {
    return 'Windows IE11';
  }
  if (key === 'macos') {
    return 'macOS';
  }
  return '默认';
}

export function siteOverrideSummary(ov: SiteOverride): string {
  const parts: string[] = [];
  if (ov.fontZoom > 0) {
    parts.push('字体 ' + ov.fontZoom.toString() + '%');
  }
  if (ov.desktop !== 'inherit') {
    parts.push('电脑模式' + (ov.desktop === 'on' ? '开' : '关'));
  }
  if (ov.js !== 'inherit') {
    parts.push('JavaScript ' + (ov.js === 'on' ? '允许' : '禁止'));
  }
  if (ov.images !== 'inherit') {
    parts.push('图片 ' + (ov.images === 'on' ? '允许' : '禁止'));
  }
  if (ov.ua !== 'inherit') {
    parts.push('标识 ' + uaKeyLabel(ov.ua));
  }
  if (ov.cookies !== 'inherit') {
    parts.push('Cookies ' + (ov.cookies === 'on' ? '允许' : '禁止'));
  }
  if (ov.popups !== 'inherit') {
    parts.push('弹窗 ' + (ov.popups === 'on' ? '允许' : '禁止'));
  }
  if (ov.back !== 'inherit') {
    parts.push('返回不重载' + (ov.back === 'on' ? '开' : '关'));
  }
  return parts.length > 0 ? parts.join(' · ') : '全部跟随全局设置';
}

export function siteOptionTitle(kind: string): string {
  if (kind === 'font') {
    return '字体大小';
  }
  if (kind === 'desktop') {
    return '电脑模式';
  }
  if (kind === 'js') {
    return 'JavaScript';
  }
  if (kind === 'images') {
    return '图片';
  }
  if (kind === 'ua') {
    return '浏览器标识';
  }
  if (kind === 'cookies') {
    return 'Cookies';
  }
  if (kind === 'popups') {
    return '弹出式窗口';
  }
  if (kind === 'back') {
    return '返回不重载';
  }
  return '网站设置';
}

export function siteOptionValues(kind: string): string[] {
  if (kind === 'font') {
    return ['跟随全局', '85%', '100%', '120%', '150%'];
  }
  if (kind === 'ua') {
    return ['跟随全局', '默认', '安卓手机', '安卓平板', 'iPhone', 'iPad', 'Windows Chrome', 'Windows IE11', 'macOS'];
  }
  if (kind === 'desktop' || kind === 'js' || kind === 'back') {
    return ['跟随全局', '打开', '关闭'];
  }
  return ['跟随全局', '允许', '禁止'];
}

export function siteOptionCurrent(kind: string, ov: SiteOverride): string {
  if (kind === 'font') {
    return ov.fontZoom > 0 ? ov.fontZoom.toString() + '%' : '跟随全局';
  }
  if (kind === 'desktop') {
    return ov.desktop === 'inherit' ? '跟随全局' : (ov.desktop === 'on' ? '打开' : '关闭');
  }
  if (kind === 'js') {
    return ov.js === 'inherit' ? '跟随全局' : (ov.js === 'on' ? '打开' : '关闭');
  }
  if (kind === 'images') {
    return ov.images === 'inherit' ? '跟随全局' : (ov.images === 'on' ? '允许' : '禁止');
  }
  if (kind === 'ua') {
    const key: string = ov.ua;
    return key === 'inherit' ? '跟随全局' : uaKeyLabel(key);
  }
  if (kind === 'cookies') {
    return ov.cookies === 'inherit' ? '跟随全局' : (ov.cookies === 'on' ? '允许' : '禁止');
  }
  if (kind === 'popups') {
    return ov.popups === 'inherit' ? '跟随全局' : (ov.popups === 'on' ? '允许' : '禁止');
  }
  if (kind === 'back') {
    return ov.back === 'inherit' ? '跟随全局' : (ov.back === 'on' ? '打开' : '关闭');
  }
  return '';
}

export function siteOptionValueOfLabel(kind: string, label: string): string {
  if (kind === 'font') {
    return label === '跟随全局' ? '0' : label.split('%')[0];
  }
  if (kind === 'desktop' || kind === 'js' || kind === 'back') {
    return label === '跟随全局' ? 'inherit' : (label === '打开' ? 'on' : 'off');
  }
  if (kind === 'images' || kind === 'cookies' || kind === 'popups') {
    return label === '跟随全局' ? 'inherit' : (label === '允许' ? 'on' : 'off');
  }
  if (kind === 'ua') {
    if (label === '跟随全局') {
      return 'inherit';
    }
    if (label === '默认') {
      return 'default';
    }
    if (label === '安卓手机') {
      return 'android';
    }
    if (label === '安卓平板') {
      return 'androidTablet';
    }
    if (label === 'iPhone') {
      return 'iphone';
    }
    if (label === 'iPad') {
      return 'ipad';
    }
    if (label === 'Windows Chrome') {
      return 'winChrome';
    }
    if (label === 'Windows IE11') {
      return 'winIE11';
    }
    if (label === 'macOS') {
      return 'macos';
    }
  }
  return 'inherit';
}

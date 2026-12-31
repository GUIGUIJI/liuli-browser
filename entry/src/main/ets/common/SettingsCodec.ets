// 设置数据协议：只放纯数据、解析/序列化与旧字段迁移，不依赖 UI 组件状态

import { SiteOverride } from './SiteRules';
import { AdblockSub, CustomAdRule } from './AdblockEngine';
import { SitePermissionRule } from './SitePermissions';
import { UserScript } from './UserScript';

function pickBool(v: boolean | undefined, fallback: boolean): boolean {
  return typeof v === 'boolean' ? v : fallback;
}

function pickOptBool(v: boolean | undefined, fallback: boolean | undefined): boolean | undefined {
  return typeof v === 'boolean' ? v : fallback;
}

function pickStr(v: string | undefined, fallback: string): string {
  return typeof v === 'string' ? v : fallback;
}

function pickOptStr(v: string | undefined, fallback: string | undefined): string | undefined {
  return typeof v === 'string' ? v : fallback;
}

function pickOptNum(v: number | undefined, fallback: number | undefined): number | undefined {
  return typeof v === 'number' && Number.isFinite(v) ? v : fallback;
}

function pickStrList(v: string[] | undefined, fallback: string[]): string[] {
  if (!Array.isArray(v)) {
    return fallback;
  }
  const out: string[] = [];
  for (let i = 0; i < v.length; i++) {
    if (typeof v[i] === 'string') {
      out.push(v[i]);
    }
  }
  return out;
}

export interface StoreSettings {
  autoCollapse: boolean;
  searchEngine: string;
  saveHistory: boolean;
  showRecent: boolean;
  showShortcutCards: boolean;
  showLogCard?: boolean;
  restoreTabs?: boolean;
  hideDelaySec?: number;
  autoHideEnabled?: boolean;
  darkWeb: boolean;
  darkOverrides: string[];
  adblockEnabled?: boolean;
  maliciousBlockEnabled?: boolean;
  blockAutoRedirect?: boolean;
  fontZoom?: number;
  fontFollowSystem?: boolean;
  fontZoomExceptions?: string[];
  desktopMode?: boolean;
  webUserAgent?: string;
  imagesAllowed?: boolean;
  javaScriptEnabled?: boolean;
  cookiesEnabled?: boolean;
  popupEnabled?: boolean;
  backNoReload?: boolean;
  exitClearEnabled?: boolean;
  exitClearCache?: boolean;
  exitClearCookies?: boolean;
  exitClearHistory?: boolean;
  exitClearDownloads?: boolean;
  downloadAskPath?: boolean;
  downloadSaveMode?: string;
  downloadFolderUri?: string;
  downloadFolderLabel?: string;
  addressBarDisplay?: string;
  startupMode?: string;
  startupUrl?: string;
  toolbarOrder?: string[];
  toolbarHidden?: string[];
  toolbarVersion?: number;
  tabViewMode?: string;
  tabAutoCloseDays?: number;
  wallpaperMode?: string;
  wallpaperPath?: string;
  particleCount?: number;
  particleStrength?: number;
  hapticEnabled?: boolean;
  appIconStyle?: string;
}

export function normalizeStoreSettings(st: StoreSettings): StoreSettings {
  // 下载位置：旧版只有 downloadAskPath，新版拆成 ask / folder / app
  if (st.downloadSaveMode !== 'ask' && st.downloadSaveMode !== 'folder' && st.downloadSaveMode !== 'app') {
    if (typeof st.downloadAskPath === 'boolean') {
      st.downloadSaveMode = st.downloadAskPath ? 'ask' : 'app';
    }
  }
  if (st.downloadSaveMode === 'folder' && typeof st.downloadFolderUri === 'string' && st.downloadFolderUri.length === 0) {
    st.downloadSaveMode = 'ask';
  }
  // 启动行为：旧版用 restoreTabs 布尔值，新版用 startupMode
  if (st.startupMode !== 'home' && st.startupMode !== 'restore' && st.startupMode !== 'url' &&
    typeof st.restoreTabs === 'boolean') {
    st.startupMode = st.restoreTabs ? 'restore' : 'home';
  }
  if (st.appIconStyle !== undefined && (typeof st.appIconStyle !== 'string' || (st.appIconStyle !== 'flow_ring' && st.appIconStyle !== 'glass_l' &&
    st.appIconStyle !== 'prism_window' && st.appIconStyle !== 'flow_lens' && st.appIconStyle !== 'glass_orb'))) {
    st.appIconStyle = 'flow_ring';
  }
  return st;
}

export function parseStoreSettings(text: string): StoreSettings | null {
  if (text.length === 0) {
    return null;
  }
  try {
    const parsed = JSON.parse(text) as StoreSettings;
    if (parsed === null || typeof parsed !== 'object') {
      return null;
    }
    return normalizeStoreSettings(parsed);
  } catch (e) {
    return null;
  }
}

export function serializeStoreSettings(st: StoreSettings): string {
  return JSON.stringify(st);
}

export interface SettingsBackup {
  version: number;
  exportedAt: string;
  settings: StoreSettings;
  siteOverrides: SiteOverride[];
  adblockSubs: AdblockSub[];
  adblockCustomRules: CustomAdRule[];
  sitePermissions: SitePermissionRule[];
  adblockAutoUpdate?: string;
  userScripts?: UserScript[];
  userScriptsEnabled?: boolean;
}

export function createSettingsBackup(settings: StoreSettings, siteOverrides: SiteOverride[],
  adblockSubs: AdblockSub[], adblockCustomRules: CustomAdRule[], sitePermissions: SitePermissionRule[],
  adblockAutoUpdate: string, exportedAt: string, userScripts?: UserScript[], userScriptsEnabled?: boolean): SettingsBackup {
  return {
    version: 3,
    exportedAt: exportedAt,
    settings: settings,
    siteOverrides: siteOverrides,
    adblockSubs: adblockSubs,
    adblockCustomRules: adblockCustomRules,
    sitePermissions: sitePermissions,
    adblockAutoUpdate: adblockAutoUpdate,
    userScripts: userScripts,
    userScriptsEnabled: userScriptsEnabled
  };
}

export function parseSettingsBackup(text: string): SettingsBackup | null {
  try {
    const bk: SettingsBackup = JSON.parse(text) as SettingsBackup;
    if (bk === null || typeof bk !== 'object' || Array.isArray(bk)) {
      return null;
    }
    if (bk.settings === undefined || bk.settings === null || typeof bk.settings !== 'object' || Array.isArray(bk.settings)) {
      return null;
    }
    return bk;
  } catch (e) {
    return null;
  }
}

// 把导入的设置合并到当前设置上，保留未提供的字段，并对每个字段做运行时类型校验与枚举校验
export function mergeStoreSettings(base: StoreSettings, incoming: StoreSettings): StoreSettings {
  const inc: StoreSettings = normalizeStoreSettings(incoming);
  const autoCollapse: boolean = pickBool(inc.autoCollapse, base.autoCollapse);
  const searchEngine: string = pickStr(inc.searchEngine, base.searchEngine);
  const saveHistory: boolean = pickBool(inc.saveHistory, base.saveHistory);
  const showRecent: boolean = pickBool(inc.showRecent, base.showRecent);
  const showShortcutCards: boolean = pickBool(inc.showShortcutCards, base.showShortcutCards);
  const showLogCard: boolean | undefined = pickOptBool(inc.showLogCard, base.showLogCard);
  const hideDelaySec: number | undefined = pickOptNum(inc.hideDelaySec, base.hideDelaySec);
  const autoHideEnabled: boolean | undefined = pickOptBool(inc.autoHideEnabled, base.autoHideEnabled);
  const darkWeb: boolean = pickBool(inc.darkWeb, base.darkWeb);
  const darkOverrides: string[] = pickStrList(inc.darkOverrides, base.darkOverrides);
  const adblockEnabled: boolean | undefined = pickOptBool(inc.adblockEnabled, base.adblockEnabled);
  const maliciousBlockEnabled: boolean | undefined = pickOptBool(inc.maliciousBlockEnabled, base.maliciousBlockEnabled);
  const blockAutoRedirect: boolean | undefined = pickOptBool(inc.blockAutoRedirect, base.blockAutoRedirect);
  const fontZoom: number | undefined = pickOptNum(inc.fontZoom, base.fontZoom);
  const fontFollowSystem: boolean | undefined = pickOptBool(inc.fontFollowSystem, base.fontFollowSystem);
  const fontZoomExceptions: string[] = pickStrList(inc.fontZoomExceptions,
    base.fontZoomExceptions !== undefined ? base.fontZoomExceptions : []);
  const desktopMode: boolean | undefined = pickOptBool(inc.desktopMode, base.desktopMode);
  const webUserAgent: string | undefined = pickOptStr(inc.webUserAgent, base.webUserAgent);
  const imagesAllowed: boolean | undefined = pickOptBool(inc.imagesAllowed, base.imagesAllowed);
  const javaScriptEnabled: boolean | undefined = pickOptBool(inc.javaScriptEnabled, base.javaScriptEnabled);
  const cookiesEnabled: boolean | undefined = pickOptBool(inc.cookiesEnabled, base.cookiesEnabled);
  const popupEnabled: boolean | undefined = pickOptBool(inc.popupEnabled, base.popupEnabled);
  const backNoReload: boolean | undefined = pickOptBool(inc.backNoReload, base.backNoReload);
  const exitClearEnabled: boolean | undefined = pickOptBool(inc.exitClearEnabled, base.exitClearEnabled);
  const exitClearCache: boolean | undefined = pickOptBool(inc.exitClearCache, base.exitClearCache);
  const exitClearCookies: boolean | undefined = pickOptBool(inc.exitClearCookies, base.exitClearCookies);
  const exitClearHistory: boolean | undefined = pickOptBool(inc.exitClearHistory, base.exitClearHistory);
  const exitClearDownloads: boolean | undefined = pickOptBool(inc.exitClearDownloads, base.exitClearDownloads);
  let downloadSaveMode: string = base.downloadSaveMode !== undefined ? base.downloadSaveMode : 'ask';
  if (inc.downloadSaveMode === 'ask' || inc.downloadSaveMode === 'folder' || inc.downloadSaveMode === 'app') {
    downloadSaveMode = inc.downloadSaveMode;
  }
  const downloadFolderUri: string = pickStr(inc.downloadFolderUri,
    base.downloadFolderUri !== undefined ? base.downloadFolderUri : '');
  const downloadFolderLabel: string = pickStr(inc.downloadFolderLabel,
    base.downloadFolderLabel !== undefined ? base.downloadFolderLabel : '');
  if (downloadSaveMode === 'folder' && downloadFolderUri.length === 0) {
    downloadSaveMode = 'ask';
  }
  let addressBarDisplay: string = base.addressBarDisplay !== undefined ? base.addressBarDisplay : 'title';
  if (inc.addressBarDisplay === 'title' || inc.addressBarDisplay === 'url' || inc.addressBarDisplay === 'domain') {
    addressBarDisplay = inc.addressBarDisplay;
  }
  let startupMode: string = base.startupMode !== undefined ? base.startupMode : 'home';
  if (inc.startupMode === 'home' || inc.startupMode === 'restore' || inc.startupMode === 'url') {
    startupMode = inc.startupMode;
  }
  const startupUrl: string = pickStr(inc.startupUrl, base.startupUrl !== undefined ? base.startupUrl : '');
  const toolbarOrder: string[] = pickStrList(inc.toolbarOrder,
    base.toolbarOrder !== undefined ? base.toolbarOrder : []);
  const toolbarHidden: string[] = pickStrList(inc.toolbarHidden,
    base.toolbarHidden !== undefined ? base.toolbarHidden : []);
  const toolbarVersion: number | undefined = pickOptNum(inc.toolbarVersion, base.toolbarVersion);
  let tabViewMode: string = base.tabViewMode !== undefined ? base.tabViewMode : 'grid';
  if (inc.tabViewMode === 'grid' || inc.tabViewMode === 'list') {
    tabViewMode = inc.tabViewMode;
  }
  let tabAutoCloseDays: number = base.tabAutoCloseDays !== undefined ? base.tabAutoCloseDays : 0;
  if (typeof inc.tabAutoCloseDays === 'number' && (inc.tabAutoCloseDays === 0 || inc.tabAutoCloseDays === 3 ||
    inc.tabAutoCloseDays === 5 || inc.tabAutoCloseDays === 7)) {
    tabAutoCloseDays = inc.tabAutoCloseDays;
  }
  let wallpaperMode: string = base.wallpaperMode !== undefined ? base.wallpaperMode : 'gradient';
  if (inc.wallpaperMode === 'gradient' || inc.wallpaperMode === 'gray' || inc.wallpaperMode === 'custom') {
    wallpaperMode = inc.wallpaperMode;
  }
  const wallpaperPath: string = pickStr(inc.wallpaperPath, base.wallpaperPath !== undefined ? base.wallpaperPath : '');
  let particleCount: number = base.particleCount !== undefined ? base.particleCount : 24;
  if (typeof inc.particleCount === 'number' && inc.particleCount >= 8 && inc.particleCount <= 60) {
    particleCount = Math.round(inc.particleCount);
  }
  let particleStrength: number = base.particleStrength !== undefined ? base.particleStrength : 90;
  if (typeof inc.particleStrength === 'number' && inc.particleStrength >= 20 && inc.particleStrength <= 220) {
    particleStrength = Math.round(inc.particleStrength);
  }
  const hapticEnabled: boolean = pickBool(inc.hapticEnabled,
    base.hapticEnabled !== undefined ? base.hapticEnabled : true);
  let appIconStyle: string = base.appIconStyle !== undefined ? base.appIconStyle : 'flow_ring';
  if (inc.appIconStyle === 'flow_ring' || inc.appIconStyle === 'glass_l' || inc.appIconStyle === 'prism_window' ||
    inc.appIconStyle === 'flow_lens' || inc.appIconStyle === 'glass_orb') {
    appIconStyle = inc.appIconStyle;
  }
  return {
    autoCollapse: autoCollapse,
    searchEngine: searchEngine,
    saveHistory: saveHistory,
    showRecent: showRecent,
    showShortcutCards: showShortcutCards,
    showLogCard: showLogCard,
    restoreTabs: startupMode === 'restore',
    hideDelaySec: hideDelaySec,
    autoHideEnabled: autoHideEnabled,
    darkWeb: darkWeb,
    darkOverrides: darkOverrides,
    adblockEnabled: adblockEnabled,
    maliciousBlockEnabled: maliciousBlockEnabled,
    blockAutoRedirect: blockAutoRedirect,
    fontZoom: fontZoom,
    fontFollowSystem: fontFollowSystem,
    fontZoomExceptions: fontZoomExceptions,
    desktopMode: desktopMode,
    webUserAgent: webUserAgent,
    imagesAllowed: imagesAllowed,
    javaScriptEnabled: javaScriptEnabled,
    cookiesEnabled: cookiesEnabled,
    popupEnabled: popupEnabled,
    backNoReload: backNoReload,
    exitClearEnabled: exitClearEnabled,
    exitClearCache: exitClearCache,
    exitClearCookies: exitClearCookies,
    exitClearHistory: exitClearHistory,
    exitClearDownloads: exitClearDownloads,
    downloadAskPath: downloadSaveMode === 'ask',
    downloadSaveMode: downloadSaveMode,
    downloadFolderUri: downloadFolderUri,
    downloadFolderLabel: downloadFolderLabel,
    addressBarDisplay: addressBarDisplay,
    startupMode: startupMode,
    startupUrl: startupUrl,
    toolbarOrder: toolbarOrder,
    toolbarHidden: toolbarHidden,
    toolbarVersion: toolbarVersion,
    tabViewMode: tabViewMode,
    tabAutoCloseDays: tabAutoCloseDays,
    wallpaperMode: wallpaperMode,
    wallpaperPath: wallpaperPath,
    particleCount: particleCount,
    particleStrength: particleStrength,
    hapticEnabled: hapticEnabled,
    appIconStyle: appIconStyle
  };
}

import { promptAction, uiMaterial, window } from '@kit.ArkUI';
import { notificationManager } from '@kit.NotificationKit';
import { webview } from '@kit.ArkWeb';
import { BusinessError, deviceInfo, pasteboard } from '@kit.BasicServicesKit';
import { abilityAccessCtrl, bundleManager, common, OpenLinkOptions, Permissions, Want, wantConstant } from '@kit.AbilityKit';
import { picker, fileUri, fileIo, fileShare } from '@kit.CoreFileKit';
import { preferences } from '@kit.ArkData';
import { http } from '@kit.NetworkKit';
import { image } from '@kit.ImageKit';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { AppColors } from '../common/AppColors';
import { APP_VERSION } from '../common/AppMeta';
import { hapticTap, syncHapticEnabled } from '../common/Haptics';
import { hostOf, sanitizeFileName, joinPath, looksLikeDirectUrl, isSafeExternalUrl } from '../common/BrowserUtils';
import {
  StoreSettings,
  SettingsBackup,
  parseStoreSettings,
  serializeStoreSettings,
  createSettingsBackup,
  parseSettingsBackup,
  mergeStoreSettings
} from '../common/SettingsCodec';
import { SettingSearchEntry, SettingsSearchState, buildSettingSearchEntries, filterSettingSearchEntries } from '../common/SettingsSearch';
import {
  TabInfo,
  StoredTab,
  parseStoredTabs,
  shouldRestoreTabs,
  buildRestoredTabs,
  normalizeActiveTabIndex,
  serializeNormalTabs,
  staleTabIds
} from '../common/TabState';
import {
  DownloadItem,
  uniqueDownloadPath,
  fileUriForDownload,
  parseDownloadsStorage,
  createDownloadRecord,
  downloadsForStorage,
  updateDownloadProgress,
  setDownloadPath as setDownloadPathInList,
  setDownloadStatus as setDownloadStatusInList,
  removeDownloadRecord,
  clearFinishedDownloadRecords,
  downloadModeText as downloadModeLabel,
  downloadSaveSummaryText,
  shouldUseChosenFolder
} from '../common/DownloadUtils';
import { appendLogLine, buildLogsExportText } from '../common/RuntimeLog';
import { glassMaterial as createGlassMaterial, cardMaterial as createCardMaterial, glassButtonMaterial as createGlassButtonMaterial } from '../common/UiMaterials';
import { ShareOverlay } from '../components/ShareOverlay';
import { LogsOverlay } from '../components/LogsOverlay';
import { HistoryOverlay } from '../components/HistoryOverlay';
import { BookmarkEditOverlay } from '../components/BookmarkEditOverlay';
import { SitePermissionsOverlay } from '../components/SitePermissionsOverlay';
import { SiteOverridesOverlay } from '../components/SiteOverridesOverlay';
import { SiteDetailOverlay } from '../components/SiteDetailOverlay';
import { ToolbarCustomizeOverlay } from '../components/ToolbarCustomizeOverlay';
import { WallpaperLayer } from '../components/WallpaperLayer';
import { TopBarView } from '../components/TopBarView';
import { StartPageContent } from '../components/StartPageContent';
import { OnboardingOverlay } from '../components/OnboardingOverlay';
import { RefreshHeaderView } from '../components/RefreshHeaderView';
import { MaliciousWarningDialog } from '../components/MaliciousWarningDialog';
import { checkMaliciousUrl, MaliciousHit, MaliciousBlockRecord, isMaliciousWhitelisted, normalizeWhitelistHost } from '../common/MaliciousUrlGuard';
import { ContextMenuOverlay } from '../components/ContextMenuOverlay';
import { FontSizeOverlay } from '../components/FontSizeOverlay';
import { ToolsOverlay } from '../components/ToolsOverlay';
import { DownloadsOverlay } from '../components/DownloadsOverlay';
import { AddressOverlay } from '../components/AddressOverlay';
import { BookmarksOverlay } from '../components/BookmarksOverlay';
import { TabsOverlay } from '../components/TabsOverlay';
import { OptionSheet } from '../components/OptionSheet';
import { WebsiteSettingsOverlay } from '../components/WebsiteSettingsOverlay';
import { AdblockOverlay } from '../components/AdblockOverlay';
import { SettingsOverlay } from '../components/SettingsOverlay';
import { SettingsSubpageOverlay } from '../components/SettingsSubpageOverlay';
import { UserScriptsOverlay } from '../components/UserScriptsOverlay';
import { ResourceSnifferOverlay } from '../components/ResourceSnifferOverlay';
import { StreamPlayerOverlay } from '../components/StreamPlayerOverlay';
import { SniffedResource, SniffPageItem, SNIFF_MAX_RESOURCES, mergeSniffedResource, sniffHintOfHeaders, sniffIsStaticAsset, sniffRequestDiagLine, buildSnifferPageScript, buildSnifferHookScript } from '../common/ResourceSniffer';
import { HlsSegment, HlsPlaylist, parseHlsPlaylist, hlsOutputExtension } from '../common/HlsPlaylist';
import {
  UserScript,
  ParsedUserScript,
  BuiltinUserScript,
  findBuiltinUserScript,
  builtinUserScriptId,
  createUserScriptFromBuiltin,
  parseUserScriptSource,
  normalizeUserScripts,
  syncInstalledBuiltinScripts,
  normalizeScriptLines,
  scriptRulesText,
  newUserScriptId,
  buildUserScriptWrapper,
  USER_SCRIPT_RUN_START,
  USER_SCRIPT_RUN_END
} from '../common/UserScript';
import { FindBar } from '../components/FindBar';
import { ErrorPage } from '../components/ErrorPage';
import {
  FavItem,
  HistoryItem,
  DEFAULT_BOOKMARKS,
  HISTORY_COLORS,
  parseBookmarksStorage,
  parseHistoryStorage,
  serializeBookmarks,
  parseImportedBookmarks,
  addHistoryItem,
  removeHistoryItem,
  removeHistoryByHost,
  findBookmarkIndex,
  filterBookmarks,
  sortBookmarksByName as sortBookmarkList,
  moveBookmark
} from '../common/BookmarkHistory';
import {
  SiteOverride,
  emptySiteOverride,
  normalizeSiteOverrides,
  findSiteOverride,
  applySiteOverrideValue,
  filterSiteOverrides,
  siteOverrideSummary as siteOverrideSummaryText,
  effectiveToggle,
  effectiveFontZoom as effectiveSiteFontZoom,
  siteOptionTitle as siteOptionTitleText,
  siteOptionValues as siteOptionValuesText,
  siteOptionCurrent as siteOptionCurrentText,
  siteOptionValueOfLabel
} from '../common/SiteRules';
import {
  AdblockSub,
  CustomAdRule,
  ADBLOCK_SUBS,
  adblockHostBlocked as adblockHostBlockedRule,
  isAdLikePath as isAdLikePathRule,
  adblockUrlBlocked as adblockUrlBlockedRule,
  parseAdblockText as parseAdblockTextRules,
  formatCustomRule as formatCustomRuleText,
  adblockAutoLabel as adblockAutoLabelText,
  adblockAutoKey as adblockAutoKeyText,
  adblockAutoIntervalMs as adblockAutoIntervalMsValue,
  buildAdblockScript as buildAdblockScriptText,
  buildAdPickerScript as buildAdPickerScriptText
} from '../common/AdblockEngine';
import {
  SitePermissionRule,
  LegacyPermissionRule,
  normalizeSitePermissions,
  permissionLabel as permissionLabelText,
  permissionNames as permissionNamesText,
  findSitePermission as findSitePermissionRule,
  sitePermissionHostCount as sitePermissionHostCountValue,
  saveSitePermission as saveSitePermissionRule,
  removeSitePermission as removeSitePermissionRule
} from '../common/SitePermissions';

interface BaiduSugItem {
  q: string;
}

interface BaiduSugResp {
  g?: BaiduSugItem[];
}

interface SniffDiagDump {
  hook: boolean;
  lines: string[];
}

interface SniffRequestHeader {
  'User-Agent': string;
  Referer: string;
  Accept?: string;
  Range?: string;
}

interface TransmartHttpHeader extends SniffRequestHeader {
  'Content-Type': string;
  'User-Agent': string;
  Referer: string;
  userAgent: string;
  referer: string;
}

interface TransmartHeader {
  fn: string;
  session: string;
  client_key: string;
}

interface TransmartSource {
  lang: string;
  text_list: string[];
}

interface TransmartTarget {
  lang: string;
}

interface TransmartRequest {
  header: TransmartHeader;
  type: string;
  model_category: string;
  source: TransmartSource;
  target: TransmartTarget;
}

interface TransmartRespHeader {
  ret_code?: string;
}

interface TransmartResp {
  auto_translation?: string[];
  header?: TransmartRespHeader;
}

interface EdgeTranslateText {
  text?: string;
}

interface EdgeTranslateItem {
  translations?: EdgeTranslateText[];
}

interface EdgeTranslateHeader extends SniffRequestHeader {
  'Content-Type': string;
  'User-Agent': string;
  Referer: string;
  userAgent: string;
  referer: string;
}







const FAVS: FavItem[] = [
  { name: 'Apple', url: 'https://www.apple.com', glyph: 'A', color: AppColors.SWATCH_1 },
  { name: 'GitHub', url: 'https://github.com', glyph: 'G', color: AppColors.SWATCH_2 },
  { name: 'Bilibili', url: 'https://www.bilibili.com', glyph: 'B', color: AppColors.SWATCH_3 },
  { name: '酷安', url: 'https://www.coolapk.com', glyph: '酷', color: AppColors.SWATCH_4 },
  { name: '知乎', url: 'https://www.zhihu.com', glyph: '知', color: AppColors.SWATCH_6 },
  { name: '必应', url: 'https://www.bing.com', glyph: '必', color: AppColors.PALE_BLUE },
  { name: '华为开发者', url: 'https://developer.huawei.com', glyph: '华', color: AppColors.SWATCH_7 },
  { name: '书签', url: '', glyph: '★', color: AppColors.SWATCH_5 }
];

const TOOLBAR_ITEMS: string[] = ['back', 'forward', 'address', 'share', 'bookmark', 'tabs', 'history', 'home', 'refresh', 'downloads', 'tools', 'settings', 'top'];
const TOOLBAR_DEFAULT_HIDDEN: string[] = ['home', 'refresh', 'downloads', 'tools', 'settings', 'top'];
const MAX_TABS: number = 30;
const MAX_TAB_SNAPSHOTS: number = 6;
const MAX_BG_MOUNTED_TABS: number = 3;
const DESKTOP_USER_AGENT: string = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

@Entry
@Component
struct Index {
  @State @Watch('onThemePropChange') page: string = 'start';
  @State @Watch('onThemePropChange') url: string = 'https://www.apple.com';
  @State draftUrl: string = '';
  private draftUrlInput: string = '';
  @State searchSuggestions: string[] = [];
  @State suggestLoading: boolean = false;
  private suggestTimer: number = -1;
  private suggestSeq: number = 0;
  @State @Watch('onThemePropChange') overlay: string = '';
  @State autoCollapse: boolean = true;
  @State dockCollapsed: boolean = false;
  @State topCollapsed: boolean = false;
  @State bookmarks: FavItem[] = DEFAULT_BOOKMARKS;
  @State history: HistoryItem[] = [];
  @State bookmarkQuery: string = '';
  @State editBmOldUrl: string = '';
  @State editBmName: string = '';
  @State editBmUrl: string = '';
  @State tabMenuId: number = 0;
  @State tabQuery: string = '';
  @State settingsQuery: string = '';
  @State toolbarOrder: string[] = ['back', 'forward', 'address', 'share', 'bookmark', 'tabs', 'history'];
  @State toolbarHidden: string[] = ['home', 'refresh', 'downloads', 'tools', 'settings', 'top'];
  @State readingMode: boolean = false;
  @State readingStyle: string = 'paper18';
  @State translateTarget: string = 'zh';
  @State translating: boolean = false;
  @State pageTranslated: boolean = false;
  @State downloadFilter: string = 'all';
  @State tabViewMode: string = 'grid';
  @State tabAutoCloseDays: number = 0;
  @State wallpaperMode: string = 'gradient';
  @State wallpaperPath: string = '';
  @State appIconStyle: string = 'flow_ring';
  @State particleCount: number = 24;
  @State particleStrength: number = 90;
  @State hapticEnabled: boolean = true;
  @State tabSnapshotTick: number = 0;
  @State tabUndoTitle: string = '';
  private tabUndoInfos: TabInfo[] = [];
  private tabUndoIndices: number[] = [];
  private tabUndoKind: string = '';
  private tabUndoActiveId: number = 0;
  private tabUndoTimer: number = -1;
  private tabUndoScrolls: number[] = [];
  private pendingRestoreScroll: Map<number, number> = new Map<number, number>();
  private tabScrollY: Map<number, number> = new Map<number, number>();
  private tabSnapshots: Map<number, image.PixelMap> = new Map<number, image.PixelMap>();
  private mountedTabs: Set<number> = new Set<number>();
  private mountedOrder: number[] = [];
  private notificationAsked: boolean = false;
  @State mountedTabsVersion: number = 0;
  @State swipeTabId: number = 0;
  @State swipeOffset: number = 0;
  @State searchEngine: string = 'bing';
  @State saveHistory: boolean = true;
  @State showRecent: boolean = true;
  @State showShortcutCards: boolean = true;
  @State showLogCard: boolean = true;
  @State restoreTabs: boolean = true;
  @State sitePermissions: SitePermissionRule[] = [];
  @State adblockEnabled: boolean = true;
  @State blockAutoRedirect: boolean = true;
  @State adPickActive: boolean = false;
  private adPickTimer: number = -1;
  private tabPageBeginTs: Map<number, number> = new Map<number, number>();
  // 每个标签当前即将加载/正在加载页面的 host；在请求发出前更新，避免复用上一个站点的覆盖设置
  private tabWebHost: Map<number, string> = new Map<number, string>();
  @State webHostVersion: number = 0;
  @State adblockDomains: string[] = [];
  @State adblockSelectors: string[] = [];
  @State adblockUpdatedAt: string = '';
  @State adblockUpdating: boolean = false;
  @State adblockSubStatus: string = '';
  @State adblockPathRules: string[] = [];
  @State adblockBaseDomains: string[] = [];
  @State adblockBaseSelectors: string[] = [];
  @State adblockBasePaths: string[] = [];
  @State adblockAutoUpdate: string = 'off';
  @State adblockSubs: AdblockSub[] = [];
  @State adblockCustomRules: CustomAdRule[] = [];
  @State adblockSubTitleInput: string = '';
  @State adblockSubUrlInput: string = '';
  @State adblockRuleInput: string = '';
  @State adblockShowSubForm: boolean = false;
  @State userScriptsEnabled: boolean = true;
  @State userScripts: UserScript[] = [];
  @State scriptEditorOpen: boolean = false;
  @State scriptEditId: string = '';
  @State scriptNameInput: string = '';
  @State scriptMatchesInput: string = '';
  @State scriptExcludesInput: string = '';
  @State scriptRunAtInput: string = USER_SCRIPT_RUN_END;
  @State scriptCodeInput: string = '';
  private scriptStartItems: ScriptItem[] = [];
  private scriptEndItems: ScriptItem[] = [];
  private adblockLastUpdateTs: number = 0;
  private adblockRuleVersion: number = 0;
  private adblockResetForBaidu: boolean = false;
  @State desktopMode: boolean = false;
  @State webUserAgent: string = 'default';
  @State imagesAllowed: boolean = true;
  @State javaScriptEnabled: boolean = true;
  @State cookiesEnabled: boolean = true;
  @State popupEnabled: boolean = true;
  @State backNoReload: boolean = true;
  @State exitClearEnabled: boolean = false;
  @State exitClearCache: boolean = true;
  @State exitClearCookies: boolean = true;
  @State exitClearHistory: boolean = false;
  @State exitClearDownloads: boolean = false;
  @State downloadAskPath: boolean = true;
  @State downloadSaveMode: string = 'ask';
  @State downloadFolderUri: string = '';
  @State downloadFolderLabel: string = '';
  @State addressBarDisplay: string = 'domain';
  @State startupMode: string = 'restore';
  @State startupUrl: string = '';
  @State permissionQuery: string = '';
  @State webOptionKind: string = '';
  @State siteOverrides: SiteOverride[] = [];
  @State siteDetailHost: string = '';
  @State siteOptionKind: string = '';
  @State siteOverrideQuery: string = '';
  @State showFindBar: boolean = false;
  @State findQuery: string = '';
  @State findStatus: string = '';
  private defaultUserAgent: string = '';
  @State ctxMenuKind: string = '';
  @State ctxMenuLink: string = '';
  @State ctxMenuImage: string = '';
  @State ctxMenuText: string = '';
  private ctxMenuResult: WebContextMenuResult | undefined = undefined;
  @State fontZoom: number = 100;
  @State fontFollowSystem: boolean = false;
  @State fontZoomExceptions: string[] = [];
  @State fontExceptionInput: string = '';
  @State showFontExceptionInput: boolean = false;
  private adblockDomainSet: Set<string> = new Set<string>();
  @State webRefreshing: boolean = false;
  @State hideDelaySec: number = 3;
  @State autoHideEnabled: boolean = true;
  @State greeting: string = '你好';
  @State nowClock: string = '';
  @State tabInfos: TabInfo[] = [];
  @State activeTabId: number = 0;
  @State activeIncognito: boolean = false;
  @State @Watch('onThemePropChange') darkWeb: boolean = false;
  @State @Watch('onThemePropChange') darkOverrides: string[] = [];
  @State downloads: DownloadItem[] = [];
  @State sniffedResources: SniffedResource[] = [];
  @State snifferScanning: boolean = false;
  private sniffStore: Map<number, SniffedResource[]> = new Map<number, SniffedResource[]>();
  private sniffDiagMap: Map<string, number> = new Map<string, number>();
  private sniffDiagOrder: string[] = [];
  @State logs: string[] = [];
  @State loadProgress: number = 0;
  @State pageLoading: boolean = false;
  @State loadError: string = '';
  @State keyboardHeight: number = 0;
  private controllers: Map<number, webview.WebviewController> = new Map();
  private tabSrc: Map<number, string> = new Map();
  private attachedTabs: Set<number> = new Set();
  private tabProgress: Map<number, number> = new Map();
  private tabError: Map<number, string> = new Map();
  private nextTabId: number = 1;
  private pref: preferences.Preferences | null = null;
  private lastScrollY: number = -1;
  @State startScrollY: number = 0;
  @State showOnboarding: boolean = false;
  @State compactWindow: boolean = false;
  @State maliciousBlockEnabled: boolean = true;
  @State maliciousWarningVisible: boolean = false;
  @State maliciousWarningHost: string = '';
  @State maliciousWarningUrl: string = '';
  @State maliciousWarningReason: string = '';
  private maliciousWarningTabId: number = 0;
  private maliciousAllowedUrl: string = '';
  private pendingClearHistory: Set<number> = new Set<number>();
  private backGuardTabId: number = -1;
  @State maliciousWhitelist: string[] = [];
  @State maliciousBlockRecords: MaliciousBlockRecord[] = [];
  @State maliciousBlockedCount: number = 0;
  @State maliciousWhitelistInput: string = '';
  private startScroller: Scroller = new Scroller();
  private settingsScroller: Scroller = new Scroller();
  private settingsScrollY: number = 0;
  private settingsRestoring: boolean = false;
  private webSettingsScroller: Scroller = new Scroller();
  private webSettingsScrollY: number = 0;
  private webSettingsRestoring: boolean = false;
  private siteOverridesScroller: Scroller = new Scroller();
  private siteOverridesScrollY: number = 0;
  private siteOverridesRestoring: boolean = false;
  private overlayScrollTimer: number = -1;
  private lastBarSignature: string = '';
  private overlayReturn: string = '';
  @State playerUrl: string = '';
  @State playerTitle: string = '';
  @State playerHost: string = '';
  private siteOverridesParent: string = 'webSettings';
  @State startContentHeight: number = 0;
  @State startViewportHeight: number = 0;
  @State statusBarHeight: number = 32;
  @State bottomInset: number = 0;
  private persistTimer: number = -1;
  private persistDirty: boolean = false;
  private persistedValues: Map<string, preferences.ValueType> = new Map<string, preferences.ValueType>();
  private iconSwitching: boolean = false;
  @State rootHeight: number = 0;
  private clockTimer: number = -1;
  private hideTimer: number = -1;
  private toolbarSyncTimer: number = -1;
  private toolbarPushedVisible: boolean = true;
  private toolbarPushedTabId: number = -1;
  private toolbarPushedAt: number = 0;
  // 浏览器主动发起的导航（历史/书签/地址栏/前进后退/刷新）在宽限期内不拦截重定向，避免把页面本身重定向拦死
  private tabNavAllowRedirectUntil: Map<number, number> = new Map<number, number>();
  private externalGuardTabId: number = -1;
  private externalGuardUrl: string = '';
  private lastWebTouchTs: number = 0;
  private mainWindow: window.Window | null = null;
  private keyboardListener: (height: number) => void = (height: number) => {
    try {
      this.keyboardHeight = this.getUIContext().px2vp(height);
    } catch (e) {
      this.logError('top');
    }
  };
  private downloadDelegate: webview.WebDownloadDelegate = new webview.WebDownloadDelegate();
  private downloadHandles: Map<string, webview.WebDownloadItem> = new Map();
  private assignedDownloadPaths: Set<string> = new Set<string>();

  aboutToAppear(): void {
    this.syncKeyboardAvoidMode();
    this.addLog('应用启动 v' + APP_VERSION);
    try {
      this.addLog('设备: ' + deviceInfo.productModel + ' / ' + deviceInfo.osFullName);
    } catch (e) {
      this.logError('aboutToAppear');
    }
    this.bindKeyboardListener();
    this.initDownloadDelegate();
    if (this.tabInfos.length === 0) {
      const first: TabInfo = this.createTabInfo('', '开始页', false);
      this.tabInfos = [first];
      this.activeTabId = first.id;
      this.url = '';
      this.page = 'start';
    }
    this.initStore();
    this.updateClock();
    this.clockTimer = setInterval(() => {
      this.updateClock();
      this.checkAdblockAutoUpdate();
      this.pruneInactiveTabs();
    }, 30000);
    this.toolbarSyncTimer = setInterval(() => {
      this.syncToolbarVisibilityToPage();
    }, 150);
  }

  private syncToolbarVisibilityToPage(): void {
    const tabId: number = this.activeTabId;
    if (this.page !== 'web' || !this.hasTab(tabId) || !this.attachedTabs.has(tabId)) {
      return;
    }
    const visible: boolean = !(this.topCollapsed || this.dockCollapsed);
    const now: number = Date.now();
    if (visible === this.toolbarPushedVisible && tabId === this.toolbarPushedTabId &&
      now - this.toolbarPushedAt < 1200) {
      return;
    }
    this.toolbarPushedVisible = visible;
    this.toolbarPushedTabId = tabId;
    this.toolbarPushedAt = now;
    const flag: string = visible ? 'true' : 'false';
    const js: string = '(function(){try{window.__liuliToolbarVisible=' + flag +
      ';window.dispatchEvent(new CustomEvent("__liuliToolbarVisibility",{detail:' + flag +
      '}));}catch(e){}})()';
    try {
      this.controllerOf(tabId).runJavaScript(js, (err: BusinessError) => {
        if (err) {
          this.logError('syncToolbarVisibility');
        }
      });
    } catch (e) {
      this.logError('syncToolbarVisibility');
    }
  }

  private normalizeToolbarOrder(raw: string[]): string[] {
    const out: string[] = [];
    for (let i = 0; i < raw.length; i++) {
      if (TOOLBAR_ITEMS.indexOf(raw[i]) >= 0 && out.indexOf(raw[i]) < 0) {
        out.push(raw[i]);
      }
    }
    for (let i = 0; i < TOOLBAR_ITEMS.length; i++) {
      if (out.indexOf(TOOLBAR_ITEMS[i]) < 0) {
        out.push(TOOLBAR_ITEMS[i]);
      }
    }
    return out;
  }

  private normalizeToolbarHidden(raw: string[]): string[] {
    const out: string[] = [];
    for (let i = 0; i < raw.length; i++) {
      if (raw[i] !== 'address' && TOOLBAR_ITEMS.indexOf(raw[i]) >= 0 && out.indexOf(raw[i]) < 0) {
        out.push(raw[i]);
      }
    }
    return out;
  }

  private visibleToolbarItems(): string[] {
    const out: string[] = [];
    const order: string[] = this.normalizeToolbarOrder(this.toolbarOrder);
    for (let i = 0; i < order.length; i++) {
      const key: string = order[i];
      if (key === 'address' || this.toolbarHidden.indexOf(key) < 0) {
        out.push(key);
      }
    }
    return out;
  }

  private moveToolbarItem(key: string, delta: number): void {
    const arr: string[] = this.normalizeToolbarOrder(this.toolbarOrder).slice();
    const idx: number = arr.indexOf(key);
    const to: number = idx + delta;
    if (idx < 0 || to < 0 || to >= arr.length) {
      return;
    }
    const tmp: string = arr[idx];
    arr[idx] = arr[to];
    arr[to] = tmp;
    this.toolbarOrder = arr;
    this.persistState();
  }

  private moveToolbarItemTo(from: number, to: number): void {
    const arr: string[] = this.normalizeToolbarOrder(this.toolbarOrder).slice();
    if (from < 0 || to < 0 || from >= arr.length || to >= arr.length || from === to) {
      return;
    }
    const moved: string = arr[from];
    arr.splice(from, 1);
    arr.splice(to, 0, moved);
    this.toolbarOrder = arr;
    this.persistState();
  }

  private setToolbarHidden(key: string, hidden: boolean): void {
    if (key === 'address') {
      return;
    }
    const next: string[] = [];
    for (let i = 0; i < this.toolbarHidden.length; i++) {
      if (this.toolbarHidden[i] !== key) {
        next.push(this.toolbarHidden[i]);
      }
    }
    if (hidden) {
      next.push(key);
    }
    this.toolbarHidden = next;
    this.persistState();
  }

  private resetToolbarDefaults(): void {
    this.toolbarOrder = TOOLBAR_ITEMS.slice();
    this.toolbarHidden = TOOLBAR_DEFAULT_HIDDEN.slice();
    this.persistState();
    promptAction.showToast({ message: '已恢复默认工具栏' });
  }

  private canOpenNewTab(): boolean {
    if (this.tabInfos.length >= MAX_TABS) {
      promptAction.showToast({ message: '标签页已达上限（' + MAX_TABS.toString() + ' 个），请先关闭一些' });
      return false;
    }
    return true;
  }

  private createTabInfo(u: string, title: string, incognito: boolean): TabInfo {
    const id: number = this.nextTabId;
    this.nextTabId = this.nextTabId + 1;
    const t: string = title.length > 0 ? title : (u.length > 0 ? this.titleOfUrl(u) : (incognito ? '无痕浏览' : '开始页'));
    const info: TabInfo = {
      id: id,
      title: t,
      url: u,
      glyph: u.length > 0 ? t.substring(0, 1) : (incognito ? '◐' : '✦'),
      color: incognito ? AppColors.NEUTRAL_1 : HISTORY_COLORS[(id - 1) % HISTORY_COLORS.length],
      incognito: incognito,
      lastVisited: Date.now()
    };
    this.tabSrc.set(id, u.length > 0 ? u : 'about:blank');
    this.attachedTabs.delete(id);
    this.addLog('新建' + (incognito ? '无痕' : '') + '标签 #' + id.toString());
    return info;
  }

  private hasTab(id: number): boolean {
    for (let i = 0; i < this.tabInfos.length; i++) {
      if (this.tabInfos[i].id === id) {
        return true;
      }
    }
    return false;
  }

  private tabInfoById(id: number): TabInfo {
    for (let i = 0; i < this.tabInfos.length; i++) {
      if (this.tabInfos[i].id === id) {
        return this.tabInfos[i];
      }
    }
    return { id: -1, title: '', url: '', glyph: '', color: '', incognito: false, lastVisited: 0 };
  }

  private mountTab(id: number): void {
    if (!this.mountedTabs.has(id)) {
      this.mountedTabs.add(id);
      this.mountedTabsVersion = this.mountedTabsVersion + 1;
    }
    const nextOrder: number[] = [];
    for (let i = 0; i < this.mountedOrder.length; i++) {
      if (this.mountedOrder[i] !== id) {
        nextOrder.push(this.mountedOrder[i]);
      }
    }
    nextOrder.push(id);
    this.mountedOrder = nextOrder;
  }

  private releaseMountedTab(id: number): void {
    this.mountedTabs.delete(id);
    this.attachedTabs.delete(id);
    this.controllers.delete(id);
    const t: TabInfo = this.tabInfoById(id);
    const u: string = t.id !== -1 && t.url.length > 0 ? t.url : 'about:blank';
    this.tabSrc.set(id, u);
    const sy: number | undefined = this.tabScrollY.get(id);
    if (sy !== undefined && sy > 0) {
      this.pendingRestoreScroll.set(id, sy);
    }
  }

  private trimMountedTabs(): void {
    if (this.mountedTabs.size <= MAX_BG_MOUNTED_TABS + 1) {
      return;
    }
    const keep: number[] = [];
    if (this.mountedTabs.has(this.activeTabId)) {
      keep.push(this.activeTabId);
    }
    for (let i = this.mountedOrder.length - 1; i >= 0 && keep.length < MAX_BG_MOUNTED_TABS + 1; i--) {
      const id: number = this.mountedOrder[i];
      if (this.mountedTabs.has(id) && this.hasTab(id) && keep.indexOf(id) < 0) {
        keep.push(id);
      }
    }
    const remove: number[] = [];
    this.mountedTabs.forEach((id: number) => {
      if (keep.indexOf(id) < 0) {
        remove.push(id);
      }
    });
    if (remove.length === 0) {
      return;
    }
    for (let i = 0; i < remove.length; i++) {
      this.releaseMountedTab(remove[i]);
    }
    const nextOrder: number[] = [];
    for (let i = 0; i < this.mountedOrder.length; i++) {
      if (this.mountedTabs.has(this.mountedOrder[i])) {
        nextOrder.push(this.mountedOrder[i]);
      }
    }
    this.mountedOrder = nextOrder;
    this.mountedTabsVersion = this.mountedTabsVersion + 1;
    this.addLog('后台标签超过 ' + MAX_BG_MOUNTED_TABS.toString() + ' 个，已释放最久未用标签的网页实例');
  }

  private sourceOf(id: number): string {
    const src: string | undefined = this.tabSrc.get(id);
    return src === undefined ? 'about:blank' : src;
  }

  private bindKeyboardListener(): void {
    try {
      const ctx = this.getUIContext().getHostContext();
      if (!ctx) {
        return;
      }
      window.getLastWindow(ctx as common.UIAbilityContext).then((win: window.Window) => {
        this.mainWindow = win;
        try {
          win.setWindowLayoutFullScreen(true).catch((e: BusinessError) => {
          });
        } catch (e) {
          this.logError('bindKeyboardListener');
        }
        this.updateStatusBarHeight(win);
        this.syncSystemBarTheme();
        try {
          win.on('keyboardHeightChange', this.keyboardListener);
        } catch (e) {
          this.logError('bindKeyboardListener');
        }
      }).catch((err: BusinessError) => {
      });
    } catch (e) {
      this.logError('bindKeyboardListener');
    }
  }

  private activeTabInfo(): TabInfo {
    for (let i = 0; i < this.tabInfos.length; i++) {
      if (this.tabInfos[i].id === this.activeTabId) {
        return this.tabInfos[i];
      }
    }
    return this.tabInfos[0];
  }

  private activeController(): webview.WebviewController | undefined {
    return this.controllers.get(this.activeTabId);
  }

  private controllerOf(id: number): webview.WebviewController {
    const c: webview.WebviewController | undefined = this.controllers.get(id);
    if (c !== undefined) {
      return c;
    }
    const nc: webview.WebviewController = new webview.WebviewController();
    this.controllers.set(id, nc);
    return nc;
  }

  private syncActiveTab(): void {
    const t: TabInfo = this.activeTabInfo();
    this.activeTabId = t.id;
    this.activeIncognito = t.incognito;
    const sniffList: SniffedResource[] | undefined = this.sniffStore.get(t.id);
    this.sniffedResources = sniffList === undefined ? [] : sniffList.slice();
    this.topCollapsed = false;
    this.url = t.url;
    this.page = t.url.length > 0 ? 'web' : 'start';
    const p: number | undefined = this.tabProgress.get(t.id);
    const err: string | undefined = this.tabError.get(t.id);
    this.loadProgress = p === undefined ? (t.url.length > 0 ? 5 : 0) : p;
    this.loadError = err === undefined ? '' : err;
    this.pageLoading = t.url.length > 0 && this.loadError.length === 0 && this.loadProgress < 100;
    this.dockCollapsed = false;
    this.lastScrollY = -1;
    this.startScrollY = 0;
    this.scheduleAutoHide();
    this.trimMountedTabs();
  }

  private friendlyError(code: number, info: string): string {
    const upper: string = info.toUpperCase();
    if (upper.indexOf('NAME_NOT_RESOLVED') >= 0) {
      return '域名无法解析，请检查网址';
    }
    if (upper.indexOf('INTERNET_DISCONNECTED') >= 0 || upper.indexOf('NETWORK') >= 0) {
      return '网络不可用，请检查网络连接';
    }
    if (upper.indexOf('CONNECTION_REFUSED') >= 0) {
      return '服务器拒绝连接';
    }
    if (upper.indexOf('TIMED_OUT') >= 0) {
      return '连接超时，请稍后重试';
    }
    if (info.length > 0) {
      return info;
    }
    return '错误码 ' + code.toString();
  }

  private retryActive(): void {
    const t: TabInfo = this.activeTabInfo();
    if (t.url.length === 0) {
      return;
    }
    const c: webview.WebviewController | undefined = this.controllers.get(t.id);
    if (c === undefined || !this.attachedTabs.has(t.id)) {
      const msg: string = '页面尚未就绪，请重新输入网址打开';
      this.tabError.set(t.id, msg);
      this.loadError = msg;
      this.pageLoading = false;
      return;
    }
    this.tabError.delete(t.id);
    this.loadError = '';
    this.loadProgress = 5;
    this.pageLoading = true;
    this.tabProgress.set(t.id, 5);
    try {
      c.loadUrl(t.url);
      return;
    } catch (e) {
      this.logError('retryActive');
    }
    try {
      c.refresh();
      return;
    } catch (e2) {
      this.logError('retryActive');
    }
    const failMsg: string = '重试失败，请检查网络后重新打开';
    this.tabError.set(t.id, failMsg);
    this.loadError = failMsg;
    this.pageLoading = false;
  }

  private updateTabTitle(id: number, rawTitle: string): void {
    const clean0: string = rawTitle.trim();
    if (clean0.length === 0 || clean0.indexOf('http://') === 0 || clean0.indexOf('https://') === 0) {
      return;
    }
    const clean: string = clean0.length > 40 ? clean0.substring(0, 40) : clean0;
    let changed: boolean = false;
    const next: TabInfo[] = this.tabInfos.map((t: TabInfo) => {
      if (t.id !== id || t.title === clean) {
        return t;
      }
      changed = true;
      const updated: TabInfo = {
        id: t.id,
        title: clean,
        url: t.url,
        glyph: clean.substring(0, 1),
        color: t.color,
        incognito: t.incognito,
        lastVisited: t.lastVisited
      };
      return updated;
    });
    if (changed) {
      this.tabInfos = next;
      const updated: TabInfo = this.tabInfoById(id);
      if (!updated.incognito) {
        this.updateHistoryTitleFor(updated.url, clean);
      }
      this.persistState();
    }
  }

  private updateHistoryTitleFor(u: string, title: string): void {
    if (u.length === 0 || title.length === 0) {
      return;
    }
    let changed: boolean = false;
    const next: HistoryItem[] = this.history.map((h: HistoryItem) => {
      if (h.url !== u || h.title === title) {
        return h;
      }
      changed = true;
      return { title: title, url: h.url, time: h.time, color: h.color };
    });
    if (changed) {
      this.history = next;
    }
  }

  private chromeText(): string {
    return this.wallpaperMode === 'gray' ? AppColors.INK : AppColors.WHITE;
  }

  private chromeSoft(): string {
    return this.wallpaperMode === 'gray' ? 'rgba(20,23,31,0.66)' : 'rgba(255,255,255,0.74)';
  }

  private chromeMuted(): string {
    return this.wallpaperMode === 'gray' ? 'rgba(20,23,31,0.72)' : 'rgba(255,255,255,0.88)';
  }

  private tabAutoCloseLabel(): string {
    return this.tabAutoCloseDays > 0 ? ('超过 ' + this.tabAutoCloseDays.toString() + ' 天不访问') : '关闭';
  }

  private setTabAutoCloseDays(days: number): void {
    if (days !== 0 && days !== 3 && days !== 5 && days !== 7) {
      return;
    }
    this.tabAutoCloseDays = days;
    this.persistState();
    this.pruneInactiveTabs();
  }

  private touchTabVisit(id: number): void {
    const now: number = Date.now();
    let changed: boolean = false;
    const next: TabInfo[] = this.tabInfos.map((t: TabInfo) => {
      if (t.id !== id || now - t.lastVisited < 1000) {
        return t;
      }
      changed = true;
      const updated: TabInfo = {
        id: t.id,
        title: t.title,
        url: t.url,
        glyph: t.glyph,
        color: t.color,
        incognito: t.incognito,
        lastVisited: now
      };
      return updated;
    });
    if (changed) {
      this.tabInfos = next;
    }
  }

  private cleanupRemovedTab(id: number): void {
    this.controllers.delete(id);
    this.mountedTabs.delete(id);
    this.tabSrc.delete(id);
    this.attachedTabs.delete(id);
    this.tabProgress.delete(id);
    this.tabError.delete(id);
    this.historyByTab.delete(id);
    this.tabSnapshots.delete(id);
    this.sniffStore.delete(id);
    this.tabPageBeginTs.delete(id);
    this.tabNavAllowRedirectUntil.delete(id);
    this.clearWebHost(id);
  }

  private pruneInactiveTabs(): void {
    if (this.tabAutoCloseDays <= 0 || this.tabInfos.length <= 1) {
      return;
    }
    const cutoff: number = Date.now() - this.tabAutoCloseDays * 24 * 60 * 60 * 1000;
    const stale: number[] = staleTabIds(this.tabInfos, this.activeTabId, cutoff);
    if (stale.length === 0) {
      return;
    }
    for (let i = 0; i < stale.length; i++) {
      this.cleanupRemovedTab(stale[i]);
    }
    this.tabInfos = this.tabInfos.filter((t: TabInfo) => stale.indexOf(t.id) < 0);
    this.persistState();
    this.addLog('自动关闭 ' + stale.length.toString() + ' 个超过 ' + this.tabAutoCloseDays.toString() + ' 天未访问的标签页');
    promptAction.showToast({ message: '已自动关闭 ' + stale.length.toString() + ' 个超过 ' +
      this.tabAutoCloseDays.toString() + ' 天未访问的标签页' });
  }

  private startupModeLabel(): string {
    if (this.startupMode === 'restore') {
      return '恢复上次';
    }
    if (this.startupMode === 'url') {
      return '指定网址';
    }
    return '主页';
  }

  private addressDisplayLabel(): string {
    if (this.addressBarDisplay === 'url') {
      return '地址';
    }
    if (this.addressBarDisplay === 'domain') {
      return '域名';
    }
    return '标题';
  }

  private wallpaperLabel(): string {
    if (this.wallpaperMode === 'gray') {
      return '灰白';
    }
    if (this.wallpaperMode === 'custom') {
      return this.wallpaperPath.length > 0 ? '自定义图片' : '未选择图片';
    }
    return '渐变色';
  }

  private setWallpaperMode(mode: string): void {
    this.wallpaperMode = mode;
    this.persistState();
    this.syncSystemBarTheme();
  }

  private pickCustomWallpaper(): void {
    try {
      const options: picker.PhotoSelectOptions = new picker.PhotoSelectOptions();
      options.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      options.maxSelectNumber = 1;
      const photoPicker: picker.PhotoViewPicker = new picker.PhotoViewPicker();
      photoPicker.select(options).then((result: picker.PhotoSelectResult) => {
        if (result.photoUris.length === 0) {
          return;
        }
        const uri: string = result.photoUris[0];
        try {
          const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
          const dest: string = ctx.filesDir + '/wallpaper_' + Date.now().toString() + '.jpg';
          const srcFile = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
          const dstFile = fileIo.openSync(dest, fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
          fileIo.copyFileSync(srcFile.fd, dstFile.fd);
          fileIo.closeSync(srcFile);
          fileIo.closeSync(dstFile);
          this.wallpaperPath = dest;
          this.wallpaperMode = 'custom';
          this.persistState();
          promptAction.showToast({ message: '自定义壁纸已应用' });
        } catch (e) {
          promptAction.showToast({ message: '设置壁纸失败，请重试' });
        }
      }).catch((err: BusinessError) => {
      });
    } catch (e) {
      promptAction.showToast({ message: '无法打开图片选择器' });
    }
  }

  private buildStoreSettings(): StoreSettings {
    return {
      autoCollapse: this.autoCollapse,
      searchEngine: this.searchEngine,
      saveHistory: this.saveHistory,
      showRecent: this.showRecent,
      showShortcutCards: this.showShortcutCards,
      showLogCard: this.showLogCard,
      restoreTabs: this.startupMode === 'restore',
      hideDelaySec: this.hideDelaySec,
      autoHideEnabled: this.autoHideEnabled,
      darkWeb: this.darkWeb,
      darkOverrides: this.darkOverrides,
      adblockEnabled: this.adblockEnabled,
      maliciousBlockEnabled: this.maliciousBlockEnabled,
      blockAutoRedirect: this.blockAutoRedirect,
      fontZoom: this.fontZoom,
      fontFollowSystem: this.fontFollowSystem,
      fontZoomExceptions: this.fontZoomExceptions,
      desktopMode: this.desktopMode,
      webUserAgent: this.webUserAgent,
      imagesAllowed: this.imagesAllowed,
      javaScriptEnabled: this.javaScriptEnabled,
      cookiesEnabled: this.cookiesEnabled,
      popupEnabled: this.popupEnabled,
      backNoReload: this.backNoReload,
      exitClearEnabled: this.exitClearEnabled,
      exitClearCache: this.exitClearCache,
      exitClearCookies: this.exitClearCookies,
      exitClearHistory: this.exitClearHistory,
      exitClearDownloads: this.exitClearDownloads,
      downloadAskPath: this.downloadSaveMode === 'ask',
      downloadSaveMode: this.downloadSaveMode,
      downloadFolderUri: this.downloadFolderUri,
      downloadFolderLabel: this.downloadFolderLabel,
      addressBarDisplay: this.addressBarDisplay,
      startupMode: this.startupMode,
      startupUrl: this.startupUrl,
      toolbarOrder: this.toolbarOrder,
      toolbarHidden: this.toolbarHidden,
      toolbarVersion: 2,
      tabViewMode: this.tabViewMode,
      tabAutoCloseDays: this.tabAutoCloseDays,
      wallpaperMode: this.wallpaperMode,
      wallpaperPath: this.wallpaperPath,
      particleCount: this.particleCount,
      particleStrength: this.particleStrength,
      hapticEnabled: this.hapticEnabled,
      appIconStyle: this.appIconStyle
    };
  }

  private exportSettingsBackup(): void {
    try {
      const bk: SettingsBackup = createSettingsBackup(this.buildStoreSettings(), this.siteOverrides,
        this.adblockSubs, this.adblockCustomRules, this.sitePermissions, this.adblockAutoUpdate,
        new Date().toISOString(), this.userScripts, this.userScriptsEnabled);
      const content: string = JSON.stringify(bk);
      const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
      options.newFileNames = ['LiuliBrowser-settings-' + Date.now().toString() + '.json'];
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.save(options).then((result: Array<string>) => {
        if (result.length === 0) {
          return;
        }
        try {
          const path: string = new fileUri.FileUri(result[0]).path;
          const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
          fileIo.writeSync(file.fd, content);
          fileIo.closeSync(file);
          this.addLog('已导出设置备份');
          promptAction.showToast({ message: '设置备份已导出' });
        } catch (e) {
          promptAction.showToast({ message: '导出失败，请重试' });
        }
      }).catch((err: BusinessError) => {
        this.addLog('设置备份导出取消或失败');
      });
    } catch (e) {
      promptAction.showToast({ message: '导出失败，请重试' });
    }
  }

  private importSettingsBackup(): void {
    try {
      const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
      options.maxSelectNumber = 1;
      options.fileSuffixFilters = ['设置备份|.json'];
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.select(options).then((result: Array<string>) => {
        if (result.length === 0) {
          return;
        }
        try {
          const path: string = new fileUri.FileUri(result[0]).path;
          const text: string = fileIo.readTextSync(path);
          this.applyImportedSettingsBackup(text);
        } catch (e) {
          this.addLog('设置备份导入读取失败');
          promptAction.showToast({ message: '导入失败，请检查文件' });
        }
      }).catch((err: BusinessError) => {
        this.addLog('设置备份导入取消或失败');
      });
    } catch (e) {
      promptAction.showToast({ message: '导入失败，请重试' });
    }
  }

  private applyStoreSettings(st: StoreSettings): void {
    const hadToolbarVersion: boolean = st.toolbarVersion !== undefined;
    const next: StoreSettings = mergeStoreSettings(this.buildStoreSettings(), st);
    this.autoCollapse = next.autoCollapse;
    this.searchEngine = next.searchEngine;
    this.saveHistory = next.saveHistory;
    this.showRecent = next.showRecent;
    this.showShortcutCards = next.showShortcutCards;
    if (next.showLogCard !== undefined) {
      this.showLogCard = next.showLogCard;
    }
    if (next.appIconStyle !== undefined && next.appIconStyle !== this.appIconStyle) {
      this.appIconStyle = next.appIconStyle;
      this.syncSystemAppIcon(this.appIconStyle);
    }
    if (next.hideDelaySec !== undefined) {
      this.hideDelaySec = next.hideDelaySec;
    }
    if (next.autoHideEnabled !== undefined) {
      this.autoHideEnabled = next.autoHideEnabled;
    }
    this.darkWeb = next.darkWeb;
    this.darkOverrides = next.darkOverrides;
    if (next.adblockEnabled !== undefined) {
      this.adblockEnabled = next.adblockEnabled;
    }
    if (next.maliciousBlockEnabled !== undefined) {
      this.maliciousBlockEnabled = next.maliciousBlockEnabled;
    }
    if (next.blockAutoRedirect !== undefined) {
      this.blockAutoRedirect = next.blockAutoRedirect;
    }
    if (next.fontZoom !== undefined) {
      this.fontZoom = next.fontZoom;
    }
    if (next.fontFollowSystem !== undefined) {
      this.fontFollowSystem = next.fontFollowSystem;
    }
    if (next.fontZoomExceptions !== undefined) {
      this.fontZoomExceptions = next.fontZoomExceptions;
    }
    if (next.desktopMode !== undefined) {
      this.desktopMode = next.desktopMode;
    }
    if (next.webUserAgent !== undefined) {
      this.webUserAgent = next.webUserAgent;
    }
    if (next.imagesAllowed !== undefined) {
      this.imagesAllowed = next.imagesAllowed;
    }
    if (next.javaScriptEnabled !== undefined) {
      this.javaScriptEnabled = next.javaScriptEnabled;
    }
    if (next.cookiesEnabled !== undefined) {
      this.cookiesEnabled = next.cookiesEnabled;
    }
    if (next.popupEnabled !== undefined) {
      this.popupEnabled = next.popupEnabled;
    }
    if (next.backNoReload !== undefined) {
      this.backNoReload = next.backNoReload;
    }
    if (next.exitClearEnabled !== undefined) {
      this.exitClearEnabled = next.exitClearEnabled;
    }
    if (next.exitClearCache !== undefined) {
      this.exitClearCache = next.exitClearCache;
    }
    if (next.exitClearCookies !== undefined) {
      this.exitClearCookies = next.exitClearCookies;
    }
    if (next.exitClearHistory !== undefined) {
      this.exitClearHistory = next.exitClearHistory;
    }
    if (next.exitClearDownloads !== undefined) {
      this.exitClearDownloads = next.exitClearDownloads;
    }
    if (next.downloadFolderUri !== undefined) {
      this.downloadFolderUri = next.downloadFolderUri;
    }
    if (next.downloadFolderLabel !== undefined) {
      this.downloadFolderLabel = next.downloadFolderLabel;
    }
    if (next.downloadSaveMode === 'ask' || next.downloadSaveMode === 'folder' || next.downloadSaveMode === 'app') {
      this.downloadSaveMode = next.downloadSaveMode;
    }
    if (this.downloadSaveMode === 'folder' && this.downloadFolderUri.length === 0) {
      this.downloadSaveMode = 'ask';
    }
    this.downloadAskPath = this.downloadSaveMode === 'ask';
    if (next.addressBarDisplay === 'title' || next.addressBarDisplay === 'url' || next.addressBarDisplay === 'domain') {
      this.addressBarDisplay = next.addressBarDisplay;
    }
    if (next.startupMode === 'home' || next.startupMode === 'restore' || next.startupMode === 'url') {
      this.startupMode = next.startupMode;
    }
    if (next.startupUrl !== undefined) {
      this.startupUrl = next.startupUrl;
    }
    if (next.toolbarOrder !== undefined && Array.isArray(next.toolbarOrder)) {
      this.toolbarOrder = this.normalizeToolbarOrder(next.toolbarOrder);
    }
    if (next.toolbarHidden !== undefined && Array.isArray(next.toolbarHidden)) {
      let loadedHidden: string[] = this.normalizeToolbarHidden(next.toolbarHidden);
      if (!hadToolbarVersion) {
        for (let hi = 0; hi < TOOLBAR_DEFAULT_HIDDEN.length; hi++) {
          if (loadedHidden.indexOf(TOOLBAR_DEFAULT_HIDDEN[hi]) < 0) {
            loadedHidden.push(TOOLBAR_DEFAULT_HIDDEN[hi]);
          }
        }
      }
      this.toolbarHidden = loadedHidden;
    }
    if (next.tabViewMode === 'grid' || next.tabViewMode === 'list') {
      this.tabViewMode = next.tabViewMode;
    }
    if (next.tabAutoCloseDays === 0 || next.tabAutoCloseDays === 3 || next.tabAutoCloseDays === 5 || next.tabAutoCloseDays === 7) {
      this.tabAutoCloseDays = next.tabAutoCloseDays;
    }
    if (next.wallpaperMode === 'gradient' || next.wallpaperMode === 'gray' || next.wallpaperMode === 'custom') {
      this.wallpaperMode = next.wallpaperMode;
    }
    if (next.wallpaperPath !== undefined) {
      this.wallpaperPath = next.wallpaperPath;
    }
    if (next.particleCount !== undefined) {
      this.particleCount = Math.max(8, Math.min(60, Math.round(next.particleCount)));
    }
    if (next.particleStrength !== undefined) {
      this.particleStrength = Math.max(20, Math.min(220, Math.round(next.particleStrength)));
    }
    if (next.hapticEnabled !== undefined) {
      this.hapticEnabled = next.hapticEnabled;
      syncHapticEnabled(this.hapticEnabled);
    }
    this.restoreTabs = this.startupMode === 'restore';
  }

  private applyImportedSettingsBackup(text: string): void {
    try {
      const bk: SettingsBackup | null = parseSettingsBackup(text);
      if (bk === null) {
        promptAction.showToast({ message: '不是有效的设置备份文件' });
        return;
      }
      this.applyStoreSettings(bk.settings);
      if (bk.siteOverrides !== undefined && Array.isArray(bk.siteOverrides)) {
        this.siteOverrides = normalizeSiteOverrides(bk.siteOverrides);
      }
      if (bk.adblockSubs !== undefined && Array.isArray(bk.adblockSubs)) {
        const cleanSubs: AdblockSub[] = [];
        for (let i = 0; i < bk.adblockSubs.length; i++) {
          const sub: AdblockSub = bk.adblockSubs[i];
          if (sub !== null && sub !== undefined && typeof sub.name === 'string' && typeof sub.url === 'string' &&
            sub.url.length > 0) {
            cleanSubs.push({ name: sub.name, url: sub.url });
          }
        }
        this.adblockSubs = cleanSubs;
      }
      if (bk.adblockCustomRules !== undefined && Array.isArray(bk.adblockCustomRules)) {
        const cleanRules: CustomAdRule[] = [];
        for (let i = 0; i < bk.adblockCustomRules.length; i++) {
          const rule: CustomAdRule = bk.adblockCustomRules[i];
          if (rule !== null && rule !== undefined && typeof rule.rule === 'string' && rule.rule.length > 0) {
            cleanRules.push({ rule: rule.rule, enabled: rule.enabled !== false });
          }
        }
        this.adblockCustomRules = cleanRules;
      }
      if (bk.sitePermissions !== undefined && Array.isArray(bk.sitePermissions)) {
        this.sitePermissions = normalizeSitePermissions(bk.sitePermissions);
      }
      if (bk.adblockAutoUpdate === 'off' || bk.adblockAutoUpdate === 'daily' ||
        bk.adblockAutoUpdate === '3days' || bk.adblockAutoUpdate === 'weekly' ||
        bk.adblockAutoUpdate === 'monthly') {
        this.adblockAutoUpdate = bk.adblockAutoUpdate;
      }
      if (bk.userScripts !== undefined && Array.isArray(bk.userScripts)) {
        this.userScripts = syncInstalledBuiltinScripts(normalizeUserScripts(bk.userScripts));
      }
      if (bk.userScriptsEnabled !== undefined) {
        this.userScriptsEnabled = bk.userScriptsEnabled !== false;
      }
      this.refreshUserScriptInjection();
      this.persistState();
      this.applyAllWebPreferences();
      this.applyNativeAdsBlock();
      this.rebuildEffectiveAdblock();
      this.checkAdblockAutoUpdate();
      if (this.page === 'web') {
        this.refreshActive();
      }
      this.addLog('已导入设置备份');
      promptAction.showToast({ message: '设置备份已导入' });
    } catch (e) {
      promptAction.showToast({ message: '不是有效的设置备份文件' });
    }
  }

  // 书签导出为 JSON 文件
  private exportBookmarks(): void {
    if (this.bookmarks.length === 0) {
      promptAction.showToast({ message: '暂无可导出的书签' });
      return;
    }
    try {
      const content: string = serializeBookmarks(this.bookmarks);
      const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
      options.newFileNames = ['LiuliBrowser-bookmarks-' + Date.now().toString() + '.json'];
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.save(options).then((result: Array<string>) => {
        if (result.length === 0) {
          return;
        }
        try {
          const path: string = new fileUri.FileUri(result[0]).path;
          const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
          fileIo.writeSync(file.fd, content);
          fileIo.closeSync(file);
          this.addLog('已导出书签 ' + this.bookmarks.length.toString() + ' 个');
          promptAction.showToast({ message: '已导出 ' + this.bookmarks.length.toString() + ' 个书签' });
        } catch (e) {
          this.addLog('书签导出写入失败');
          promptAction.showToast({ message: '导出失败，请重试' });
        }
      }).catch((err: BusinessError) => {
        this.addLog('书签导出取消或失败');
      });
    } catch (e) {
      this.addLog('书签导出失败');
      promptAction.showToast({ message: '导出失败，请重试' });
    }
  }

  // 从 JSON 文件导入书签，按 URL 去重合并
  private importBookmarks(): void {
    try {
      const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
      options.maxSelectNumber = 1;
      options.fileSuffixFilters = ['书签文件|.json'];
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.select(options).then((result: Array<string>) => {
        if (result.length === 0) {
          return;
        }
        try {
          const path: string = new fileUri.FileUri(result[0]).path;
          const text: string = fileIo.readTextSync(path);
          this.applyImportedBookmarks(text);
        } catch (e) {
          this.addLog('书签导入读取失败');
          promptAction.showToast({ message: '导入失败，请检查文件' });
        }
      }).catch((err: BusinessError) => {
        this.addLog('书签导入取消或失败');
      });
    } catch (e) {
      this.addLog('书签导入失败');
      promptAction.showToast({ message: '导入失败，请重试' });
    }
  }

  private applyImportedBookmarks(text: string): void {
    try {
      const added: FavItem[] = parseImportedBookmarks(text, this.bookmarks,
        (url: string) => this.titleOfUrl(url));
      if (added.length === 0) {
        promptAction.showToast({ message: '没有可导入的新书签' });
        return;
      }
      this.bookmarks = this.bookmarks.concat(added);
      this.persistState();
      this.addLog('已导入书签 ' + added.length.toString() + ' 个');
      promptAction.showToast({ message: '已导入 ' + added.length.toString() + ' 个书签' });
    } catch (e) {
      this.addLog('书签导入格式错误');
      promptAction.showToast({ message: '文件格式不正确' });
    }
  }

  // 网页 target="_blank" / window.open 新窗口：接管到新标签页并在当前页打开
  private openWindowInNewTab(handler: webview.WebWindowNewHandler, incognito: boolean): void {
    if (!this.canOpenNewTab()) {
      return;
    }
    try {
      this.resetExternalGuard();
      const t: TabInfo = this.createTabInfo('', '新标签页', incognito);
      this.mountTab(t.id);
      const controller: webview.WebviewController = this.controllerOf(t.id);
      handler.setWebController(controller);
      this.tabInfos = this.tabInfos.concat([t]);
      this.activeTabId = t.id;
      this.trimMountedTabs();
      this.activeIncognito = incognito;
      this.overlay = '';
      this.page = 'web';
      this.url = '';
      this.pageLoading = true;
      this.loadProgress = 5;
      this.loadError = '';
      this.topCollapsed = false;
      this.dockCollapsed = false;
      this.lastScrollY = -1;
      this.tabProgress.set(t.id, 5);
      this.addLog('新窗口打开 → 标签 #' + t.id.toString());
      this.scheduleAutoHide();
    } catch (e) {
      this.addLog('新窗口打开失败');
    }
  }

  private newTab(): void {
    if (!this.canOpenNewTab()) {
      return;
    }
    this.clearTabUndo();
    this.captureActiveTabSnapshot();
    this.resetExternalGuard();
    const keepIncognito: boolean = this.activeIncognito;
    const t: TabInfo = this.createTabInfo('', keepIncognito ? '无痕浏览' : '开始页', keepIncognito);
    this.tabInfos = this.tabInfos.concat([t]);
    this.mountTab(t.id);
    this.syncActiveTab();
    this.overlay = '';
    this.persistState();
  }

  // 开始页无痕按钮：在当前标签上进入 / 退出无痕模式，不新建标签页。
  // 切换后重建该标签的 Web 控制器，确保 ArkWeb 的 incognitoMode 真正按新模式初始化。
  private toggleIncognitoMode(): void {
    const t: TabInfo = this.activeTabInfo();
    if (t.id === -1 || this.page !== 'start' || t.url.length > 0) {
      return;
    }
    const next: boolean = !t.incognito;
    this.clearTabUndo();
    this.resetExternalGuard();
    this.cleanupRemovedTab(t.id);
    this.pendingRestoreScroll.delete(t.id);
    this.tabScrollY.delete(t.id);
    this.tabSrc.set(t.id, 'about:blank');
    this.pendingClearHistory.add(t.id);
    const updated: TabInfo = {
      id: t.id,
      title: next ? '无痕浏览' : '开始页',
      url: '',
      glyph: next ? '◐' : '✦',
      color: next ? AppColors.NEUTRAL_1 : HISTORY_COLORS[(t.id - 1) % HISTORY_COLORS.length],
      incognito: next,
      lastVisited: Date.now()
    };
    this.tabInfos = this.tabInfos.map((x: TabInfo) => x.id === t.id ? updated : x);
    this.mountTab(t.id);
    this.syncActiveTab();
    this.overlay = '';
    this.page = 'start';
    this.persistState();
    this.addLog(next ? '进入无痕模式' : '退出无痕模式');
    promptAction.showToast({ message: next ? '已进入无痕模式' : '已退出无痕模式' });
  }

  private newIncognitoTab(): void {
    if (!this.canOpenNewTab()) {
      return;
    }
    this.clearTabUndo();
    this.captureActiveTabSnapshot();
    const t: TabInfo = this.createTabInfo('', '无痕浏览', true);
    this.tabInfos = this.tabInfos.concat([t]);
    this.mountTab(t.id);
    this.syncActiveTab();
    this.overlay = '';
    this.persistState();
    promptAction.showToast({ message: '已打开无痕标签页' });
  }

  private captureTabSnapshot(tabId: number): void {
    const t: TabInfo = this.tabInfoById(tabId);
    if (t.id === -1 || t.url.length === 0) {
      return;
    }
    if (!this.attachedTabs.has(tabId)) {
      return;
    }
    try {
      const snapshot = this.getUIContext().getComponentSnapshot();
      snapshot.get('webpage_' + tabId.toString(), (err: BusinessError, pixelMap: image.PixelMap) => {
        if (err || !pixelMap) {
          return;
        }
        try {
          pixelMap.scale(0.25, 0.25).then(() => {
            this.storeTabSnapshot(tabId, pixelMap);
          }).catch((scaleErr: BusinessError) => {
            this.storeTabSnapshot(tabId, pixelMap);
          });
        } catch (e) {
          this.storeTabSnapshot(tabId, pixelMap);
        }
      });
    } catch (e) {
      this.logError('captureTabSnapshot');
    }
  }

  private storeTabSnapshot(tabId: number, pixelMap: image.PixelMap): void {
    if (!this.hasTab(tabId)) {
      return;
    }
    this.tabSnapshots.delete(tabId);
    this.tabSnapshots.set(tabId, pixelMap);
    while (this.tabSnapshots.size > MAX_TAB_SNAPSHOTS) {
      const oldest: number | undefined = this.tabSnapshots.keys().next().value;
      if (oldest === undefined) {
        break;
      }
      this.tabSnapshots.delete(oldest);
    }
    this.tabSnapshotTick = this.tabSnapshotTick + 1;
  }

  private captureActiveTabSnapshot(): void {
    this.captureTabSnapshot(this.activeTabId);
  }

  private openTabsOverlay(): void {
    this.captureActiveTabSnapshot();
    this.overlay = 'tabs';
  }

  private switchTab(id: number): void {
    if (id !== this.activeTabId) {
      this.captureTabSnapshot(this.activeTabId);
    }
    let found: boolean = false;
    for (let i = 0; i < this.tabInfos.length; i++) {
      if (this.tabInfos[i].id === id) {
        found = true;
      }
    }
    if (!found) {
      return;
    }
    this.activeTabId = id;
    this.mountTab(id);
    this.touchTabVisit(id);
    this.readingMode = false;
    this.pageTranslated = false;
    this.syncActiveTab();
    this.overlay = '';
    this.clearTabUndo();
    this.dockCollapsed = false;
    this.lastScrollY = -1;
    this.applyCookiePolicy(this.siteHost());
    this.persistState();
  }

  private closeTab(id: number): void {
    let idx: number = -1;
    for (let i = 0; i < this.tabInfos.length; i++) {
      if (this.tabInfos[i].id === id) {
        idx = i;
      }
    }
    if (idx < 0) {
      return;
    }
    this.vibrateTap(25);
    const closedInfo: TabInfo = this.tabInfos[idx];
    const closedIndex: number = idx;
    const closedScrollRaw: number | undefined = this.tabScrollY.get(id);
    const closedScroll: number = closedScrollRaw === undefined ? 0 : closedScrollRaw;
    if (this.tabInfos.length === 1) {
      this.controllers.delete(id);
    this.mountedTabs.delete(id);
      this.tabSrc.delete(id);
      this.attachedTabs.delete(id);
      this.tabProgress.delete(id);
      this.tabError.delete(id);
      this.historyByTab.delete(id);
      this.tabSnapshots.delete(id);
      this.tabScrollY.delete(id);
      this.sniffStore.delete(id);
      this.sniffedResources = [];
      this.tabPageBeginTs.delete(id);
      this.clearWebHost(id);
      const fresh: TabInfo = this.createTabInfo('', '开始页', false);
      this.tabInfos = [fresh];
      this.syncActiveTab();
      this.overlay = '';
      this.persistState();
      this.showTabUndoKind(closedInfo, closedIndex, closedScroll, 'singleLast');
      return;
    }
    const wasActive: boolean = this.activeTabId === id;
    const rest: TabInfo[] = this.tabInfos.filter((t: TabInfo) => t.id !== id);
    this.controllers.delete(id);
    this.mountedTabs.delete(id);
    this.tabSrc.delete(id);
    this.attachedTabs.delete(id);
    this.tabProgress.delete(id);
    this.tabError.delete(id);
    this.historyByTab.delete(id);
    this.tabSnapshots.delete(id);
    this.tabScrollY.delete(id);
    this.sniffStore.delete(id);
    this.tabPageBeginTs.delete(id);
    this.clearWebHost(id);
    this.tabInfos = rest;
    if (wasActive) {
      let nextIdx: number = idx;
      if (nextIdx >= rest.length) {
        nextIdx = rest.length - 1;
      }
      this.activeTabId = rest[nextIdx].id;
      this.syncActiveTab();
    }
    this.persistState();
    this.showTabUndo(closedInfo, closedIndex, closedScroll);
  }

  private clearTabUndo(): void {
    if (this.tabUndoTimer >= 0) {
      clearTimeout(this.tabUndoTimer);
      this.tabUndoTimer = -1;
    }
    this.tabUndoTitle = '';
    this.tabUndoInfos = [];
    this.tabUndoIndices = [];
    this.tabUndoScrolls = [];
    this.tabUndoKind = '';
    this.tabUndoActiveId = 0;
  }

  private showTabUndoBatch(infos: TabInfo[], indices: number[], scrolls: number[], title: string, kind: string, activeId: number): void {
    if (this.tabUndoTimer >= 0) {
      clearTimeout(this.tabUndoTimer);
      this.tabUndoTimer = -1;
    }
    this.tabUndoInfos = infos;
    this.tabUndoIndices = indices;
    this.tabUndoScrolls = scrolls;
    this.tabUndoKind = kind;
    this.tabUndoActiveId = activeId;
    this.tabUndoTitle = title;
    this.tabUndoTimer = setTimeout(() => {
      this.tabUndoTimer = -1;
      this.tabUndoTitle = '';
      this.tabUndoInfos = [];
      this.tabUndoIndices = [];
      this.tabUndoScrolls = [];
      this.tabUndoKind = '';
      this.tabUndoActiveId = 0;
    }, 4000);
  }

  private showTabUndo(info: TabInfo, idx: number, scroll: number): void {
    this.showTabUndoKind(info, idx, scroll, 'single');
  }

  private showTabUndoKind(info: TabInfo, idx: number, scroll: number, kind: string): void {
    const raw: string = info.title.length > 0 ? info.title : (info.url.length > 0 ? info.url : (info.incognito ? '无痕浏览' : '新标签页'));
    const label: string = raw.length > 10 ? raw.substring(0, 10) + '…' : raw;
    this.showTabUndoBatch([info], [idx], [scroll], '已关闭「' + label + '」', kind, 0);
  }

  private undoCloseTab(): void {
    const infos: TabInfo[] = this.tabUndoInfos;
    const indices: number[] = this.tabUndoIndices;
    const scrolls: number[] = this.tabUndoScrolls;
    if (infos.length === 0) {
      return;
    }
    const kind: string = this.tabUndoKind;
    let base: TabInfo[] = this.tabInfos.slice();
    const replacesFresh: boolean = (kind === 'all' || kind === 'singleLast') && base.length === 1 &&
      base[0].url.length === 0 && !base[0].incognito && base[0].title === '开始页';
    const projected: number = base.length - (replacesFresh ? 1 : 0) + infos.length;
    if (projected > MAX_TABS) {
      promptAction.showToast({ message: '标签页已达上限，无法恢复' });
      return;
    }
    if (replacesFresh) {
      base = [];
    }
    this.resetExternalGuard();
    let restoredActive: number = 0;
    for (let i = 0; i < infos.length; i++) {
      const info: TabInfo = infos[i];
      const restored: TabInfo = this.createTabInfo(info.url, info.title, info.incognito);
      const restoreY: number = i < scrolls.length ? scrolls[i] : 0;
      if (restoreY > 0) {
        this.pendingRestoreScroll.set(restored.id, restoreY);
      }
      const idx: number = i < indices.length ? indices[i] : base.length;
      let pos: number = idx;
      if (pos < 0) {
        pos = 0;
      }
      if (pos > base.length) {
        pos = base.length;
      }
      base.splice(pos, 0, restored);
      if (kind === 'single' || kind === 'singleLast') {
        restoredActive = restored.id;
      } else if (kind === 'all' && info.id === this.tabUndoActiveId) {
        restoredActive = restored.id;
      }
    }
    this.tabInfos = base;
    if (restoredActive === 0 && (kind === 'all' || kind === 'singleLast') && base.length > 0) {
      restoredActive = base[0].id;
    }
    if (restoredActive !== 0) {
      this.activeTabId = restoredActive;
      this.mountTab(restoredActive);
      this.syncActiveTab();
    }
    this.persistState();
    this.clearTabUndo();
    promptAction.showToast({ message: '已恢复标签页' });
  }

  private async loadPrefValues(p: preferences.Preferences, keys: string[],
    defs: preferences.ValueType[]): Promise<preferences.ValueType[]> {
    const tasks: Promise<preferences.ValueType>[] = [];
    for (let i = 0; i < keys.length; i++) {
      const key: string = keys[i];
      const def: preferences.ValueType = defs[i];
      const task: Promise<preferences.ValueType> = p.get(key, def).catch((err: BusinessError) => {
        return def;
      });
      tasks.push(task);
    }
    return await Promise.all(tasks);
  }

  private async initStore(): Promise<void> {
    try {
      const ctx = this.getUIContext().getHostContext();
      if (!ctx) {
        return;
      }
      this.pref = await preferences.getPreferences(ctx, 'glassbrowser_store');
    } catch (e) {
      this.addLog('本地存储初始化失败');
      return;
    }
    const p: preferences.Preferences | null = this.pref;
    if (p === null) {
      return;
    }
    const prefKeys: string[] = ['maliciousBlockEnabled', 'maliciousWhitelist', 'maliciousBlockRecords',
      'maliciousBlockedCount', 'onboardingDone', 'settings', 'bookmarks', 'adblockDomains', 'adblockPaths',
      'adblockSelectors', 'adblockUpdatedAt', 'adblockLastUpdateTs', 'adblockAutoUpdate', 'adblockSubs',
      'adblockCustomRules', 'siteOverrides', 'sitePermissions', 'history', 'downloads', 'userScriptsEnabled',
      'userScripts', 'tabs', 'activeIndex', 'readingStyle', 'translateTarget', 'adblockRuleVersion'];
    const prefDefaults: preferences.ValueType[] = [true, '[]', '[]', 0, false, '', '', '', '', '', '',
      0, 'off', '', '', '', '', '', '', '1', '', '', 0, 'paper18', 'zh', 0];
    const vv: preferences.ValueType[] = await this.loadPrefValues(p, prefKeys, prefDefaults);
    try {
      const maliciousRaw: preferences.ValueType = vv[0];
      this.maliciousBlockEnabled = !(maliciousRaw === false || maliciousRaw === '0');
      const wlStr: string = vv[1] as string;
      if (wlStr.length > 0) {
        try {
          const parsedWl: string[] = JSON.parse(wlStr) as string[];
          if (Array.isArray(parsedWl)) {
            this.maliciousWhitelist = parsedWl;
          }
        } catch (e) {
          this.logError('maliciousWhitelist');
        }
      }
      const recStr: string = vv[2] as string;
      if (recStr.length > 0) {
        try {
          const parsedRec: MaliciousBlockRecord[] = JSON.parse(recStr) as MaliciousBlockRecord[];
          if (Array.isArray(parsedRec)) {
            this.maliciousBlockRecords = parsedRec;
          }
        } catch (e) {
          this.logError('maliciousBlockRecords');
        }
      }
      const cntRaw: preferences.ValueType = vv[3];
      this.maliciousBlockedCount = typeof cntRaw === 'number' ? cntRaw as number : 0;
      const onboardingDone: boolean = vv[4] as boolean;
      if (!onboardingDone) {
        this.showOnboarding = true;
      }
      const settingsStr: string = vv[5] as string;
      if (settingsStr.length > 0) {
        const st: StoreSettings | null = parseStoreSettings(settingsStr);
        if (st !== null) {
          this.applyStoreSettings(st);
        }
      }
    } catch (e) {
      this.addLog('设置读取失败');
    }
    try {
      const rs: string = vv[23] as string;
      if (this.isValidReadingStyle(rs)) {
        this.readingStyle = rs;
      }
      const tt: string = vv[24] as string;
      if (this.translateTargetLabelOf(tt).length > 0) {
        this.translateTarget = tt;
      }
    } catch (e) {
      this.logError('initStore');
    }
    this.activateDownloadFolder();
    try {
      webview.WebCookieManager.putAcceptCookieEnabled(this.cookiesEnabled);
    } catch (e) {
      this.logError('initStore');
    }
    try {
      const bStr: string = vv[6] as string;
      if (bStr.length > 0) {
        this.bookmarks = parseBookmarksStorage(bStr);
      }
      const adDomainsStr: string = vv[7] as string;
      if (adDomainsStr.length > 0) {
        const parsedDomains: string[] = JSON.parse(adDomainsStr) as string[];
        if (Array.isArray(parsedDomains)) {
          this.adblockDomains = parsedDomains;
        }
      }
      const adPathsStr: string = vv[8] as string;
      if (adPathsStr.length > 0) {
        const parsedPaths: string[] = JSON.parse(adPathsStr) as string[];
        if (Array.isArray(parsedPaths)) {
          this.adblockPathRules = parsedPaths;
        }
      }
      this.rebuildAdblockDomainSet();
      const adSelectorsStr: string = vv[9] as string;
      if (adSelectorsStr.length > 0) {
        const parsedSelectors: string[] = JSON.parse(adSelectorsStr) as string[];
        if (Array.isArray(parsedSelectors)) {
          this.adblockSelectors = parsedSelectors;
        }
      }
      this.adblockUpdatedAt = vv[10] as string;
      this.adblockLastUpdateTs = vv[11] as number;
      const autoVal: string = vv[12] as string;
      if (autoVal === 'daily' || autoVal === '3days' || autoVal === 'weekly' || autoVal === 'monthly') {
        this.adblockAutoUpdate = autoVal;
      }
      const subStr: string = vv[13] as string;
      if (subStr.length > 0) {
        const parsedSubs: AdblockSub[] = JSON.parse(subStr) as AdblockSub[];
        if (Array.isArray(parsedSubs)) {
          this.adblockSubs = parsedSubs;
        }
      }
      const crStr: string = vv[14] as string;
      if (crStr.length > 0) {
        const parsedCr: CustomAdRule[] = JSON.parse(crStr) as CustomAdRule[];
        if (Array.isArray(parsedCr)) {
          this.adblockCustomRules = parsedCr;
        }
      }
      this.adblockBaseDomains = this.adblockDomains.slice();
      this.adblockBaseSelectors = this.adblockSelectors.slice();
      this.adblockBasePaths = this.adblockPathRules.slice();
      this.adblockRuleVersion = vv[25] as number;
      if (this.adblockRuleVersion < 2 || this.adblockBaseDomains.indexOf('baidu.com') >= 0) {
        // 规则引擎 v2：旧版会把带路径的 ||域名/路径 及 $domain 规则误当成整域屏蔽，
        // 且把域名限定样式当成全局样式；升级后清空旧规则并后台重新拉取干净规则
        this.adblockBaseDomains = [];
        this.adblockBasePaths = [];
        this.adblockBaseSelectors = [];
        this.adblockDomains = [];
        this.adblockPathRules = [];
        this.adblockSelectors = [];
        this.adblockRuleVersion = 2;
        this.adblockResetForBaidu = true;
      }
      this.rebuildEffectiveAdblock();
      const soStr: string = vv[15] as string;
      if (soStr.length > 0) {
        const parsedOverrides: SiteOverride[] = JSON.parse(soStr) as SiteOverride[];
        if (Array.isArray(parsedOverrides)) {
          this.siteOverrides = normalizeSiteOverrides(parsedOverrides);
        }
      }
      const spStr: string = vv[16] as string;
      if (spStr.length > 0) {
        const parsedRules: LegacyPermissionRule[] = JSON.parse(spStr) as LegacyPermissionRule[];
        if (Array.isArray(parsedRules)) {
          this.sitePermissions = normalizeSitePermissions(parsedRules);
        }
      }
    } catch (e) {
      this.addLog('书签读取失败');
    }
    try {
      const hStr: string = vv[17] as string;
      if (hStr.length > 0) {
        this.history = parseHistoryStorage(hStr);
      }
    } catch (e) {
      this.addLog('历史记录读取失败');
    }
    try {
      const dStr: string = vv[18] as string;
      if (dStr.length > 0) {
        this.downloads = parseDownloadsStorage(dStr);
      }
      this.reconcileDownloads();
    } catch (e) {
      this.addLog('下载记录读取失败');
    }
    try {
      const ueStr: string = vv[19] as string;
      this.userScriptsEnabled = ueStr !== '0';
      const usStr: string = vv[20] as string;
      if (usStr.length > 0) {
        const parsedScripts: UserScript[] = JSON.parse(usStr) as UserScript[];
        this.userScripts = syncInstalledBuiltinScripts(normalizeUserScripts(parsedScripts));
      }
      this.refreshUserScriptInjection();
    } catch (e) {
      this.addLog('用户脚本读取失败');
      this.refreshUserScriptInjection();
    }
    try {
      const tStr: string = vv[21] as string;
      const stored: StoredTab[] = parseStoredTabs(tStr);
      const untouched: boolean = this.tabInfos.length === 1 && this.tabInfos[0].url.length === 0;
      if (shouldRestoreTabs(stored, untouched, this.startupMode)) {
        this.controllers.clear();
        this.tabSrc.clear();
        this.attachedTabs.clear();
        this.tabProgress.clear();
        this.tabError.clear();
        const restored = buildRestoredTabs(stored, this.nextTabId);
        for (let i = 0; i < restored.infos.length; i++) {
          const info: TabInfo = restored.infos[i];
          this.tabSrc.set(info.id, info.url.length > 0 ? info.url : 'about:blank');
        }
        this.tabInfos = restored.infos;
        this.nextTabId = restored.nextId;
        const savedIdx: number = vv[22] as number;
        const pick: number = normalizeActiveTabIndex(savedIdx, restored.infos.length);
        this.activeTabId = restored.infos[pick].id;
        this.mountTab(this.activeTabId);
        this.touchTabVisit(this.activeTabId);
        this.syncActiveTab();
      }
    } catch (e) {
      this.addLog('标签页读取失败');
    }
    this.pruneInactiveTabs();
    this.addLog('本地数据已加载 · 书签 ' + this.bookmarks.length.toString() + ' · 历史 ' + this.history.length.toString());
    this.applyStartupPage();
    if (this.adblockResetForBaidu) {
      this.adblockResetForBaidu = false;
      this.addLog('广告规则引擎已升级，已清空旧规则并重新拉取');
      setTimeout(() => {
        this.refreshAdblockRules(true);
      }, 1200);
      this.persistState();
    }
    setTimeout(() => {
      this.checkAdblockAutoUpdate();
      this.pruneInactiveTabs();
    }, 1600);
  }

  private applyStartupPage(): void {
    if (this.startupMode !== 'url') {
      return;
    }
    let u: string = this.startupUrl.trim();
    if (u.length === 0) {
      return;
    }
    if (u.indexOf('http://') !== 0 && u.indexOf('https://') !== 0) {
      u = 'https://' + u;
    }
    if (hostOf(u).length === 0) {
      return;
    }
    const untouched: boolean = this.tabInfos.length === 1 && this.tabInfos[0].url.length === 0;
    if (!untouched) {
      return;
    }
    const target: string = u;
    let tries: number = 0;
    const attempt = (): void => {
      if (this.startupMode !== 'url' || this.startupUrl.trim().length === 0) {
        return;
      }
      const c: webview.WebviewController | undefined = this.controllers.get(this.activeTabId);
      if (c !== undefined && this.attachedTabs.has(this.activeTabId)) {
        this.openUrl(target);
        return;
      }
      tries = tries + 1;
      if (tries < 12) {
        setTimeout(attempt, 250);
      }
    };
    setTimeout(attempt, 200);
  }

  private clearAddressInput(): void {
    this.resetAddressSuggestions();
    this.draftUrl = '';
    this.draftUrlInput = '';
  }

  private setStartupMode(mode: string): void {
    this.startupMode = mode;
    this.restoreTabs = mode === 'restore';
    this.persistState();
  }

  private isValidAppIconStyle(style: string): boolean {
    return style === 'flow_ring' || style === 'glass_l' || style === 'prism_window' ||
      style === 'flow_lens' || style === 'glass_orb';
  }

  private appIconLabel(): string {
    if (this.appIconStyle === 'glass_l') {
      return '玻璃 L';
    }
    if (this.appIconStyle === 'prism_window') {
      return '折光窗口';
    }
    if (this.appIconStyle === 'flow_lens') {
      return '流波镜';
    }
    if (this.appIconStyle === 'glass_orb') {
      return '玻璃棱镜';
    }
    return '流光环';
  }

  private alternateIconNameOf(style: string): string {
    if (style === 'glass_l') {
      return 'liuli_glass_l';
    }
    if (style === 'prism_window') {
      return 'liuli_prism_window';
    }
    if (style === 'flow_lens') {
      return 'liuli_flow_lens';
    }
    if (style === 'glass_orb') {
      return 'liuli_glass_orb';
    }
    return '';
  }

  private setAppIconStyle(style: string): void {
    if (!this.isValidAppIconStyle(style) || style === this.appIconStyle || this.iconSwitching) {
      return;
    }
    const alternateName: string = this.alternateIconNameOf(style);
    this.iconSwitching = true;
    try {
      bundleManager.setAlternateIcon(alternateName).then(() => {
        this.iconSwitching = false;
        this.appIconStyle = style;
        this.persistState();
        this.vibrateTap(20);
        promptAction.showToast({ message: '已切换为 ' + this.appIconLabel() });
        this.addLog('应用图标已切换为 ' + this.appIconLabel());
      }).catch((err: BusinessError) => {
        this.iconSwitching = false;
        this.addLog('应用图标切换失败：' + (err.message.length > 0 ? err.message : '未知错误'));
        promptAction.showToast({ message: '应用图标切换失败，请重试' });
      });
    } catch (e) {
      this.iconSwitching = false;
      this.addLog('应用图标切换失败');
      promptAction.showToast({ message: '应用图标切换失败，请重试' });
    }
  }

  // 恢复设置/导入备份后把桌面图标同步为当前保存的样式（不弹成功提示）
  private syncSystemAppIcon(style: string): void {
    if (this.iconSwitching || !this.isValidAppIconStyle(style)) {
      return;
    }
    const alternateName: string = this.alternateIconNameOf(style);
    this.iconSwitching = true;
    try {
      bundleManager.setAlternateIcon(alternateName).then(() => {
        this.iconSwitching = false;
      }).catch((err: BusinessError) => {
        this.iconSwitching = false;
        this.addLog('应用图标同步失败：' + (err.message.length > 0 ? err.message : '未知错误'));
      });
    } catch (e) {
      this.iconSwitching = false;
      this.addLog('应用图标同步失败');
    }
  }

  private persistState(): void {
    if (this.pref === null) {
      return;
    }
    this.persistDirty = true;
    if (this.persistTimer >= 0) {
      return;
    }
    this.persistTimer = setTimeout(() => {
      this.persistTimer = -1;
      if (this.persistDirty) {
        this.persistStateNow();
      }
    }, 180);
  }

  private putPrefIfChanged(p: preferences.Preferences, key: string, value: preferences.ValueType): boolean {
    const old: preferences.ValueType | undefined = this.persistedValues.get(key);
    if (old !== undefined && old === value) {
      return false;
    }
    p.putSync(key, value);
    this.persistedValues.set(key, value);
    return true;
  }

  private persistStateNow(): void {
    if (this.persistTimer >= 0) {
      clearTimeout(this.persistTimer);
      this.persistTimer = -1;
    }
    this.persistDirty = false;
    const p: preferences.Preferences | null = this.pref;
    if (p === null) {
      return;
    }
    try {
      let changed: boolean = false;
      const st: StoreSettings = this.buildStoreSettings();
      changed = this.putPrefIfChanged(p, 'settings', serializeStoreSettings(st)) || changed;
      changed = this.putPrefIfChanged(p, 'bookmarks', JSON.stringify(this.bookmarks)) || changed;
      changed = this.putPrefIfChanged(p, 'history', JSON.stringify(this.history)) || changed;
      changed = this.putPrefIfChanged(p, 'sitePermissions', JSON.stringify(this.sitePermissions)) || changed;
      changed = this.putPrefIfChanged(p, 'siteOverrides', JSON.stringify(this.siteOverrides)) || changed;
      changed = this.putPrefIfChanged(p, 'maliciousBlockEnabled', this.maliciousBlockEnabled) || changed;
      changed = this.putPrefIfChanged(p, 'maliciousWhitelist', JSON.stringify(this.maliciousWhitelist)) || changed;
      changed = this.putPrefIfChanged(p, 'maliciousBlockRecords', JSON.stringify(this.maliciousBlockRecords)) || changed;
      changed = this.putPrefIfChanged(p, 'maliciousBlockedCount', this.maliciousBlockedCount) || changed;
      changed = this.putPrefIfChanged(p, 'adblockDomains', JSON.stringify(this.adblockDomains)) || changed;
      changed = this.putPrefIfChanged(p, 'adblockSelectors', JSON.stringify(this.adblockSelectors)) || changed;
      changed = this.putPrefIfChanged(p, 'adblockPaths', JSON.stringify(this.adblockPathRules)) || changed;
      changed = this.putPrefIfChanged(p, 'adblockUpdatedAt', this.adblockUpdatedAt) || changed;
      changed = this.putPrefIfChanged(p, 'adblockLastUpdateTs', this.adblockLastUpdateTs) || changed;
      changed = this.putPrefIfChanged(p, 'adblockRuleVersion', this.adblockRuleVersion) || changed;
      changed = this.putPrefIfChanged(p, 'adblockAutoUpdate', this.adblockAutoUpdate) || changed;
      changed = this.putPrefIfChanged(p, 'adblockSubs', JSON.stringify(this.adblockSubs)) || changed;
      changed = this.putPrefIfChanged(p, 'adblockCustomRules', JSON.stringify(this.adblockCustomRules)) || changed;
      const persisted = serializeNormalTabs(this.tabInfos, this.activeTabId);
      changed = this.putPrefIfChanged(p, 'tabs', JSON.stringify(persisted.tabs)) || changed;
      changed = this.putPrefIfChanged(p, 'activeIndex', persisted.activeIndex) || changed;
      changed = this.putPrefIfChanged(p, 'downloads', JSON.stringify(downloadsForStorage(this.downloads))) || changed;
      changed = this.putPrefIfChanged(p, 'userScriptsEnabled', this.userScriptsEnabled ? '1' : '0') || changed;
      changed = this.putPrefIfChanged(p, 'userScripts', JSON.stringify(this.userScripts)) || changed;
      changed = this.putPrefIfChanged(p, 'readingStyle', this.readingStyle) || changed;
      changed = this.putPrefIfChanged(p, 'translateTarget', this.translateTarget) || changed;
      if (changed) {
        p.flush().catch((err: BusinessError) => {
        });
      }
    } catch (e) {
      this.logError('persistState');
    }
  }

  onPageShow(): void {
    setTimeout(() => {
      this.reconcileDownloads();
    }, 300);
  }

  onPageHide(): void {
    if (this.persistDirty) {
      this.persistStateNow();
    }
  }

  aboutToDisappear(): void {
    this.runExitCleanup();
    this.stopAdPickPolling();
    this.resetAddressSuggestions();
    this.cancelOverlayScrollRestore();
    if (this.persistDirty) {
      this.persistStateNow();
    }
    if (this.clockTimer >= 0) {
      clearInterval(this.clockTimer);
      this.clockTimer = -1;
    }
    if (this.toolbarSyncTimer >= 0) {
      clearInterval(this.toolbarSyncTimer);
      this.toolbarSyncTimer = -1;
    }
    this.clearHideTimer();
    this.clearTabUndo();
    if (this.mainWindow !== null) {
      try {
        this.mainWindow.off('keyboardHeightChange', this.keyboardListener);
      } catch (e) {
        this.logError('aboutToDisappear');
      }
      this.mainWindow = null;
    }
  }

  private pad2(n: number): string {
    return n < 10 ? '0' + n.toString() : n.toString();
  }

  private updateClock(): void {
    const d: Date = new Date();
    const h: number = d.getHours();
    if (h < 6) {
      this.greeting = '凌晨好';
    } else if (h < 11) {
      this.greeting = '上午好';
    } else if (h < 13) {
      this.greeting = '中午好';
    } else if (h < 18) {
      this.greeting = '下午好';
    } else {
      this.greeting = '晚上好';
    }
    const weeks: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    this.nowClock = (d.getMonth() + 1).toString() + '月' + d.getDate().toString() + '日 周' +
      weeks[d.getDay()] + ' ' + this.pad2(d.getHours()) + ':' + this.pad2(d.getMinutes());
  }

  private titleOfUrl(u: string): string {
    const h: string = hostOf(u);
    if (h.indexOf('apple') >= 0) {
      return 'Apple';
    }
    if (h.indexOf('github') >= 0) {
      return 'GitHub';
    }
    if (h.indexOf('bilibili') >= 0) {
      return '哔哩哔哩';
    }
    if (h.indexOf('coolapk') >= 0) {
      return '酷安';
    }
    if (h.indexOf('zhihu') >= 0) {
      return '知乎';
    }
    if (h.indexOf('bing') >= 0) {
      return '必应搜索';
    }
    if (h.indexOf('huawei') >= 0) {
      return '华为开发者';
    }
    return h.length > 0 ? h : '网页';
  }

  private systemFontZoom(): number {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const scale: number = ctx.config.fontSizeScale;
      if (scale > 0) {
        return Math.round(Math.min(200, Math.max(85, scale * 100)));
      }
    } catch (e) {
      this.logError('systemFontZoom');
    }
    return this.fontZoom;
  }

  private effectiveFontZoom(): number {
    const h: string = hostOf(this.tabInfoById(this.activeTabId).url);
    return this.effectiveFontZoomFor(h);
  }

  private siteOverrideOf(host: string): SiteOverride {
    return findSiteOverride(this.siteOverrides, host);
  }

  private siteDetailOptionText(kind: string): string {
    return siteOptionCurrentText(kind, this.siteOverrideOf(this.siteDetailHost));
  }

  private effectiveFontZoomFor(host: string): number {
    const ov: SiteOverride = this.siteOverrideOf(host);
    const z: number = this.fontFollowSystem ? this.systemFontZoom() : this.fontZoom;
    return effectiveSiteFontZoom(ov.fontZoom, z, host, this.fontZoomExceptions);
  }

  private effectiveDesktopFor(host: string): boolean {
    return effectiveToggle(this.siteOverrideOf(host).desktop, this.desktopMode);
  }

  private effectiveJsFor(host: string): boolean {
    return effectiveToggle(this.siteOverrideOf(host).js, this.javaScriptEnabled);
  }

  private effectiveImagesFor(host: string): boolean {
    return effectiveToggle(this.siteOverrideOf(host).images, this.imagesAllowed);
  }

  private effectiveCookiesFor(host: string): boolean {
    return effectiveToggle(this.siteOverrideOf(host).cookies, this.cookiesEnabled);
  }

  private effectivePopupsFor(host: string): boolean {
    return effectiveToggle(this.siteOverrideOf(host).popups, this.popupEnabled);
  }

  private effectiveBackFor(host: string): boolean {
    return effectiveToggle(this.siteOverrideOf(host).back, this.backNoReload);
  }

  private siteHost(): string {
    return hostOf(this.tabInfoById(this.activeTabId).url).toLowerCase();
  }

  // revision 仅用于让构建函数直接依赖 @State webHostVersion，主机变化后触发 Web 属性刷新
  private webHostFor(id: number, revision: number): string {
    if (revision < 0) {
      return '';
    }
    const h: string | undefined = this.tabWebHost.get(id);
    if (h !== undefined && h.length > 0) {
      return h;
    }
    return hostOf(this.tabInfoById(id).url).toLowerCase();
  }

  private setWebHost(id: number, host: string): void {
    if (!this.hasTab(id)) {
      return;
    }
    const h: string = host.toLowerCase();
    if (h.length === 0) {
      return;
    }
    const cur: string = this.webHostFor(id, this.webHostVersion);
    if (cur === h) {
      return;
    }
    this.tabWebHost.set(id, h);
    this.webHostVersion = this.webHostVersion + 1;
  }

  private clearWebHost(id: number): void {
    if (this.tabWebHost.delete(id)) {
      this.webHostVersion = this.webHostVersion + 1;
    }
  }

  // 无痕页面只记录域名，不把路径/查询参数写进运行日志
  private logUrlFor(id: number, raw: string): string {
    const t: TabInfo = this.tabInfoById(id);
    if (t.incognito) {
      const h: string = hostOf(raw);
      return h.length > 0 ? '无痕页面 · ' + h : '无痕页面';
    }
    return raw;
  }

  private addCurrentSiteOverride(): void {
    const h: string = this.siteHost();
    if (h.length === 0) {
      promptAction.showToast({ message: '当前没有打开网页' });
      return;
    }
    const exists: boolean = this.siteOverrides.some((o: SiteOverride) => o.host === h);
    if (exists) {
      this.siteDetailHost = h;
      this.captureCurrentScroll();
      this.overlayReturn = 'siteOverrides';
      this.overlay = 'siteDetail';
      return;
    }
    const ov: SiteOverride = emptySiteOverride(h);
    const next: SiteOverride[] = [ov];
    for (let i = 0; i < this.siteOverrides.length; i++) {
      next.push(this.siteOverrides[i]);
    }
    this.siteOverrides = next;
    this.persistState();
    this.siteDetailHost = h;
    this.captureCurrentScroll();
    this.overlayReturn = 'siteOverrides';
    this.overlay = 'siteDetail';
  }

  private confirmDeleteSiteOverride(host: string): void {
    promptAction.showDialog({
      title: '恢复默认设置',
      message: '将删除 ' + host + ' 的全部独立设置，恢复为跟随全局设置。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '恢复默认', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        this.deleteSiteOverride(host);
      }
    }).catch((err: BusinessError) => {
    });
  }

  private deleteSiteOverride(host: string): void {
    const next: SiteOverride[] = [];
    for (let i = 0; i < this.siteOverrides.length; i++) {
      if (this.siteOverrides[i].host !== host) {
        next.push(this.siteOverrides[i]);
      }
    }
    this.siteOverrides = next;
    this.persistState();
    this.captureCurrentScroll();
    this.overlayReturn = this.siteOverridesParent;
    this.overlay = 'siteOverrides';
    this.applyAllWebPreferences();
    if (this.page === 'web') {
      this.refreshActive();
    }
  }

  private siteOverrideSummary(ov: SiteOverride): string {
    return siteOverrideSummaryText(ov);
  }

  private setSiteOverride(host: string, kind: string, value: string): void {
    this.siteOverrides = applySiteOverrideValue(this.siteOverrides, host, kind, value);
    this.persistState();
    this.applyAllWebPreferences();
    if (this.page === 'web') {
      this.refreshActive();
    }
    this.siteOptionKind = '';
  }

  private siteOptionTitle(): string {
    return siteOptionTitleText(this.siteOptionKind);
  }

  private siteOptionValues(): string[] {
    return siteOptionValuesText(this.siteOptionKind);
  }

  private siteOptionCurrent(): string {
    return siteOptionCurrentText(this.siteOptionKind, this.siteOverrideOf(this.siteDetailHost));
  }

  private chooseSiteOption(label: string): void {
    const kind: string = this.siteOptionKind;
    this.setSiteOverride(this.siteDetailHost, kind, siteOptionValueOfLabel(kind, label));
  }

  private siteOverrideList(): SiteOverride[] {
    return this.siteOverrides;
  }

  private filteredSiteOverrideList(): SiteOverride[] {
    return filterSiteOverrides(this.siteOverrides, this.siteOverrideQuery);
  }

  private confirmClearAllSiteOverrides(): void {
    const count: number = this.siteOverrideList().length;
    if (count === 0) {
      return;
    }
    promptAction.showDialog({
      title: '清空全部站点设置',
      message: '将删除 ' + count.toString() + ' 个网站的独立设置，全部恢复为跟随全局设置。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '清空', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        this.siteOverrides = [];
        this.siteOverrideQuery = '';
        this.persistState();
        this.applyAllWebPreferences();
        if (this.page === 'web') {
          this.refreshActive();
        }
        promptAction.showToast({ message: '已清空全部站点设置' });
      }
    }).catch((err: BusinessError) => {
    });
  }

  private addFontException(): void {
    let h: string = this.fontExceptionInput.trim().toLowerCase();
    if (h.indexOf('://') >= 0) {
      h = hostOf(h);
    }
    if (h.indexOf('/') >= 0) {
      h = h.split('/')[0];
    }
    if (h.indexOf(':') >= 0) {
      h = h.split(':')[0];
    }
    if (h.length === 0) {
      promptAction.showToast({ message: '请输入网站域名' });
      return;
    }
    if (this.fontZoomExceptions.indexOf(h) < 0) {
      const next: string[] = this.fontZoomExceptions.slice();
      next.push(h);
      this.fontZoomExceptions = next;
      this.persistState();
    }
    this.fontExceptionInput = '';
    this.showFontExceptionInput = false;
  }


  private handleContextMenu(event: OnContextMenuShowEvent): boolean {
    if (!event) {
      return false;
    }
    try {
      const link: string = event.param.getLinkUrl();
      const src: string = event.param.getSourceUrl();
      const text: string = event.param.getSelectionText();
      if (link.length > 0) {
        this.ctxMenuKind = 'link';
        this.ctxMenuLink = link;
      } else if (src.length > 0) {
        this.ctxMenuKind = 'image';
        this.ctxMenuImage = src;
      } else if (text.length > 0) {
        this.ctxMenuKind = 'text';
        this.ctxMenuText = text;
      } else {
        return false;
      }
      this.ctxMenuResult = event.result;
      this.overlay = 'contextMenu';
      this.topCollapsed = false;
      this.dockCollapsed = false;
      this.clearHideTimer();
      return true;
    } catch (e) {
      return false;
    }
  }

  private closeContextMenu(): void {
    if (this.ctxMenuResult !== undefined) {
      try {
        this.ctxMenuResult.closeContextMenu();
      } catch (e) {
        this.logError('closeContextMenu');
      }
      this.ctxMenuResult = undefined;
    }
    if (this.overlay === 'contextMenu') {
      this.overlay = '';
    }
    this.ctxMenuKind = '';
    this.ctxMenuLink = '';
    this.ctxMenuImage = '';
    this.ctxMenuText = '';
  }

  private copyTextValue(text: string, toast: string): void {
    try {
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      const board: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
      try {
        board.setDataSync(data);
        promptAction.showToast({ message: toast });
        return;
      } catch (e) {
        this.logError('copyTextValue');
      }
      board.setData(data).then(() => {
        promptAction.showToast({ message: toast });
      }).catch((err: BusinessError) => {
        promptAction.showToast({ message: '复制失败' });
      });
    } catch (e) {
      promptAction.showToast({ message: '复制失败' });
    }
  }

  private sniffedListOf(tabId: number): SniffedResource[] {
    const list: SniffedResource[] | undefined = this.sniffStore.get(tabId);
    return list === undefined ? [] : list;
  }

  private recordSniffedUrl(tabId: number, url: string, hint: string = ''): boolean {
    if (url.length === 0) {
      return false;
    }
    let list: SniffedResource[] | undefined = this.sniffStore.get(tabId);
    if (list === undefined) {
      list = [];
      this.sniffStore.set(tabId, list);
    }
    if (!mergeSniffedResource(list, url, SNIFF_MAX_RESOURCES, hint)) {
      return false;
    }
    if (tabId === this.activeTabId) {
      this.sniffedResources = list.slice();
    }
    return true;
  }

  private clearSniffedForTab(tabId: number): void {
    this.sniffStore.delete(tabId);
    if (tabId === this.activeTabId) {
      this.sniffedResources = [];
    }
  }

  private clearSniffedForActiveTab(): void {
    this.clearSniffedForTab(this.activeTabId);
    this.addLog('已清空资源嗅探列表');
    promptAction.showToast({ message: '已清空当前页面的嗅探结果' });
  }

  private openStreamPlayer(url: string, title: string): void {
    const lower: string = url.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
      promptAction.showToast({ message: '流媒体地址无效' });
      return;
    }
    this.playerUrl = url;
    this.playerTitle = title;
    this.playerHost = hostOf(url);
    this.overlayReturn = '';
    this.overlay = 'streamPlay';
    this.topCollapsed = false;
    this.dockCollapsed = false;
    this.clearHideTimer();
    this.addLog('流媒体播放: ' + this.playerHost);
  }

  private openResourceSniffer(): void {
    if (this.page !== 'web') {
      promptAction.showToast({ message: '打开网页后才能嗅探资源' });
      return;
    }
    const list: SniffedResource[] | undefined = this.sniffStore.get(this.activeTabId);
    this.sniffedResources = list === undefined ? [] : list.slice();
    this.overlay = 'resources';
    this.topCollapsed = false;
    this.dockCollapsed = false;
    this.clearHideTimer();
    this.refreshSniffFromPage();
    this.addLog('打开资源嗅探 · 当前已发现 ' + this.sniffedResources.length.toString() + ' 个资源');
  }

  private refreshSniffFromPage(): void {
    if (this.snifferScanning) {
      return;
    }
    const tabId: number = this.activeTabId;
    if (!this.hasTab(tabId) || !this.attachedTabs.has(tabId)) {
      return;
    }
    const c: webview.WebviewController = this.controllerOf(tabId);
    this.snifferScanning = true;
    const js: string = buildSnifferPageScript();
    try {
      c.runJavaScript(js, (err: BusinessError, result: string) => {
        this.snifferScanning = false;
        if (err) {
          this.addLog('资源嗅探扫描失败');
          return;
        }
        try {
          const items: SniffPageItem[] = JSON.parse(result) as SniffPageItem[];
          if (!Array.isArray(items)) {
            return;
          }
          let added: number = 0;
          for (let i = 0; i < items.length; i++) {
            const it: SniffPageItem = items[i];
            if (this.recordSniffedUrl(tabId, it.url, it.hint)) {
              added++;
            }
          }
          if (tabId === this.activeTabId) {
            this.sniffedResources = this.sniffedListOf(tabId).slice();
          }
          this.addLog('资源嗅探扫描完成 · 新增 ' + added.toString() + ' 个 · 共 ' + this.sniffedListOf(tabId).length.toString() + ' 个');
        } catch (e) {
          this.addLog('资源嗅探扫描结果解析失败');
        }
      });
    } catch (e) {
      this.snifferScanning = false;
      this.addLog('资源嗅探扫描调用失败');
    }
  }

  private recordSniffDiag(line: string): void {
    const old: number | undefined = this.sniffDiagMap.get(line);
    if (old === undefined) {
      this.sniffDiagMap.set(line, 1);
      this.sniffDiagOrder.push(line);
      if (this.sniffDiagOrder.length > 160) {
        const removed: string = this.sniffDiagOrder.shift() as string;
        this.sniffDiagMap.delete(removed);
      }
    } else {
      this.sniffDiagMap.set(line, old + 1);
    }
  }

  private buildSniffDiagText(pageLines: string[], hookActive: boolean = false): string {
    const parts: string[] = [];
    parts.push('流璃浏览器嗅探诊断（已脱敏：不含网址、域名、路径和查询参数）');
    parts.push('页面钩子: ' + (hookActive ? '已注入' : '未注入'));
    parts.push('');
    parts.push('【页面请求特征】');
    if (this.sniffDiagOrder.length === 0) {
      parts.push('（暂无，请刷新网页并播放视频后重试）');
    } else {
      for (let i = 0; i < this.sniffDiagOrder.length; i++) {
        const key: string = this.sniffDiagOrder[i];
        const cnt: number = this.sniffDiagMap.get(key) as number;
        parts.push(cnt > 1 ? key + ' ×' + cnt.toString() : key);
      }
    }
    parts.push('');
    parts.push('【页面响应特征】');
    if (pageLines.length === 0) {
      parts.push('（暂无响应特征记录）');
    } else {
      for (let i = 0; i < pageLines.length; i++) {
        parts.push(pageLines[i]);
      }
    }
    return parts.join('\n');
  }

  private copySniffDiagnostics(): void {
    const tabId: number = this.activeTabId;
    const finish = (pageLines: string[], hookActive: boolean): void => {
      this.copyTextValue(this.buildSniffDiagText(pageLines, hookActive),
        '已复制脱敏诊断信息（不含网址），可直接发给开发者');
    };
    if (this.page !== 'web' || !this.hasTab(tabId) || !this.attachedTabs.has(tabId)) {
      finish([], false);
      return;
    }
    try {
      const c: webview.WebviewController = this.controllerOf(tabId);
      const js: string = '(function(){var out={hook:false,lines:[]};try{out.hook=window.__liuliSniffHookReady===true;}catch(e){}try{if(typeof window.__liuliSniffDiagDrain==="function"){out.lines=JSON.parse(window.__liuliSniffDiagDrain());}}catch(e){}return JSON.stringify(out);})()';
      c.runJavaScript(js,
        (err: BusinessError, result: string) => {
          const lines: string[] = [];
          let hookActive: boolean = false;
          if (!err && result && result.length > 0) {
            try {
              const dump: SniffDiagDump = JSON.parse(result) as SniffDiagDump;
              hookActive = dump.hook === true;
              if (Array.isArray(dump.lines)) {
                for (let i = 0; i < dump.lines.length; i++) {
                  lines.push(String(dump.lines[i]));
                }
              }
            } catch (e) {
            }
          }
          finish(lines, hookActive);
        });
    } catch (e) {
      finish([], false);
    }
  }

  private sniffHttpHeaders(url: string): SniffRequestHeader {
    const h: SniffRequestHeader = {
      'User-Agent': this.resolveUserAgent(hostOf(this.url)),
      Referer: this.url,
      Accept: '*/*'
    };
    return h;
  }

  private async requestHlsText(client: http.HttpRequest, url: string, headers: SniffRequestHeader): Promise<string> {
    const options: http.HttpRequestOptions = {
      method: http.RequestMethod.GET,
      header: headers,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 15000,
      readTimeout: 30000
    };
    const resp: http.HttpResponse = await client.request(url, options);
    if (resp.responseCode !== 200 && resp.responseCode !== 206) {
      throw new Error('HTTP ' + resp.responseCode.toString());
    }
    if (typeof resp.result === 'string') {
      return resp.result as string;
    }
    return String(resp.result);
  }

  private async requestHlsBuffer(client: http.HttpRequest, url: string, headers: SniffRequestHeader,
    rangeStart: number, rangeEnd: number): Promise<ArrayBuffer> {
    const h: SniffRequestHeader = {
      'User-Agent': headers['User-Agent'],
      Referer: headers.Referer,
      Accept: headers.Accept
    };
    if (rangeStart >= 0 && rangeEnd >= rangeStart) {
      h.Range = 'bytes=' + rangeStart.toString() + '-' + rangeEnd.toString();
    }
    const options: http.HttpRequestOptions = {
      method: http.RequestMethod.GET,
      header: h,
      expectDataType: http.HttpDataType.ARRAY_BUFFER,
      connectTimeout: 15000,
      readTimeout: 60000,
      maxLimit: 64 * 1024 * 1024
    };
    const resp: http.HttpResponse = await client.request(url, options);
    if (resp.responseCode !== 200 && resp.responseCode !== 206) {
      throw new Error('HTTP ' + resp.responseCode.toString());
    }
    return resp.result as ArrayBuffer;
  }

  private hlsHexBytes(hex: string, fallbackSeq: number): Uint8Array {
    let clean: string = hex.trim().toLowerCase();
    if (clean.indexOf('0x') === 0) {
      clean = clean.substring(2);
    }
    const out: Uint8Array = new Uint8Array(16);
    let valid: boolean = clean.length > 0 && clean.length <= 32;
    if (valid) {
      for (let i = 0; i < clean.length; i++) {
        const c: string = clean.charAt(i);
        if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'))) {
          valid = false;
          break;
        }
      }
    }
    if (valid) {
      let pos: number = clean.length;
      for (let i = 15; i >= 0 && pos > 0; i--) {
        const start: number = Math.max(0, pos - 2);
        out[i] = parseInt(clean.substring(start, pos), 16);
        pos = start;
      }
      return out;
    }
    // 未给出 IV 时按 HLS 规范使用媒体序列号的大端 16 字节表示
    let seq: number = fallbackSeq;
    for (let i = 15; i >= 12; i--) {
      out[i] = seq & 0xff;
      seq = Math.floor(seq / 256);
    }
    return out;
  }

  private async decryptHlsSegment(data: ArrayBuffer, seg: HlsSegment, keyCache: Map<string, ArrayBuffer>,
    client: http.HttpRequest, headers: SniffRequestHeader): Promise<ArrayBuffer> {
    const method: string = seg.keyMethod.toUpperCase();
    if (method.length === 0 || method === 'NONE') {
      return data;
    }
    if (method !== 'AES-128') {
      throw new Error('不支持的流媒体加密方式: ' + method);
    }
    if (seg.keyUri.length === 0) {
      throw new Error('缺少解密密钥地址');
    }
    let keyData: ArrayBuffer | undefined = keyCache.get(seg.keyUri);
    if (keyData === undefined) {
      keyData = await this.requestHlsBuffer(client, seg.keyUri, headers, -1, -1);
      keyCache.set(seg.keyUri, keyData);
    }
    try {
      const keyBytes: Uint8Array = new Uint8Array(keyData);
      const iv: Uint8Array = this.hlsHexBytes(seg.keyIv, seg.seq);
      const gen = cryptoFramework.createSymKeyGenerator('AES128');
      const keyBlob: cryptoFramework.DataBlob = { data: keyBytes };
      const symKey = await gen.convertKey(keyBlob);
      const cipher = cryptoFramework.createCipher('AES128|CBC|PKCS7');
      const ivBlob: cryptoFramework.DataBlob = { data: iv };
      const spec: cryptoFramework.IvParamsSpec = { algName: 'IvParamsSpec', iv: ivBlob };
      await cipher.init(cryptoFramework.CryptoMode.DECRYPT_MODE, symKey, spec);
      const input: cryptoFramework.DataBlob = { data: new Uint8Array(data) };
      const out: cryptoFramework.DataBlob = await cipher.doFinal(input);
      const outBytes: Uint8Array = out.data;
      if (outBytes.byteOffset === 0 && outBytes.byteLength === outBytes.buffer.byteLength) {
        return outBytes.buffer as ArrayBuffer;
      }
      return outBytes.slice().buffer as ArrayBuffer;
    } catch (e) {
      const err: Error = e as Error;
      throw new Error('AES-128 解密失败: ' + err.message);
    }
  }

  private async startHlsDownload(name: string, url: string): Promise<void> {
    let dir: string = this.downloadDirPath();
    if (shouldUseChosenFolder(this.downloadSaveMode, this.downloadFolderUri)) {
      try {
        const folderPath: string = new fileUri.FileUri(this.downloadFolderUri).path;
        if (folderPath.length > 0 && fileIo.accessSync(folderPath)) {
          dir = folderPath;
        }
      } catch (e) {
        this.logError('startHlsDownload');
      }
    }
    if (dir.length === 0) {
      promptAction.showToast({ message: '无法获取下载目录' });
      return;
    }
    try {
      if (!fileIo.accessSync(dir)) {
        fileIo.mkdirSync(dir);
      }
    } catch (e) {
      this.logError('startHlsDownload');
    }
    const client: http.HttpRequest = http.createHttp();
    const headers: SniffRequestHeader = this.sniffHttpHeaders(url);
    let fullPath: string = '';
    let id: string = '';
    let fileHandle: fileIo.File | null = null;
    let bytes: number = 0;
    const startTs: number = Date.now();
    try {
      promptAction.showToast({ message: '正在解析流媒体清单…' });
      this.addLog('开始解析 HLS 流媒体');
      let playlistUrl: string = url;
      let text: string = await this.requestHlsText(client, playlistUrl, headers);
      let pl: HlsPlaylist = parseHlsPlaylist(text, playlistUrl);
      let hops: number = 0;
      while (pl.isMaster && pl.variantUrl.length > 0 && hops < 3) {
        playlistUrl = pl.variantUrl;
        text = await this.requestHlsText(client, playlistUrl, headers);
        pl = parseHlsPlaylist(text, playlistUrl);
        hops++;
      }
      if (pl.isMaster || pl.segments.length === 0) {
        throw new Error('清单中没有可用分片');
      }
      const outExt: string = hlsOutputExtension(pl);
      let baseName: string = sanitizeFileName(name.length > 0 ? name : 'video');
      try {
        baseName = baseName.replace(/\.(m3u8|m3u|mpd|txt)$/i, '');
      } catch (e) {
        this.logError('startHlsDownload');
      }
      if (baseName.length === 0) {
        baseName = 'video';
      }
      const itemName: string = baseName + '.' + outExt;
      fullPath = uniqueDownloadPath(dir, itemName, this.downloadStamp(), this.downloadUsedPaths());
      id = 'sniff-' + Date.now().toString();
      const rec: DownloadItem = createDownloadRecord(id, itemName, url);
      rec.path = fullPath;
      this.downloads = [rec].concat(this.downloads);
      this.assignedDownloadPaths.add(fullPath);
      this.addLog('资源嗅探合并下载: ' + itemName + ' · ' + pl.segments.length.toString() + ' 个分片');
      promptAction.showToast({ message: '开始合并下载：' + itemName + '（' + pl.segments.length.toString() + ' 个分片）' });
      const openedFile: fileIo.File = fileIo.openSync(fullPath,
        fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
      fileHandle = openedFile;
      if (pl.initUrl.length > 0) {
        const initData: ArrayBuffer = await this.requestHlsBuffer(client, pl.initUrl, headers, -1, -1);
        fileIo.writeSync(openedFile.fd, initData);
        bytes += initData.byteLength;
      }
      const keyCache: Map<string, ArrayBuffer> = new Map<string, ArrayBuffer>();
      const total: number = pl.segments.length;
      for (let i = 0; i < total; i++) {
        const seg: HlsSegment = pl.segments[i];
        let segData: ArrayBuffer = await this.requestHlsBuffer(client, seg.url, headers, seg.rangeStart, seg.rangeEnd);
        if (pl.encrypted) {
          segData = await this.decryptHlsSegment(segData, seg, keyCache, client, headers);
        }
        fileIo.writeSync(openedFile.fd, segData);
        bytes += segData.byteLength;
        if (i % 5 === 0 || i === total - 1) {
          const pct: number = Math.min(99, Math.round((i + 1) * 100 / total));
          const secs: number = Math.max(0.3, (Date.now() - startTs) / 1000);
          const speedText: string = Math.max(1, Math.round(bytes / 1024 / secs)).toString() + ' KB/s';
          this.updateDownloadProgress(id, pct, speedText);
        }
      }
      fileIo.closeSync(openedFile);
      fileHandle = null;
      this.setDownloadStatus(id, 'done', '');
      this.addLog('HLS 合并下载完成: ' + fullPath + ' · ' + bytes.toString() + ' B');
      promptAction.showToast({ message: '合并下载完成：' + itemName });
    } catch (e) {
      const err: Error = e as Error;
      try {
        if (fileHandle !== null) {
          fileIo.closeSync(fileHandle);
          fileHandle = null;
        }
      } catch (closeErr) {
        this.logError('startHlsDownload');
      }
      if (fullPath.length > 0) {
        try {
          if (fileIo.accessSync(fullPath)) {
            fileIo.unlinkSync(fullPath);
          }
        } catch (delErr) {
          this.logError('startHlsDownload');
        }
        this.assignedDownloadPaths.delete(fullPath);
        this.setDownloadStatus(id, 'failed', '合并下载失败');
      }
      this.addLog('HLS 合并下载失败: ' + (err.message.length > 0 ? err.message : '未知错误'));
      promptAction.showToast({ message: '合并下载失败：' + (err.message.length > 0 ? err.message : '请复制链接后重试') });
    } finally {
      try {
        client.destroy();
      } catch (e) {
        this.logError('startHlsDownload');
      }
    }
  }

  private isHlsResourceUrl(url: string, name: string): boolean {
    const lower: string = url.toLowerCase();
    const nameLower: string = name.toLowerCase();
    return lower.indexOf('m3u8') >= 0 || lower.indexOf('mpegurl') >= 0 || nameLower.endsWith('.m3u8') ||
      nameLower.endsWith('.m3u');
  }

  private async downloadSniffedResource(name: string, url: string): Promise<void> {
    const lower: string = url.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
      promptAction.showToast({ message: '资源地址无效，无法下载' });
      return;
    }
    if (this.isHlsResourceUrl(url, name)) {
      this.startHlsDownload(name, url);
      return;
    }
    if (lower.indexOf('.mpd') >= 0) {
      promptAction.showToast({ message: 'DASH 清单暂不支持合并下载，请复制链接使用专用工具' });
      return;
    }
    const itemName: string = sanitizeFileName(name.length > 0 ? name : 'resource');
    let dir: string = this.downloadDirPath();
    if (shouldUseChosenFolder(this.downloadSaveMode, this.downloadFolderUri)) {
      try {
        const folderPath: string = new fileUri.FileUri(this.downloadFolderUri).path;
        if (folderPath.length > 0 && fileIo.accessSync(folderPath)) {
          dir = folderPath;
        }
      } catch (e) {
        this.logError('downloadSniffedResource');
      }
    }
    if (dir.length === 0) {
      promptAction.showToast({ message: '无法获取下载目录' });
      return;
    }
    try {
      if (!fileIo.accessSync(dir)) {
        fileIo.mkdirSync(dir);
      }
    } catch (e) {
      this.logError('downloadSniffedResource');
    }
    const fullPath: string = uniqueDownloadPath(dir, itemName, this.downloadStamp(), this.downloadUsedPaths());
    const id: string = 'sniff-' + Date.now().toString();
    const rec: DownloadItem = createDownloadRecord(id, itemName, url);
    rec.path = fullPath;
    this.downloads = [rec].concat(this.downloads);
    this.assignedDownloadPaths.add(fullPath);
    this.addLog('资源嗅探下载: ' + itemName);
    promptAction.showToast({ message: '开始下载：' + itemName });
    const client: http.HttpRequest = http.createHttp();
    try {
      const headers: SniffRequestHeader = {
        'User-Agent': this.resolveUserAgent(hostOf(url)),
        Referer: this.url
      };
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.GET,
        header: headers,
        expectDataType: http.HttpDataType.ARRAY_BUFFER,
        connectTimeout: 15000,
        readTimeout: 180000
      };
      const resp: http.HttpResponse = await client.request(url, options);
      if (resp.responseCode !== http.ResponseCode.OK) {
        throw new Error('HTTP ' + resp.responseCode.toString());
      }
      const data: ArrayBuffer = resp.result as ArrayBuffer;
      const file = fileIo.openSync(fullPath, fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, data);
      fileIo.closeSync(file);
      this.setDownloadStatus(id, 'done', '');
      this.addLog('资源嗅探下载完成: ' + fullPath + ' · ' + data.byteLength.toString() + ' B');
      promptAction.showToast({ message: '下载完成：' + itemName });
    } catch (e) {
      this.assignedDownloadPaths.delete(fullPath);
      this.setDownloadStatus(id, 'failed', '下载失败');
      this.addLog('资源嗅探下载失败: ' + itemName);
      promptAction.showToast({ message: '下载失败：' + itemName + '（可复制链接后用其他工具下载）' });
    } finally {
      try {
        client.destroy();
      } catch (e) {
        this.logError('downloadSniffedResource');
      }
    }
  }

  private openLinkInNewTab(u: string, activate: boolean): void {
    if (!this.canOpenNewTab()) {
      return;
    }
    const lower: string = u.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0) || hostOf(u).length === 0) {
      promptAction.showToast({ message: '链接无法打开' });
      return;
    }
    const t: TabInfo = this.createTabInfo(u, this.titleOfUrl(u), this.activeTabInfo().incognito);
    this.tabNavAllowRedirectUntil.set(t.id, Date.now() + 10000);
    this.tabInfos = this.tabInfos.concat([t]);
    this.closeContextMenu();
    if (activate) {
      this.activeTabId = t.id;
      this.syncActiveTab();
    } else {
      promptAction.showToast({ message: '已在新标签页后台打开' });
    }
    this.addLog((activate ? '新标签页打开: ' : '后台标签打开: ') + u);
    this.persistState();
  }

  private async saveContextImage(): Promise<void> {
    const u: string = this.ctxMenuImage;
    const lower: string = u.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
      promptAction.showToast({ message: '图片地址无法下载' });
      return;
    }
    const client: http.HttpRequest = http.createHttp();
    try {
      const resp: http.HttpResponse = await client.request(u);
      if (resp.responseCode !== http.ResponseCode.OK) {
        promptAction.showToast({ message: '图片下载失败' });
        return;
      }
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const path: string = ctx.filesDir + '/image_' + Date.now().toString() + '.png';
      const file = fileIo.openSync(path, fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, resp.result as ArrayBuffer);
      fileIo.closeSync(file);
      this.addLog('图片已保存: ' + path);
      promptAction.showToast({ message: '图片已保存到应用文件目录' });
    } catch (e) {
      promptAction.showToast({ message: '图片下载失败' });
    } finally {
      client.destroy();
    }
  }

  private resolveUserAgent(host: string = ''): string {
    let mode: string = this.webUserAgent;
    const ov: SiteOverride = this.siteOverrideOf(host);
    if (ov.ua !== 'inherit') {
      mode = ov.ua;
    }
    // 电脑模式只在未显式选择浏览器标识（默认）时升级为 Windows Chrome；显式选择 iPhone/安卓等标识优先
    if (this.effectiveDesktopFor(host) && mode === 'default') {
      mode = 'winChrome';
    }
    if (mode === 'chrome') {
      mode = 'android';
    } else if (mode === 'safari') {
      mode = 'iphone';
    }
    if (mode === 'android') {
      return 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36';
    }
    if (mode === 'androidTablet') {
      return 'Mozilla/5.0 (Linux; Android 13; SM-X700) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
    }
    if (mode === 'iphone') {
      return 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';
    }
    if (mode === 'ipad') {
      return 'Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';
    }
    if (mode === 'winChrome') {
      return 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
    }
    if (mode === 'winIE11') {
      return 'Mozilla/5.0 (Windows NT 10.0; WOW64; Trident/7.0; rv:11.0) like Gecko';
    }
    if (mode === 'macos') {
      return 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15';
    }
    return this.defaultUserAgent.length > 0 ? this.defaultUserAgent : DESKTOP_USER_AGENT;
  }

  private applyDesktopUA(c: webview.WebviewController, host: string = ''): void {
    try {
      if (this.defaultUserAgent.length === 0) {
        try {
          this.defaultUserAgent = c.getUserAgent();
        } catch (e) {
          this.logError('applyDesktopUA');
        }
      }
      let ua: string = this.defaultUserAgent;
      ua = this.resolveUserAgent(host);
      if (ua.length > 0) {
        c.setCustomUserAgent(ua);
      }
    } catch (e) {
      this.logError('applyDesktopUA');
    }
  }

  private toggleDesktopMode(): void {
    this.desktopMode = !this.desktopMode;
    for (let i = 0; i < this.tabInfos.length; i++) {
      const id: number = this.tabInfos[i].id;
      const c: webview.WebviewController | undefined = this.controllers.get(id);
      if (c !== undefined && this.attachedTabs.has(id)) {
        this.applyDesktopUA(c, hostOf(this.tabInfoById(id).url));
      }
    }
    this.persistState();
    if (this.page === 'web') {
      this.refreshActive();
    }
    promptAction.showToast({ message: this.desktopMode ? '已切换为桌面版网站' : '已切换为移动版网站' });
  }

  private applyBackForwardCache(c: webview.WebviewController, host: string = ''): void {
    try {
      const opt: webview.BackForwardCacheOptions = new webview.BackForwardCacheOptions();
      opt.size = this.effectiveBackFor(host) ? 5 : 0;
      opt.timeToLive = 600;
      c.setBackForwardCacheOptions(opt);
    } catch (e) {
      this.logError('applyBackForwardCache');
    }
  }

  private applyCookiePolicy(host: string): void {
    try {
      webview.WebCookieManager.putAcceptCookieEnabled(this.effectiveCookiesFor(host));
    } catch (e) {
      this.logError('applyCookiePolicy');
    }
  }

  private applyAllWebPreferences(): void {
    this.applyCookiePolicy(this.siteHost());
    for (let i = 0; i < this.tabInfos.length; i++) {
      const id: number = this.tabInfos[i].id;
      const c: webview.WebviewController | undefined = this.controllers.get(id);
      if (c !== undefined && this.attachedTabs.has(id)) {
        const h: string = hostOf(this.tabInfoById(id).url);
        this.applyDesktopUA(c, h);
        this.applyBackForwardCache(c, h);
      }
    }
  }

  private uaModeLabel(mode: string): string {
    if (mode === 'android' || mode === 'chrome') {
      return '安卓手机';
    }
    if (mode === 'androidTablet') {
      return '安卓平板';
    }
    if (mode === 'iphone' || mode === 'safari') {
      return 'iPhone';
    }
    if (mode === 'ipad') {
      return 'iPad';
    }
    if (mode === 'winChrome') {
      return 'Windows Chrome';
    }
    if (mode === 'winIE11') {
      return 'Windows IE11';
    }
    if (mode === 'macos') {
      return 'macOS';
    }
    return '默认';
  }

  private webUaLabel(): string {
    return this.uaModeLabel(this.webUserAgent);
  }

  private effectiveUaLabelFor(host: string): string {
    let mode: string = this.webUserAgent;
    const ov: SiteOverride = this.siteOverrideOf(host);
    if (ov.ua !== 'inherit') {
      mode = ov.ua;
    }
    if (this.effectiveDesktopFor(host) && mode === 'default') {
      mode = 'winChrome';
    }
    return this.uaModeLabel(mode);
  }

  private uaModeOfLabel(label: string): string {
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
    return 'default';
  }

  private chooseToolsUa(label: string): void {
    const mode: string = this.uaModeOfLabel(label);
    this.webUserAgent = mode;
    if (this.page === 'web') {
      const host: string = this.siteHost();
      if (host.length > 0 && this.siteOverrideOf(host).ua !== 'inherit') {
        this.siteOverrides = applySiteOverrideValue(this.siteOverrides, host, 'ua', 'inherit');
      }
    }
    this.persistState();
    this.applyAllWebPreferences();
    if (this.page === 'web') {
      this.refreshActive();
    }
    const shown: string = this.page === 'web' ? this.effectiveUaLabelFor(this.siteHost()) : this.webUaLabel();
    promptAction.showToast({ message: '浏览器标识已切换为：' + shown });
  }

  private openWebOption(kind: string): void {
    this.webOptionKind = kind;
  }

  private webOptionTitle(): string {
    if (this.webOptionKind === 'ua') {
      return '浏览器标识';
    }
    if (this.webOptionKind === 'images') {
      return '图片';
    }
    if (this.webOptionKind === 'js') {
      return 'JavaScript';
    }
    if (this.webOptionKind === 'cookies') {
      return 'Cookies';
    }
    if (this.webOptionKind === 'popups') {
      return '弹出式窗口';
    }
    if (this.webOptionKind === 'desktop') {
      return '电脑模式';
    }
    if (this.webOptionKind === 'back') {
      return '返回不重载';
    }
    if (this.webOptionKind === 'redirect') {
      return '拦截自动重定向';
    }
    return '网站设定';
  }

  private webOptionValues(): string[] {
    if (this.webOptionKind === 'ua') {
      return ['默认', '安卓手机', '安卓平板', 'iPhone', 'iPad', 'Windows Chrome', 'Windows IE11', 'macOS'];
    }
    if (this.webOptionKind === 'desktop' || this.webOptionKind === 'back' || this.webOptionKind === 'redirect') {
      return ['打开', '关闭'];
    }
    return ['允许', '禁止'];
  }

  private webOptionCurrent(): string {
    if (this.webOptionKind === 'ua') {
      return this.webUaLabel();
    }
    if (this.webOptionKind === 'images') {
      return this.imagesAllowed ? '允许' : '禁止';
    }
    if (this.webOptionKind === 'js') {
      return this.javaScriptEnabled ? '允许' : '禁止';
    }
    if (this.webOptionKind === 'cookies') {
      return this.cookiesEnabled ? '允许' : '禁止';
    }
    if (this.webOptionKind === 'popups') {
      return this.popupEnabled ? '允许' : '禁止';
    }
    if (this.webOptionKind === 'desktop') {
      return this.desktopMode ? '打开' : '关闭';
    }
    if (this.webOptionKind === 'back') {
      return this.backNoReload ? '打开' : '关闭';
    }
    if (this.webOptionKind === 'redirect') {
      return this.blockAutoRedirect ? '打开' : '关闭';
    }
    return '';
  }

  private chooseWebOption(label: string): void {
    const kind: string = this.webOptionKind;
    const yes: boolean = label === '允许' || label === '打开';
    if (kind === 'ua') {
      if (label === '安卓手机') {
        this.webUserAgent = 'android';
      } else if (label === '安卓平板') {
        this.webUserAgent = 'androidTablet';
      } else if (label === 'iPhone') {
        this.webUserAgent = 'iphone';
      } else if (label === 'iPad') {
        this.webUserAgent = 'ipad';
      } else if (label === 'Windows Chrome') {
        this.webUserAgent = 'winChrome';
      } else if (label === 'Windows IE11') {
        this.webUserAgent = 'winIE11';
      } else if (label === 'macOS') {
        this.webUserAgent = 'macos';
      } else {
        this.webUserAgent = 'default';
      }
    } else if (kind === 'images') {
      this.imagesAllowed = yes;
    } else if (kind === 'js') {
      this.javaScriptEnabled = yes;
    } else if (kind === 'cookies') {
      this.cookiesEnabled = yes;
    } else if (kind === 'popups') {
      this.popupEnabled = yes;
    } else if (kind === 'desktop') {
      if (this.desktopMode !== yes) {
        this.toggleDesktopMode();
      }
    } else if (kind === 'back') {
      this.backNoReload = yes;
    } else if (kind === 'redirect') {
      this.blockAutoRedirect = yes;
    }
    this.persistState();
    this.applyAllWebPreferences();
    if (kind !== 'desktop' && this.page === 'web') {
      this.refreshActive();
    }
    this.webOptionKind = '';
  }

  private zoomWebPage(zoomIn: boolean): void {
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined || this.page !== 'web') {
      promptAction.showToast({ message: '当前没有打开的网页' });
      return;
    }
    try {
      if (zoomIn) {
        c.zoomIn();
      } else {
        c.zoomOut();
      }
    } catch (e) {
      promptAction.showToast({ message: '当前网页不支持缩放' });
    }
  }

  private openFindBar(): void {
    if (this.page !== 'web') {
      promptAction.showToast({ message: '当前没有打开的网页' });
      return;
    }
    this.overlay = '';
    this.showFindBar = true;
    this.topCollapsed = false;
    this.dockCollapsed = false;
    this.clearHideTimer();
    this.focusFindInput();
  }

  private focusFindInput(): void {
    const delays: number[] = [100, 260, 500];
    for (let i = 0; i < delays.length; i++) {
      setTimeout(() => {
        if (!this.showFindBar || this.page !== 'web') {
          return;
        }
        try {
          focusControl.requestFocus('findBarInput');
        } catch (e) {
          this.logError('focusFindInput');
        }
      }, delays[i]);
    }
  }

  private clearFindMarks(): void {
    this.findStatus = '';
    this.findQuery = '';
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      return;
    }
    try {
      c.runJavaScript("(function(){var ms=document.querySelectorAll('mark[data-gb-find]');for(var i=0;i<ms.length;i++){var m=ms[i];var p=m.parentNode;if(p){p.replaceChild(document.createTextNode(m.textContent||''),m);p.normalize();}}window.__gbFindIdx=0;})();", () => {
      });
    } catch (e) {
      this.logError('clearFindMarks');
    }
  }

  private closeFindBar(): void {
    this.clearFindMarks();
    this.showFindBar = false;
  }

  private runFind(query: string): void {
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      return;
    }
    if (query.trim().length === 0) {
      this.clearFindMarksKeepQuery();
      return;
    }
    const qJson: string = JSON.stringify(query);
    const script: string = "(function(q){var old=document.querySelectorAll('mark[data-gb-find]');for(var i=0;i<old.length;i++){var m=old[i];var p=m.parentNode;if(p){p.replaceChild(document.createTextNode(m.textContent||''),m);p.normalize();}}window.__gbFindIdx=0;if(!q||!document.body){return '0';}var w=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT,{acceptNode:function(n){if(!n.nodeValue||n.nodeValue.length===0)return NodeFilter.FILTER_REJECT;var pn=n.parentNode;if(!pn||/^(SCRIPT|STYLE|NOSCRIPT|TEXTAREA|INPUT|SELECT|OPTION)$/.test(pn.nodeName))return NodeFilter.FILTER_REJECT;return NodeFilter.FILTER_ACCEPT;}},false);var nodes=[];while(w.nextNode()){nodes.push(w.currentNode);}var low=q.toLowerCase();var lq=low.length;var count=0;for(var k=0;k<nodes.length;k++){var node=nodes[k];var txt=node.nodeValue||'';var lower=txt.toLowerCase();var pos=0;var idx=lower.indexOf(low,pos);if(idx<0)continue;var frag=document.createDocumentFragment();while(idx>=0){if(idx>pos)frag.appendChild(document.createTextNode(txt.slice(pos,idx)));var mk=document.createElement('mark');mk.setAttribute('data-gb-find','1');mk.style.backgroundColor='#FFD54A';mk.style.color='#000';mk.style.borderRadius='2px';mk.textContent=txt.slice(idx,idx+lq);frag.appendChild(mk);count++;pos=idx+lq;idx=lower.indexOf(low,pos);}if(pos<txt.length)frag.appendChild(document.createTextNode(txt.slice(pos)));if(node.parentNode)node.parentNode.replaceChild(frag,node);}var marks=document.querySelectorAll('mark[data-gb-find]');if(marks.length>0){marks[0].style.backgroundColor='#FF8A00';marks[0].scrollIntoView({block:'center'});}return String(count);})(" + qJson + ");";
    try {
      c.runJavaScript(script, (err: BusinessError, result: string) => {
        if (err) {
          this.findStatus = '';
          return;
        }
        const n: number = parseInt(result, 10);
        if (isNaN(n) || n <= 0) {
          this.findStatus = '无结果';
        } else {
          this.findStatus = '1/' + n.toString();
        }
      });
    } catch (e) {
      this.logError('runFind');
    }
  }

  private clearFindMarksKeepQuery(): void {
    this.findStatus = '';
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      return;
    }
    try {
      c.runJavaScript("(function(){var ms=document.querySelectorAll('mark[data-gb-find]');for(var i=0;i<ms.length;i++){var m=ms[i];var p=m.parentNode;if(p){p.replaceChild(document.createTextNode(m.textContent||''),m);p.normalize();}}window.__gbFindIdx=0;})();", () => {
      });
    } catch (e) {
      this.logError('clearFindMarksKeepQuery');
    }
  }

  private stepFind(dir: number): void {
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined || this.findQuery.trim().length === 0) {
      return;
    }
    const script: string = "(function(d){var ms=document.querySelectorAll('mark[data-gb-find]');if(!ms.length)return '0/0';var cur=parseInt(window.__gbFindIdx||'0',10);if(isNaN(cur))cur=0;cur=(cur+d+ms.length)%ms.length;window.__gbFindIdx=cur;for(var i=0;i<ms.length;i++){ms[i].style.backgroundColor=(i===cur?'#FF8A00':'#FFD54A');}ms[cur].scrollIntoView({block:'center'});return String(cur+1)+'/'+String(ms.length);})(" + dir.toString() + ");";
    try {
      c.runJavaScript(script, (err: BusinessError, result: string) => {
        if (!err && result && result.length > 0) {
          this.findStatus = result === '0/0' ? '无结果' : result;
        }
      });
    } catch (e) {
      this.logError('stepFind');
    }
  }

  private downloadCardSummary(): string {
    let active: number = 0;
    for (let i = 0; i < this.downloads.length; i++) {
      if (this.downloads[i].status === 'downloading' || this.downloads[i].status === 'paused') {
        active = active + 1;
      }
    }
    if (active > 0) {
      return active.toString() + ' 个进行中';
    }
    if (this.downloads.length > 0) {
      return this.downloads.length.toString() + ' 个任务';
    }
    return '暂无下载';
  }

  private addressBarText(): string {
    if (this.page !== 'web') {
      return '搜索或输入网址';
    }
    if (this.addressBarDisplay === 'title') {
      const t: string = this.activeTabInfo().title.trim();
      if (t.length > 0 && t !== '开始页') {
        return t;
      }
      return hostOf(this.url);
    }
    if (this.addressBarDisplay === 'url') {
      return this.url.length > 0 ? this.url : hostOf(this.url);
    }
    return hostOf(this.url);
  }

  private addHistory(u: string, titleOverride: string = '', incognito: boolean = false): void {
    if (!this.saveHistory || incognito) {
      return;
    }
    const now: Date = new Date();
    const time: string = this.pad2(now.getHours()) + ':' + this.pad2(now.getMinutes());
    const title: string = titleOverride.length > 0 ? titleOverride : this.titleOfUrl(u);
    this.history = addHistoryItem(this.history, u, title, time);
  }

  private openUrl(u: string): void {
    if (u.length === 0) {
      this.bookmarkQuery = '';
      this.overlay = 'bookmarks';
      return;
    }
    const lower: string = u.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0) || hostOf(u).length === 0) {
      promptAction.showToast({ message: '请输入有效的 http/https 网址' });
      return;
    }
    this.resetExternalGuard();
    const t: TabInfo = this.activeTabInfo();
    if (this.maliciousBlockEnabled && this.maliciousAllowedUrl !== u) {
      const hit: MaliciousHit | null = this.maliciousHitFor(u);
      if (hit !== null) {
        this.maliciousWarningUrl = u;
        this.maliciousWarningHost = hit.host;
        this.maliciousWarningReason = hit.reason;
        this.maliciousWarningTabId = t.id;
        this.maliciousWarningVisible = true;
        this.recordMaliciousBlock(hit);
        this.addLog('已拦截可疑网址: ' + hit.host);
        return;
      }
    }
    const title: string = this.titleOfUrl(u);
    const updated: TabInfo = {
      id: t.id,
      title: title,
      url: u,
      glyph: title.substring(0, 1),
      color: t.color,
      incognito: t.incognito,
      lastVisited: Date.now()
    };
    this.tabInfos = this.tabInfos.map((x: TabInfo) => x.id === t.id ? updated : x);
    this.clearWebHost(t.id);
    this.activeIncognito = t.incognito;
    this.overlay = '';
    this.tabNavAllowRedirectUntil.set(t.id, Date.now() + 10000);
    const fromStart: boolean = this.page !== 'web';
    this.mountTab(t.id);
    this.trimMountedTabs();
    this.pageTranslated = false;
    this.addLog('打开网址: ' + (t.incognito ? '（无痕模式，已隐藏地址）' : u));
    this.addLog('页面状态: page=web, overlay=none');
    this.url = u;
    this.page = 'web';
    this.dockCollapsed = false;
    this.topCollapsed = false;
    this.lastScrollY = -1;
    this.tabError.delete(t.id);
    this.loadError = '';
    this.loadProgress = 5;
    this.pageLoading = true;
    this.tabProgress.set(t.id, 5);
    const openedId: number = t.id;
    // 等待页面状态与 Web 可见性刷新后再加载，避免第一次提交时 Web 尚未显示导致加载被吞
    setTimeout(() => {
      const cur: TabInfo = this.tabInfoById(openedId);
      if (cur.id === -1 || cur.url !== u || this.page !== 'web' || openedId !== this.activeTabId) {
        return;
      }
      const c: webview.WebviewController | undefined = this.controllers.get(openedId);
      if (c === undefined || !this.attachedTabs.has(openedId)) {
        this.addLog('等待 Web 初始化后加载: ' + u);
        return;
      }
      try {
        if (fromStart) {
          this.pendingClearHistory.add(openedId);
        }
        c.loadUrl(u);
        this.addLog('发起加载: ' + u);
      } catch (e) {
        this.tabError.set(openedId, '无法打开该网址');
        this.loadError = '无法打开该网址';
        this.pageLoading = false;
        this.addLog('加载调用失败: ' + u);
      }
    }, 80);
    this.addHistory(u, title, t.incognito);
    this.persistState();
  }

  private applyPageUrl(id: number, pageUrl: string): void {
    if (pageUrl.length === 0 || pageUrl === 'about:blank' || !this.hasTab(id)) {
      return;
    }
    const lower: string = pageUrl.toLowerCase();
    if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
      return;
    }
    const t: TabInfo = this.tabInfoById(id);
    if (t.url === pageUrl) {
      return;
    }
    const updated: TabInfo = {
      id: t.id,
      title: t.title,
      url: pageUrl,
      glyph: t.glyph,
      color: t.color,
      incognito: t.incognito,
      lastVisited: Date.now()
    };
    this.tabInfos = this.tabInfos.map((x: TabInfo) => x.id === id ? updated : x);
    if (id === this.activeTabId) {
      this.url = pageUrl;
    }
    this.setWebHost(id, hostOf(pageUrl));
    const histTitle: string = t.title.length > 0 && t.title !== '开始页' && t.title !== '无痕浏览' ?
      t.title : this.titleOfUrl(pageUrl);
    this.addHistory(pageUrl, histTitle, t.incognito);
    this.persistState();
  }

  private resetTabToStart(id: number): void {
    if (!this.hasTab(id)) {
      return;
    }
    const t: TabInfo = this.tabInfoById(id);
    const updated: TabInfo = {
      id: t.id,
      title: t.incognito ? '无痕浏览' : '开始页',
      url: '',
      glyph: t.incognito ? '◐' : '✦',
      color: t.color,
      incognito: t.incognito,
      lastVisited: Date.now()
    };
    this.tabInfos = this.tabInfos.map((x: TabInfo) => x.id === id ? updated : x);
    this.tabProgress.delete(id);
    this.tabError.delete(id);
    this.tabSnapshots.delete(id);
    this.tabSrc.set(id, 'about:blank');
    this.clearWebHost(id);
    this.pendingClearHistory.add(id);
    if (id === this.activeTabId) {
      this.loadProgress = 0;
      this.pageLoading = false;
      this.loadError = '';
      this.url = '';
      this.page = 'start';
      this.dockCollapsed = false;
      this.topCollapsed = false;
      this.lastScrollY = -1;
      this.startScrollY = 0;
    }
    this.persistState();
  }

  private addBookmark(): void {
    if (this.url.length === 0) {
      promptAction.showToast({ message: '当前没有可添加的网页' });
      return;
    }
    if (this.activeTabInfo().incognito) {
      promptAction.showToast({ message: '无痕模式下不保存书签' });
      return;
    }
    if (this.bookmarks.some((b: FavItem) => b.url === this.url)) {
      promptAction.showToast({ message: '已在书签中' });
      return;
    }
    const name: string = this.titleOfUrl(this.url);
    const item: FavItem = {
      name: name,
      url: this.url,
      glyph: name.substring(0, 1),
      color: AppColors.PALE_BLUE
    };
    this.bookmarks = [item].concat(this.bookmarks);
    this.addLog('添加书签: ' + name + ' · ' + this.logUrlFor(this.activeTabId, this.url));
    this.persistState();
    promptAction.showToast({ message: '已添加书签' });
  }

  private openNewBookmarkEditor(): void {
    this.editBmOldUrl = '';
    if (this.page === 'web' && this.url.length > 0 && !this.activeTabInfo().incognito) {
      this.editBmName = this.titleOfUrl(this.url);
      this.editBmUrl = this.url;
    } else {
      this.editBmName = '';
      this.editBmUrl = '';
    }
    this.overlayReturn = 'bookmarks';
    this.overlay = 'bookmarkEdit';
  }

  private openEditingBookmark(): void {
    let u: string = this.editBmUrl.trim();
    if (u.length === 0) {
      promptAction.showToast({ message: '网址不能为空' });
      return;
    }
    const lower: string = u.toLowerCase();
    if (lower.indexOf('http://') !== 0 && lower.indexOf('https://') !== 0) {
      u = 'https://' + u;
    }
    this.overlayReturn = '';
    this.overlay = '';
    this.openUrl(u);
  }

  private openBookmarkEditor(b: FavItem, fromStart: boolean = false): void {
    this.editBmOldUrl = b.url;
    this.editBmName = b.name;
    this.editBmUrl = b.url;
    this.captureCurrentScroll();
    this.overlayReturn = fromStart ? 'start' : 'bookmarks';
    this.overlay = 'bookmarkEdit';
  }

  private exitBookmarkEdit(): void {
    const to: string = this.overlayReturn === 'start' ? '' : 'bookmarks';
    this.overlayReturn = '';
    this.overlay = to;
  }

  private bookmarkIndexByUrl(u: string): number {
    return findBookmarkIndex(this.bookmarks, u);
  }

  private saveBookmarkEdit(): void {
    const idx: number = this.editBmOldUrl.length > 0 ? this.bookmarkIndexByUrl(this.editBmOldUrl) : -1;
    const isNew: boolean = this.editBmOldUrl.length === 0 && idx < 0;
    if (!isNew && idx < 0) {
      this.exitBookmarkEdit();
      return;
    }
    let url: string = this.editBmUrl.trim();
    if (url.length === 0) {
      promptAction.showToast({ message: '网址不能为空' });
      return;
    }
    const urlLower: string = url.toLowerCase();
    if (urlLower.indexOf('http://') !== 0 && urlLower.indexOf('https://') !== 0) {
      url = 'https://' + url;
    }
    if (hostOf(url).length === 0) {
      promptAction.showToast({ message: '请输入有效的网址' });
      return;
    }
    for (let i = 0; i < this.bookmarks.length; i++) {
      if (i !== idx && this.bookmarks[i].url === url) {
        promptAction.showToast({ message: '已存在相同书签' });
        return;
      }
    }
    let name: string = this.editBmName.trim();
    if (name.length === 0) {
      name = this.titleOfUrl(url);
    }
    if (isNew) {
      const item: FavItem = {
        name: name,
        url: url,
        glyph: name.substring(0, 1),
        color: HISTORY_COLORS[this.bookmarks.length % HISTORY_COLORS.length]
      };
      this.bookmarks = [item].concat(this.bookmarks);
      this.persistState();
      this.exitBookmarkEdit();
      promptAction.showToast({ message: '已添加书签' });
      return;
    }
    const old: FavItem = this.bookmarks[idx];
    const updated: FavItem = {
      name: name,
      url: url,
      glyph: name.substring(0, 1),
      color: old.color
    };
    this.bookmarks = this.bookmarks.map((b: FavItem, i: number) => i === idx ? updated : b);
    this.editBmOldUrl = url;
    this.persistState();
    this.exitBookmarkEdit();
    promptAction.showToast({ message: '已保存' });
  }

  private deleteEditingBookmark(): void {
    const idx: number = this.bookmarkIndexByUrl(this.editBmOldUrl);
    if (idx < 0) {
      this.exitBookmarkEdit();
      return;
    }
    this.bookmarks = this.bookmarks.filter((b: FavItem, i: number) => i !== idx);
    this.persistState();
    this.exitBookmarkEdit();
    promptAction.showToast({ message: '已删除书签' });
  }

  private moveEditingBookmark(delta: number): void {
    const idx: number = this.bookmarkIndexByUrl(this.editBmOldUrl);
    const to: number = idx + delta;
    if (idx < 0 || to < 0 || to >= this.bookmarks.length) {
      return;
    }
    this.bookmarks = moveBookmark(this.bookmarks, idx, to);
    this.persistState();
  }

  private setTabViewMode(mode: string): void {
    if (mode !== 'grid' && mode !== 'list') {
      return;
    }
    if (this.tabViewMode !== mode) {
      this.tabViewMode = mode;
      this.persistState();
    }
  }

  private tabDuplicateCount(): number {
    const seen: Set<string> = new Set<string>();
    let dup: number = 0;
    for (let i = 0; i < this.tabInfos.length; i++) {
      const raw: string = this.tabInfos[i].url.trim().toLowerCase();
      const u: string = raw.length > 0 ? raw : '__blank__';
      if (seen.has(u)) {
        dup++;
      } else {
        seen.add(u);
      }
    }
    return dup;
  }

  private confirmCloseDuplicateTabs(): void {
    const dup: number = this.tabDuplicateCount();
    if (dup <= 0) {
      promptAction.showToast({ message: '没有重复的标签页' });
      return;
    }
    promptAction.showDialog({
      title: '关闭重复标签页',
      message: '将关闭 ' + dup.toString() + ' 个重复或空白主页标签页，每个网址及主页只保留一个。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '关闭重复', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        this.closeDuplicateTabs();
      }
    }).catch((err: BusinessError) => {
    });
  }

  private closeDuplicateTabs(): void {
    const active: TabInfo = this.activeTabInfo();
    const activeRaw: string = active.url.trim().toLowerCase();
    const activeKey: string = activeRaw.length > 0 ? activeRaw : '__blank__';
    const keepByKey: Map<string, number> = new Map<string, number>();
    keepByKey.set(activeKey, active.id);
    const keepIds: Set<number> = new Set<number>();
    for (let i = 0; i < this.tabInfos.length; i++) {
      const t: TabInfo = this.tabInfos[i];
      const raw: string = t.url.trim().toLowerCase();
      const key: string = raw.length > 0 ? raw : '__blank__';
      const existing: number | undefined = keepByKey.get(key);
      if (existing === undefined) {
        keepByKey.set(key, t.id);
        keepIds.add(t.id);
      } else {
        keepIds.add(existing);
      }
    }
    const removed: TabInfo[] = [];
    const removedIndices: number[] = [];
    const removedScrolls: number[] = [];
    const rest: TabInfo[] = [];
    for (let i = 0; i < this.tabInfos.length; i++) {
      const t: TabInfo = this.tabInfos[i];
      if (keepIds.has(t.id)) {
        rest.push(t);
      } else {
        removed.push(t);
        removedIndices.push(i);
        const sy: number | undefined = this.tabScrollY.get(t.id);
        removedScrolls.push(sy === undefined ? 0 : sy);
      }
    }
    for (let i = 0; i < removed.length; i++) {
      const id: number = removed[i].id;
      this.controllers.delete(id);
    this.mountedTabs.delete(id);
      this.tabSrc.delete(id);
      this.attachedTabs.delete(id);
      this.tabProgress.delete(id);
      this.tabError.delete(id);
      this.historyByTab.delete(id);
      this.tabSnapshots.delete(id);
      this.tabScrollY.delete(id);
      this.tabPageBeginTs.delete(id);
      this.clearWebHost(id);
    }
    this.tabInfos = rest;
    this.tabMenuId = 0;
    this.persistState();
    this.showTabUndoBatch(removed, removedIndices, removedScrolls, '已关闭 ' + removed.length.toString() + ' 个重复标签页', 'duplicates', 0);
  }

  private confirmCloseAllTabs(): void {
    if (this.tabInfos.length <= 0) {
      return;
    }
    promptAction.showDialog({
      title: '关闭全部标签页',
      message: '将关闭全部 ' + this.tabInfos.length.toString() + ' 个标签页并回到开始页。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '全部关闭', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.showDialogSuccessResponse) => {
      if (res.index === 1) {
        this.closeAllTabs();
      }
    }).catch((err: BusinessError) => {
    });
  }

  private closeAllTabs(): void {
    const allInfos: TabInfo[] = this.tabInfos.slice();
    const allIndices: number[] = [];
    const allScrolls: number[] = [];
    for (let i = 0; i < allInfos.length; i++) {
      allIndices.push(i);
      const sy: number | undefined = this.tabScrollY.get(allInfos[i].id);
      allScrolls.push(sy === undefined ? 0 : sy);
    }
    const prevActiveId: number = this.activeTabId;
    for (let i = 0; i < this.tabInfos.length; i++) {
      const id: number = this.tabInfos[i].id;
      this.controllers.delete(id);
    this.mountedTabs.delete(id);
      this.tabSrc.delete(id);
      this.attachedTabs.delete(id);
      this.tabProgress.delete(id);
      this.tabError.delete(id);
      this.historyByTab.delete(id);
      this.tabSnapshots.delete(id);
      this.tabScrollY.delete(id);
      this.tabPageBeginTs.delete(id);
      this.clearWebHost(id);
    }
    const fresh: TabInfo = this.createTabInfo('', '开始页', false);
    this.tabInfos = [fresh];
    this.tabQuery = '';
    this.tabMenuId = 0;
    this.syncActiveTab();
    this.overlay = '';
    this.persistState();
    this.showTabUndoBatch(allInfos, allIndices, allScrolls, '已关闭全部 ' + allInfos.length.toString() + ' 个标签页', 'all', prevActiveId);
  }

  private moveTab(id: number, delta: number): void {
    let idx: number = -1;
    for (let i = 0; i < this.tabInfos.length; i++) {
      if (this.tabInfos[i].id === id) {
        idx = i;
      }
    }
    const to: number = idx + delta;
    if (idx < 0 || to < 0 || to >= this.tabInfos.length) {
      this.tabMenuId = 0;
      return;
    }
    const arr: TabInfo[] = this.tabInfos.slice();
    const tmp: TabInfo = arr[idx];
    arr[idx] = arr[to];
    arr[to] = tmp;
    this.tabInfos = arr;
    this.tabMenuId = 0;
    this.persistState();
  }

  private copyLink(): boolean {
    if (this.url.length === 0) {
      promptAction.showToast({ message: '当前没有可复制的链接' });
      return false;
    }
    try {
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.url);
      pasteboard.getSystemPasteboard().setDataSync(data);
      promptAction.showToast({ message: '已复制链接' });
      return true;
    } catch (e) {
      promptAction.showToast({ message: '复制失败' });
      return false;
    }
  }

  private sortBookmarksByName(): void {
    if (this.bookmarks.length <= 1) {
      promptAction.showToast({ message: '书签数量不足，无需排序' });
      return;
    }
    this.bookmarks = sortBookmarkList(this.bookmarks);
    this.persistState();
    promptAction.showToast({ message: '书签已按名称排序' });
  }

  private removeHistoryAt(idx: number): void {
    if (idx < 0 || idx >= this.history.length) {
      return;
    }
    this.vibrateTap(30);
    this.history = removeHistoryItem(this.history, idx);
    this.persistState();
    promptAction.showToast({ message: '已删除该条历史记录' });
  }

  private confirmClearHistorySite(h: HistoryItem): void {
    const host: string = hostOf(h.url);
    if (host.length === 0) {
      return;
    }
    promptAction.showDialog({
      title: '清理此站点记录',
      message: '将删除所有来自 ' + host + ' 的浏览记录。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '清理', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.showDialogSuccessResponse) => {
      if (res.index === 1) {
        this.history = removeHistoryByHost(this.history, host);
        this.persistState();
        promptAction.showToast({ message: '已清理 ' + host + ' 的记录' });
      }
    }).catch((err: BusinessError) => {
    });
  }

  private filteredBookmarks(): FavItem[] {
    return filterBookmarks(this.bookmarks, this.bookmarkQuery);
  }

  private searchEngineName(): string {
    if (this.searchEngine === 'baidu') {
      return '百度';
    }
    if (this.searchEngine === 'google') {
      return 'Google';
    }
    if (this.searchEngine === 'sogou') {
      return '搜狗';
    }
    if (this.searchEngine === 'quark') {
      return '夸克';
    }
    return '必应';
  }

  private searchUrl(q: string): string {
    const encoded: string = encodeURIComponent(q);
    if (this.searchEngine === 'baidu') {
      return 'https://www.baidu.com/s?wd=' + encoded;
    }
    if (this.searchEngine === 'google') {
      return 'https://www.google.com/search?q=' + encoded;
    }
    if (this.searchEngine === 'sogou') {
      return 'https://www.sogou.com/web?query=' + encoded;
    }
    if (this.searchEngine === 'quark') {
      return 'https://quark.sm.cn/s?q=' + encoded;
    }
    return 'https://www.bing.com/search?q=' + encoded;
  }

  private updateStatusBarHeight(win: window.Window): void {
    try {
      const area: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      const h: number = px2vp(area.topRect.height);
      if (h > 0) {
        this.statusBarHeight = h;
      }
      let bottomH: number = px2vp(area.bottomRect.height);
      try {
        const nav: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
        bottomH = Math.max(bottomH, px2vp(nav.bottomRect.height));
      } catch (e) {
        this.logError('updateStatusBarHeight');
      }
      if (bottomH > 0) {
        this.bottomInset = bottomH;
      }
    } catch (e) {
      this.logError('updateStatusBarHeight');
    }
  }

  private webHeaderDark(): boolean {
    return this.page === 'web' && this.isHostDark(hostOf(this.url));
  }

  private onThemePropChange(propName: string): void {
    this.syncSystemBarTheme();
    this.syncKeyboardAvoidMode();
    this.scheduleAutoHide();
  }

  private dismissKeyboard(): void {
    try {
      this.getUIContext().getFocusController().clearFocus();
    } catch (e) {
      this.logError('dismissKeyboard');
    }
  }

  private syncKeyboardAvoidMode(): void {
    try {
      const useResize: boolean = this.overlay === 'adblock' || this.overlay === 'fontSize';
      this.getUIContext().setKeyboardAvoidMode(useResize ? KeyboardAvoidMode.RESIZE : KeyboardAvoidMode.NONE);
    } catch (e) {
      this.logError('syncKeyboardAvoidMode');
    }
  }

  private syncSystemBarTheme(): void {
    if (this.mainWindow === null) {
      return;
    }
    const headerVisible: boolean = this.page === 'web' && !this.isFullOverlay();
    const darkHeader: boolean = headerVisible && this.webHeaderDark();
    const lightBottom: boolean = headerVisible && !darkHeader;
    const lightChrome: boolean = !headerVisible && this.wallpaperMode === 'gray';
    const sig: string = (darkHeader ? 'd' : 'l') + (lightBottom ? 'l' : 'd') + (lightChrome ? 'c' : 'x');
    if (sig === this.lastBarSignature) {
      return;
    }
    this.lastBarSignature = sig;
    try {
      this.mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        statusBarContentColor: darkHeader ? AppColors.WHITE : AppColors.INK,
        navigationBarColor: '#00000000',
        navigationBarContentColor: (lightBottom || lightChrome) ? AppColors.INK : AppColors.WHITE
      }).catch((e: BusinessError) => {
      });
    } catch (e) {
      this.logError('syncSystemBarTheme');
    }
  }

  private isHostDark(h: string): boolean {
    if (this.darkWeb) {
      return true;
    }
    return h.length > 0 && this.darkOverrides.indexOf(h) >= 0;
  }

  private addLog(msg: string): void {
    this.logs = appendLogLine(this.logs, msg);
  }

  private logError(scope: string): void {
    this.addLog('操作异常[' + scope + ']已记录');
  }

  private saveCurrentPageHtml(): void {
    if (this.page !== 'web' || this.url.length === 0) {
      promptAction.showToast({ message: '当前没有可保存的网页' });
      return;
    }
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      promptAction.showToast({ message: '网页尚未就绪' });
      return;
    }
    c.runJavaScript('document.documentElement.outerHTML', (err: BusinessError, result: string) => {
      if (err || !result || result.length === 0) {
        promptAction.showToast({ message: '读取网页内容失败' });
        return;
      }
      try {
        const html: string = '<!DOCTYPE html>\n<!-- Saved from ' + this.url + ' -->\n' + result;
        const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
        options.newFileNames = ['LiuliBrowser-page-' + Date.now().toString() + '.html'];
        const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
        documentPicker.save(options).then((paths: Array<string>) => {
          if (paths.length === 0) {
            return;
          }
          try {
            const path: string = new fileUri.FileUri(paths[0]).path;
            const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
            fileIo.writeSync(file.fd, html);
            fileIo.closeSync(file);
            promptAction.showToast({ message: '网页已保存为 HTML' });
          } catch (e) {
            promptAction.showToast({ message: '保存失败，请重试' });
          }
        }).catch((saveErr: BusinessError) => {
        });
      } catch (e) {
        promptAction.showToast({ message: '保存失败，请重试' });
      }
    });
  }

  private saveCurrentPageScreenshot(): void {
    if (this.page !== 'web' || this.url.length === 0) {
      promptAction.showToast({ message: '当前没有可截图的网页' });
      return;
    }
    try {
      const snapshot = this.getUIContext().getComponentSnapshot();
      snapshot.get('webpage_' + this.activeTabId.toString(), (err: BusinessError, pixelMap: image.PixelMap) => {
        if (err || !pixelMap) {
          promptAction.showToast({ message: '截取网页画面失败' });
          return;
        }
        try {
          const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
          options.newFileNames = ['LiuliBrowser-shot-' + Date.now().toString() + '.png'];
          const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
          documentPicker.save(options).then((paths: Array<string>) => {
            if (paths.length === 0) {
              return;
            }
            try {
              const path: string = new fileUri.FileUri(paths[0]).path;
              const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
              const packer: image.ImagePacker = image.createImagePacker();
              packer.packToFile(pixelMap, file.fd, { format: 'image/png', quality: 100 }).then(() => {
                try {
                  fileIo.closeSync(file);
                  packer.release();
                } catch (e) {
                  this.logError('saveCurrentPageScreenshot');
                }
                promptAction.showToast({ message: '网页截图已保存' });
              }).catch((packErr: BusinessError) => {
                try {
                  fileIo.closeSync(file);
                  packer.release();
                } catch (e) {
                  this.logError('saveCurrentPageScreenshot');
                }
                promptAction.showToast({ message: '保存截图失败' });
              });
            } catch (e) {
              promptAction.showToast({ message: '保存截图失败' });
            }
          }).catch((saveErr: BusinessError) => {
          });
        } catch (e) {
          promptAction.showToast({ message: '保存截图失败' });
        }
      });
    } catch (e) {
      promptAction.showToast({ message: '截取网页画面失败' });
    }
  }

  private exportLogs(): void {
    try {
      const text: string = buildLogsExportText(this.logs, new Date().toISOString(),
        deviceInfo.productModel + ' / ' + deviceInfo.osFullName);
      const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
      options.newFileNames = ['LiuliBrowser-logs-' + Date.now().toString() + '.txt'];
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.save(options).then((result: Array<string>) => {
        if (result.length === 0) {
          return;
        }
        try {
          const path: string = new fileUri.FileUri(result[0]).path;
          const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
          fileIo.writeSync(file.fd, text);
          fileIo.closeSync(file);
          promptAction.showToast({ message: '运行日志已导出' });
        } catch (e) {
          promptAction.showToast({ message: '导出失败，请重试' });
        }
      }).catch((err: BusinessError) => {
      });
    } catch (e) {
      promptAction.showToast({ message: '导出失败，请重试' });
    }
  }

  private copyLogs(): void {
    const text: string = this.logs.length > 0 ? this.logs.join('\n') : '暂无日志';
    try {
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      const board: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
      try {
        board.setDataSync(data);
        promptAction.showToast({ message: '日志已复制' });
        return;
      } catch (syncErr) {
        this.logError('copyLogs');
      }
      board.setData(data).then(() => {
        promptAction.showToast({ message: '日志已复制' });
      }).catch((err: BusinessError) => {
        promptAction.showToast({ message: '复制失败，可长按日志文本手动选择复制' });
      });
    } catch (e) {
      promptAction.showToast({ message: '复制失败，可长按日志文本手动选择复制' });
    }
  }

  private bindDownloadDelegate(c: webview.WebviewController): void {
    try {
      c.setDownloadDelegate(this.downloadDelegate);
    } catch (e) {
      this.logError('bindDownloadDelegate');
    }
  }

  private notifyDownloadFinished(name: string, sizeInfo: string): void {
    try {
      const req: notificationManager.NotificationRequest = {
        id: Math.floor(Date.now() % 1000000),
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: '下载完成',
            text: name + (sizeInfo.length > 0 ? sizeInfo : ''),
            additionalText: '流璃浏览器'
          }
        }
      };
      notificationManager.isNotificationEnabled().then((enabled: boolean) => {
        if (!enabled && !this.notificationAsked) {
          this.notificationAsked = true;
          try {
            const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
            notificationManager.requestEnableNotification(ctx).catch((err: BusinessError) => {
              this.logError('requestEnableNotification');
            });
          } catch (e) {
            this.logError('requestEnableNotification');
          }
        }
        notificationManager.publish(req).catch((err: BusinessError) => {
          this.logError('notifyDownloadFinished');
        });
      }).catch((err: BusinessError) => {
        notificationManager.publish(req).catch((pubErr: BusinessError) => {
          this.logError('notifyDownloadFinished');
        });
      });
    } catch (e) {
      this.logError('notifyDownloadFinished');
    }
  }

  private askDownloadConfirm(guid: string, name: string, dlUrl: string, item: webview.WebDownloadItem): void {
    let sourceHost: string = hostOf(dlUrl);
    if (sourceHost.length === 0) {
      sourceHost = hostOf(this.url);
    }
    const fromText: string = sourceHost.length > 0 ? sourceHost : '当前网页';
    const saveText: string = this.downloadSaveSummary();
    promptAction.showDialog({
      title: '确认下载',
      message: '文件名：' + name + '\n来源：' + fromText + '\n保存位置：' + saveText,
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '下载', color: AppColors.ACCENT }
      ]
    }).then((res: promptAction.showDialogSuccessResponse) => {
      if (res.index === 1) {
        this.startConfirmedDownload(guid, name, dlUrl, item);
      } else {
        this.cancelUnconfirmedDownload(guid, name, item);
      }
    }).catch((err: BusinessError) => {
      // 弹窗异常时默认取消，避免未经确认直接下载
      this.cancelUnconfirmedDownload(guid, name, item);
    });
  }

  private startConfirmedDownload(guid: string, name: string, dlUrl: string, item: webview.WebDownloadItem): void {
    const rec: DownloadItem = createDownloadRecord(guid, name, dlUrl);
    this.downloads = [rec].concat(this.downloads);
    this.addLog('开始下载: ' + name);
    this.downloadHandles.set(guid, item);
    this.chooseDownloadPath(guid, name, item);
  }

  private cancelUnconfirmedDownload(guid: string, name: string, item: webview.WebDownloadItem): void {
    try {
      item.cancel();
    } catch (e) {
      this.logError('cancelUnconfirmedDownload');
    }
    this.downloadHandles.delete(guid);
    this.addLog('已取消下载: ' + name);
    promptAction.showToast({ message: '已取消下载' });
  }

  private initDownloadDelegate(): void {
    this.downloadDelegate.onBeforeDownload((item: webview.WebDownloadItem) => {
      const guid: string = item.getGuid();
      const rawName: string = item.getSuggestedFileName();
      const name: string = sanitizeFileName(rawName);
      let dlUrl: string = '';
      try {
        dlUrl = item.getUrl();
      } catch (e) {
        this.logError('initDownloadDelegate');
      }
      this.addLog('等待确认下载: ' + name);
      this.askDownloadConfirm(guid, name, dlUrl, item);
    });
    this.downloadDelegate.onDownloadUpdated((item: webview.WebDownloadItem) => {
      const guid: string = item.getGuid();
      const pct: number = Math.min(100, Math.max(0, Math.round(item.getPercentComplete())));
      this.updateDownloadProgress(guid, pct, this.formatSpeed(item.getCurrentSpeed()));
    });
    this.downloadDelegate.onDownloadFinish((item: webview.WebDownloadItem) => {
      const guid: string = item.getGuid();
      let savedPath: string = '';
      for (let i = 0; i < this.downloads.length; i++) {
        if (this.downloads[i].id === guid) {
          savedPath = this.downloads[i].path;
          break;
        }
      }
      let sizeInfo: string = '';
      if (savedPath.length > 0) {
        try {
          sizeInfo = ' · ' + fileIo.statSync(savedPath).size.toString() + ' B';
          this.addLog('文件已写入: ' + savedPath + sizeInfo);
        } catch (e) {
          this.logError('onDownloadFinish');
        }
      }
      this.addLog('下载完成: ' + item.getSuggestedFileName() + sizeInfo);
      promptAction.showToast({ message: '下载完成：' + item.getSuggestedFileName() });
      this.notifyDownloadFinished(item.getSuggestedFileName(), sizeInfo);
      this.downloadHandles.delete(guid);
      this.setDownloadStatus(guid, 'done', '');
    });
    this.downloadDelegate.onDownloadFailed((item: webview.WebDownloadItem) => {
      const guid: string = item.getGuid();
      this.addLog('下载失败: ' + item.getSuggestedFileName() + ' · 错误码 ' + item.getLastErrorCode().toString());
      this.downloadHandles.delete(guid);
      this.setDownloadStatus(guid, 'failed', '错误码 ' + item.getLastErrorCode().toString());
    });
  }

  private downloadDirPath(): string {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      return ctx.filesDir + '/Downloads';
    } catch (e) {
      return '';
    }
  }

  private downloadStamp(): string {
    const d: Date = new Date();
    return d.getFullYear().toString() + this.pad2(d.getMonth() + 1) + this.pad2(d.getDate()) + '_' +
      this.pad2(d.getHours()) + this.pad2(d.getMinutes()) + this.pad2(d.getSeconds());
  }

  // 下载列表里已完成的路径也要防重：公共目录路径在部分设备上 accessSync 可能查不到
  private downloadUsedPaths(): Set<string> {
    const used: Set<string> = new Set<string>();
    for (let i = 0; i < this.downloads.length; i++) {
      if (this.downloads[i].path.length > 0) {
        used.add(this.downloads[i].path);
      }
    }
    this.assignedDownloadPaths.forEach((p: string) => {
      used.add(p);
    });
    return used;
  }

  private downloadModeText(): string {
    return downloadModeLabel(this.downloadSaveMode);
  }

  private downloadSaveSummary(): string {
    return downloadSaveSummaryText(this.downloadSaveMode, this.downloadFolderLabel, this.downloadDirPath());
  }

  private async activateDownloadFolder(): Promise<void> {
    if (this.downloadFolderUri.length === 0) {
      return;
    }
    if (!canIUse('SystemCapability.FileManagement.AppFileService.FolderAuthorization')) {
      this.addLog('当前设备不支持持久化文件夹授权');
      return;
    }
    try {
      const policy: fileShare.PolicyInfo = {
        uri: this.downloadFolderUri,
        operationMode: fileShare.OperationMode.READ_MODE | fileShare.OperationMode.WRITE_MODE
      };
      const policies: Array<fileShare.PolicyInfo> = [policy];
      await fileShare.activatePermission(policies);
      this.addLog('已恢复下载文件夹授权: ' + this.downloadFolderUri);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      this.addLog('恢复下载文件夹授权失败: ' + err.code.toString() + ' ' + err.message);
    }
  }

  private async chooseDownloadFolder(): Promise<void> {
    if (!canIUse('SystemCapability.FileManagement.UserFileService.FolderSelection')) {
      promptAction.showToast({ message: '当前设备不支持选择文件夹' });
      return;
    }
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
      options.selectMode = picker.DocumentSelectMode.FOLDER;
      options.maxSelectNumber = 1;
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker(ctx);
      const result: Array<string> = await documentPicker.select(options);
      if (result.length === 0) {
        return;
      }
      const uri: string = result[0];
      let label: string = '已选文件夹';
      try {
        const name: string = new fileUri.FileUri(uri).name;
        if (name.length > 0) {
          label = name;
        }
      } catch (e) {
        this.logError('chooseDownloadFolder');
      }
      if (!canIUse('SystemCapability.FileManagement.AppFileService.FolderAuthorization')) {
        promptAction.showToast({ message: '当前设备无法长期访问该文件夹' });
        return;
      }
      const policy: fileShare.PolicyInfo = {
        uri: uri,
        operationMode: fileShare.OperationMode.READ_MODE | fileShare.OperationMode.WRITE_MODE
      };
      const policies: Array<fileShare.PolicyInfo> = [policy];
      await fileShare.persistPermission(policies);
      this.downloadFolderUri = uri;
      this.downloadFolderLabel = label;
      this.downloadSaveMode = 'folder';
      this.downloadAskPath = false;
      this.persistState();
      this.addLog('已设置下载文件夹: ' + uri);
      promptAction.showToast({ message: '已选择「' + label + '」，后续下载都会保存到这里' });
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      this.addLog('选择下载文件夹失败: ' + err.code.toString() + ' ' + err.message);
      promptAction.showToast({ message: '文件夹授权失败，请重试' });
    }
  }

  private startDownloadInChosenFolder(guid: string, name: string, item: webview.WebDownloadItem): void {
    let folderPath: string = '';
    let fullPath: string = '';
    try {
      folderPath = new fileUri.FileUri(this.downloadFolderUri).path;
      if (folderPath.length === 0 || !fileIo.accessSync(folderPath)) {
        throw new Error('folder unavailable');
      }
      fullPath = uniqueDownloadPath(folderPath, name, this.downloadStamp(), this.downloadUsedPaths());
    } catch (e) {
      // 文件夹被删除或授权失效时，退回系统保存弹窗，避免下载直接失败
      this.addLog('自选下载文件夹不可用，改为询问保存位置');
      this.downloadSaveMode = 'ask';
      this.downloadAskPath = true;
      this.downloadFolderUri = '';
      this.downloadFolderLabel = '';
      this.persistState();
      promptAction.showToast({ message: '原文件夹不可用，请重新选择保存位置' });
      this.chooseDownloadPath(guid, name, item);
      return;
    }
    try {
      this.assignedDownloadPaths.add(fullPath);
      this.setDownloadPath(guid, fullPath);
      item.start(fullPath);
    } catch (e) {
      this.downloadHandles.delete(guid);
      this.assignedDownloadPaths.delete(fullPath);
      this.setDownloadPath(guid, '');
      this.setDownloadStatus(guid, 'failed', '无法开始下载');
    }
  }

  private startDownloadInAppDir(guid: string, name: string, item: webview.WebDownloadItem): void {
    try {
      const dir: string = this.downloadDirPath();
      if (dir.length === 0) {
        this.downloadHandles.delete(guid);
        this.setDownloadStatus(guid, 'failed', '无法获取下载目录');
        return;
      }
      try {
        if (!fileIo.accessSync(dir)) {
          fileIo.mkdirSync(dir);
        }
      } catch (e) {
        this.logError('startDownloadInAppDir');
      }
      let fullPath: string = joinPath(dir, name);
      try {
        fullPath = uniqueDownloadPath(dir, name, this.downloadStamp(), this.downloadUsedPaths());
      } catch (e) {
        this.logError('startDownloadInAppDir');
      }
      this.assignedDownloadPaths.add(fullPath);
      this.setDownloadPath(guid, fullPath);
      item.start(fullPath);
    } catch (e) {
      this.downloadHandles.delete(guid);
      this.setDownloadPath(guid, '');
      this.setDownloadStatus(guid, 'failed', '无法开始下载');
    }
  }

  private chooseDownloadPath(guid: string, name: string, item: webview.WebDownloadItem): void {
    if (shouldUseChosenFolder(this.downloadSaveMode, this.downloadFolderUri)) {
      this.startDownloadInChosenFolder(guid, name, item);
      return;
    }
    if (this.downloadSaveMode !== 'ask') {
      this.startDownloadInAppDir(guid, name, item);
      return;
    }
    try {
      const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
      options.pickerMode = picker.DocumentPickerMode.DOWNLOAD;
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.save(options).then((result: Array<string>) => {
        if (result.length === 0) {
          try {
            item.cancel();
          } catch (e) {
            this.logError('chooseDownloadPath');
          }
          this.downloadHandles.delete(guid);
          this.setDownloadStatus(guid, 'canceled', '');
          return;
        }
        try {
          const uri: fileUri.FileUri = new fileUri.FileUri(result[0]);
          const fullPath: string = uniqueDownloadPath(uri.path, name, this.downloadStamp(), this.downloadUsedPaths());
          this.assignedDownloadPaths.add(fullPath);
          this.setDownloadPath(guid, fullPath);
          item.start(fullPath);
        } catch (e) {
          this.downloadHandles.delete(guid);
          this.setDownloadPath(guid, '');
          this.setDownloadStatus(guid, 'failed', '无法开始下载');
        }
      }).catch((err: BusinessError) => {
        try {
          item.cancel();
        } catch (e) {
          this.logError('chooseDownloadPath');
        }
        this.downloadHandles.delete(guid);
        this.setDownloadStatus(guid, 'failed', '保存位置选择失败');
      });
    } catch (e) {
      this.downloadHandles.delete(guid);
      this.setDownloadStatus(guid, 'failed', '保存位置选择失败');
    }
  }

  private formatSpeed(bps: number): string {
    if (bps <= 0) {
      return '';
    }
    if (bps >= 1048576) {
      return (bps / 1048576).toFixed(1) + ' MB/s';
    }
    return Math.max(1, Math.round(bps / 1024)).toString() + ' KB/s';
  }

  private reconcileDownloads(): void {
    if (this.downloads.length === 0) {
      return;
    }
    let changed: boolean = false;
    const next: DownloadItem[] = this.downloads.map((d: DownloadItem) => {
      if ((d.status === 'downloading' || d.status === 'paused') && !this.downloadHandles.has(d.id)) {
        changed = true;
        return {
          id: d.id, name: d.name, percent: d.percent, speed: '', status: 'failed',
          path: d.path, error: '下载已中断，请点击重试', url: d.url
        };
      }
      return d;
    });
    if (changed) {
      this.downloads = next;
      this.persistState();
      this.addLog('检测到下载任务已中断，已保留记录并支持重试');
    }
  }

  private updateDownloadProgress(guid: string, pct: number, speed: string): void {
    this.downloads = updateDownloadProgress(this.downloads, guid, pct, speed);
  }

  private setDownloadPath(guid: string, path: string): void {
    this.downloads = setDownloadPathInList(this.downloads, guid, path);
  }

  private setDownloadStatus(guid: string, status: string, error: string): void {
    const next: DownloadItem[] = setDownloadStatusInList(this.downloads, guid, status, error);
    if (next !== this.downloads) {
      this.downloads = next;
      this.persistState();
    }
  }

  private pauseDownload(id: string): void {
    const item: webview.WebDownloadItem | undefined = this.downloadHandles.get(id);
    if (item === undefined) {
      return;
    }
    try {
      item.pause();
      this.setDownloadStatus(id, 'paused', '');
    } catch (e) {
      promptAction.showToast({ message: '暂停失败' });
    }
  }

  private resumeDownload(id: string): void {
    const item: webview.WebDownloadItem | undefined = this.downloadHandles.get(id);
    if (item === undefined) {
      return;
    }
    try {
      item.resume();
      this.setDownloadStatus(id, 'downloading', '');
    } catch (e) {
      promptAction.showToast({ message: '继续下载失败' });
    }
  }

  private cancelDownload(id: string): void {
    const item: webview.WebDownloadItem | undefined = this.downloadHandles.get(id);
    if (item !== undefined) {
      try {
        item.cancel();
      } catch (e) {
        this.logError('cancelDownload');
      }
      this.downloadHandles.delete(id);
    }
    this.setDownloadStatus(id, 'canceled', '');
  }

  private openDownloadLocation(d: DownloadItem): void {
    if (d.path.length === 0) {
      promptAction.showToast({ message: '文件未保存，无法打开位置' });
      return;
    }
    const slash: number = d.path.lastIndexOf('/');
    const dir: string = slash > 0 ? d.path.substring(0, slash) : d.path;
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      // “浏览器目录”位于应用沙盒内，系统文件管理无法显示该目录，只能复制路径
      if (d.path.indexOf(ctx.filesDir + '/') === 0) {
        this.addLog('沙盒文件不在文件管理中展示: ' + d.path);
        this.copyDownloadLocation(d.path);
        promptAction.showToast({ message: '文件在应用沙盒内，已复制完整路径；选择“自选文件夹”可保存到文件管理可见位置' });
        return;
      }
      let uri: string = '';
      if (this.downloadFolderUri.length > 0) {
        try {
          const folderPath: string = new fileUri.FileUri(this.downloadFolderUri).path;
          if (d.path.indexOf(folderPath + '/') === 0) {
            uri = this.downloadFolderUri;
          }
        } catch (e) {
          this.logError('openDownloadLocation');
        }
      }
      if (uri.length === 0) {
        uri = fileUri.getUriFromPath(d.path);
      }
      const options: OpenLinkOptions = {
        parameters: {
          'fileUri': uri
        }
      };
      this.addLog('打开文件管理位置: ' + d.path);
      ctx.openLink('filemanager://openDirectory', options).then(() => {
        this.addLog('已打开文件管理');
      }).catch((err: BusinessError) => {
        this.addLog('打开文件管理失败: ' + err.code.toString() + ' ' + err.message);
        this.copyDownloadLocation(d.path);
      });
    } catch (e) {
      this.addLog('打开文件管理异常');
      this.copyDownloadLocation(d.path);
    }
  }

  private copyDownloadLocation(dir: string): void {
    try {
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, dir);
      const board: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
      try {
        board.setDataSync(data);
      } catch (syncErr) {
        board.setData(data).catch((err: BusinessError) => {
        });
      }
      promptAction.showToast({ message: '已复制文件位置：' + dir });
    } catch (e) {
      promptAction.showToast({ message: '文件位置：' + dir });
    }
  }

  private clearWebCacheAndCookies(): void {
    try {
      this.controllers.forEach((c: webview.WebviewController) => {
        try {
          c.clearCache(true);
        } catch (e) {
          this.logError('clearWebCacheAndCookies');
        }
      });
    } catch (e) {
      this.logError('clearWebCacheAndCookies');
    }
    try {
      webview.WebCookieManager.clearAllCookies();
    } catch (e) {
      this.logError('clearWebCacheAndCookies');
    }
    const active: webview.WebviewController | undefined = this.activeController();
    if (active !== undefined && this.page === 'web') {
      this.refreshActive();
    }
    this.addLog('已清理网页缓存与 Cookie');
    promptAction.showToast({ message: '已清理网页缓存与 Cookie' });
  }

  private clearCacheOnly(): void {
    try {
      this.controllers.forEach((c: webview.WebviewController) => {
        try {
          c.clearCache(true);
        } catch (e) {
          this.logError('clearCacheOnly');
        }
      });
    } catch (e) {
      this.logError('clearCacheOnly');
    }
    const active: webview.WebviewController | undefined = this.activeController();
    if (active !== undefined && this.page === 'web') {
      this.refreshActive();
    }
    this.addLog('已清理网页缓存');
  }

  private clearCookiesOnly(): void {
    try {
      webview.WebCookieManager.clearAllCookies();
    } catch (e) {
      this.logError('clearCookiesOnly');
    }
    this.addLog('已清理 Cookies');
  }

  private clearHistoryOnly(): void {
    this.history = [];
    this.addLog('已清理浏览历史');
  }

  private clearedDownloadCount(): number {
    let n: number = 0;
    for (let i = 0; i < this.downloads.length; i++) {
      if (this.downloads[i].status !== 'downloading') {
        n = n + 1;
      }
    }
    return n;
  }

  private clearDownloadsOnly(): void {
    const next: DownloadItem[] = [];
    for (let i = 0; i < this.downloads.length; i++) {
      if (this.downloads[i].status === 'downloading') {
        next.push(this.downloads[i]);
      }
    }
    this.downloads = next;
    this.addLog('已清理下载记录');
  }

  private runExitCleanup(): void {
    if (!this.exitClearEnabled) {
      return;
    }
    if (this.exitClearCache) {
      this.clearCacheOnly();
    }
    if (this.exitClearCookies) {
      this.clearCookiesOnly();
    }
    if (this.exitClearHistory) {
      this.clearHistoryOnly();
    }
    if (this.exitClearDownloads) {
      this.clearDownloadsOnly();
    }
    this.persistStateNow();
  }

  private resetExternalGuard(): void {
    this.externalGuardTabId = -1;
    this.externalGuardUrl = '';
  }

  private rebuildAdblockDomainSet(): void {
    const set: Set<string> = new Set<string>();
    for (let i = 0; i < this.adblockDomains.length; i++) {
      set.add(this.adblockDomains[i].toLowerCase());
    }
    this.adblockDomainSet = set;
  }

  private adblockHostBlocked(host: string): boolean {
    return adblockHostBlockedRule(host, this.adblockDomainSet);
  }

  private isAdLikePath(url: string): boolean {
    return isAdLikePathRule(url);
  }

  private adblockUrlBlocked(url: string): boolean {
    return adblockUrlBlockedRule(url, this.adblockDomainSet, this.adblockPathRules);
  }

  private isImageLikeUrl(url: string): boolean {
    let u: string = url.toLowerCase();
    const q: number = u.indexOf('?');
    if (q >= 0) {
      u = u.substring(0, q);
    }
    const h: number = u.indexOf('#');
    if (h >= 0) {
      u = u.substring(0, h);
    }
    return u.endsWith('.jpg') || u.endsWith('.jpeg') || u.endsWith('.png') || u.endsWith('.gif')
      || u.endsWith('.webp') || u.endsWith('.bmp') || u.endsWith('.ico');
  }

  private createBlockedResponse(): webview.WebResourceResponse {
    const resp: webview.WebResourceResponse = new webview.WebResourceResponse();
    try {
      resp.setResponseData('');
      resp.setResponseEncoding('utf-8');
      resp.setResponseMimeType('text/plain');
      resp.setResponseCode(403);
      resp.setReasonMessage('Blocked by LiuliBrowser');
      resp.setResponseIsReady(true);
    } catch (e) {
      this.logError('createBlockedResponse');
    }
    return resp;
  }

  private parseAdblockText(text: string, domains: string[], selectors: string[], paths: string[]): void {
    parseAdblockTextRules(text, domains, selectors, paths);
  }

  private applyNativeAdsBlock(): void {
    for (let i = 0; i < this.tabInfos.length; i++) {
      const id: number = this.tabInfos[i].id;
      const c: webview.WebviewController | undefined = this.controllers.get(id);
      if (c !== undefined && this.attachedTabs.has(id)) {
        try {
          c.enableAdsBlock(this.adblockEnabled);
        } catch (e) {
          this.logError('applyNativeAdsBlock');
        }
      }
    }
  }

  private applyAdblockRuleFile(rawText: string): void {
    if (rawText.length === 0) {
      return;
    }
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const path: string = ctx.filesDir + '/glassbrowser_adblock_rules.txt';
      const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, rawText);
      fileIo.closeSync(file);
      // 交给 ArkWeb 官方广告过滤引擎：网络层拦截 + 元素隐藏，false 表示与内置规则共同生效
      webview.AdsBlockManager.setAdsBlockRules(path, false);
      this.addLog('已应用 ArkWeb 官方广告过滤规则文件');
    } catch (e) {
      this.addLog('应用官方广告过滤规则失败');
    }
  }

  private adblockAutoLabel(): string {
    return adblockAutoLabelText(this.adblockAutoUpdate);
  }

  private adblockAutoKey(label: string): string {
    return adblockAutoKeyText(label);
  }

  private adblockAutoIntervalMs(): number {
    return adblockAutoIntervalMsValue(this.adblockAutoUpdate);
  }

  private setAdblockAutoUpdate(label: string): void {
    const key: string = this.adblockAutoKey(label);
    this.adblockAutoUpdate = key;
    if (key !== 'off' && this.adblockLastUpdateTs <= 0) {
      this.adblockLastUpdateTs = Date.now();
    }
    this.persistState();
    promptAction.showToast({ message: key === 'off' ? '已关闭自动更新' : ('自动更新：' + label) });
  }

  private checkAdblockAutoUpdate(): void {
    const interval: number = this.adblockAutoIntervalMs();
    if (!this.adblockEnabled || interval <= 0 || this.adblockUpdating) {
      return;
    }
    const now: number = Date.now();
    if (this.adblockLastUpdateTs <= 0 || now - this.adblockLastUpdateTs >= interval) {
      this.addLog('自动更新广告规则已触发');
      this.refreshAdblockRules();
    }
  }

  private addAdblockSub(): void {
    const title: string = this.adblockSubTitleInput.trim();
    let url: string = this.adblockSubUrlInput.trim();
    if (title.length === 0 || url.length === 0) {
      promptAction.showToast({ message: '请填写订阅标题和地址' });
      return;
    }
    if (url.indexOf('http://') !== 0 && url.indexOf('https://') !== 0) {
      url = 'https://' + url;
    }
    for (let i = 0; i < this.adblockSubs.length; i++) {
      if (this.adblockSubs[i].url === url) {
        promptAction.showToast({ message: '该订阅已存在' });
        return;
      }
    }
    const item: AdblockSub = { name: title, url: url };
    const next: AdblockSub[] = [item];
    for (let i = 0; i < this.adblockSubs.length; i++) {
      next.push(this.adblockSubs[i]);
    }
    this.adblockSubs = next;
    this.adblockSubTitleInput = '';
    this.adblockSubUrlInput = '';
    this.adblockShowSubForm = false;
    this.persistState();
    promptAction.showToast({ message: '已添加订阅，点击更新规则生效' });
  }

  private removeAdblockSub(url: string): void {
    const next: AdblockSub[] = [];
    for (let i = 0; i < this.adblockSubs.length; i++) {
      if (this.adblockSubs[i].url !== url) {
        next.push(this.adblockSubs[i]);
      }
    }
    this.adblockSubs = next;
    this.persistState();
    promptAction.showToast({ message: '已删除订阅' });
  }

  private formatCustomRule(raw: string): string {
    return formatCustomRuleText(raw);
  }

  private stopAdPickPolling(): void {
    if (this.adPickTimer >= 0) {
      clearInterval(this.adPickTimer);
      this.adPickTimer = -1;
    }
    this.adPickActive = false;
  }

  private cancelAdPick(): void {
    this.stopAdPickPolling();
    const c: webview.WebviewController | undefined = this.activeController();
    if (c !== undefined) {
      try {
        c.runJavaScript('(function(){try{if(window.__liuliAdPickCleanup){window.__liuliAdPickCleanup();}}catch(e){}})();');
      } catch (e) {
        this.logError('cancelAdPick');
      }
    }
    this.addLog('已取消广告标记');
    promptAction.showToast({ message: '已取消广告标记' });
  }

  private startAdPick(): void {
    if (this.page !== 'web') {
      promptAction.showToast({ message: '打开网页后才能标记广告' });
      return;
    }
    const tabId: number = this.activeTabId;
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined || !this.attachedTabs.has(tabId)) {
      promptAction.showToast({ message: '网页尚未准备好，请稍后重试' });
      return;
    }
    this.stopAdPickPolling();
    this.adPickActive = true;
    try {
      c.runJavaScript(buildAdPickerScriptText());
    } catch (e) {
      this.stopAdPickPolling();
      promptAction.showToast({ message: '标记模式启动失败' });
      return;
    }
    this.addLog('进入广告标记模式');
    promptAction.showToast({ message: '点选要隐藏的广告元素，再点“隐藏”' });
    this.adPickTimer = setInterval(() => {
      if (!this.adPickActive || this.activeTabId !== tabId) {
        this.stopAdPickPolling();
        return;
      }
      const ctrl: webview.WebviewController | undefined = this.controllers.get(tabId);
      if (ctrl === undefined || !this.attachedTabs.has(tabId)) {
        this.stopAdPickPolling();
        return;
      }
      try {
        ctrl.runJavaScript('window.__liuliAdPick||""', (err: BusinessError, result: string) => {
          if (err) {
            return;
          }
          if (!result) {
            return;
          }
          let picked: string = result.trim();
          if (picked.length === 0) {
            return;
          }
          if (picked === 'CANCEL') {
            this.stopAdPickPolling();
            this.addLog('已取消广告标记');
            promptAction.showToast({ message: '已取消广告标记' });
            return;
          }
          if (picked.length >= 2 && picked.charAt(0) === '"' && picked.charAt(picked.length - 1) === '"') {
            try {
              picked = JSON.parse(picked) as string;
            } catch (e) {
              // 保留原始结果
            }
          }
          if (picked === 'CANCEL') {
            this.stopAdPickPolling();
            this.addLog('已取消广告标记');
            promptAction.showToast({ message: '已取消广告标记' });
            return;
          }
          this.stopAdPickPolling();
          this.applyPickedAdSelector(picked);
        });
      } catch (e) {
        this.stopAdPickPolling();
      }
    }, 350);
  }

  private applyPickedAdSelector(selector: string): void {
    const sel: string = selector.trim();
    if (sel.length === 0 || sel.length > 180) {
      promptAction.showToast({ message: '未能识别选中的元素，请重试' });
      return;
    }
    const rule: string = '##' + sel;
    if (!this.adblockEnabled) {
      this.adblockEnabled = true;
      this.applyNativeAdsBlock();
    }
    let existing: number = -1;
    for (let i = 0; i < this.adblockCustomRules.length; i++) {
      if (this.adblockCustomRules[i].rule === rule) {
        existing = i;
        break;
      }
    }
    if (existing >= 0) {
      if (!this.adblockCustomRules[existing].enabled) {
        const next: CustomAdRule[] = [];
        for (let i = 0; i < this.adblockCustomRules.length; i++) {
          const r: CustomAdRule = this.adblockCustomRules[i];
          const updatedRule: CustomAdRule = { rule: r.rule, enabled: i === existing ? true : r.enabled };
          next.push(updatedRule);
        }
        this.adblockCustomRules = next;
      }
    } else {
      const item: CustomAdRule = { rule: rule, enabled: true };
      const next: CustomAdRule[] = [item];
      for (let i = 0; i < this.adblockCustomRules.length; i++) {
        next.push(this.adblockCustomRules[i]);
      }
      this.adblockCustomRules = next;
    }
    this.persistState();
    this.rebuildEffectiveAdblock();
    this.addLog('已标记广告元素: ' + sel);
    promptAction.showToast({ message: '已隐藏该元素并保存为广告规则' });
  }

  private addCustomAdRule(): void {
    const raw: string = this.adblockRuleInput.trim();
    if (raw.length === 0) {
      promptAction.showToast({ message: '请输入规则' });
      return;
    }
    for (let i = 0; i < this.adblockCustomRules.length; i++) {
      if (this.adblockCustomRules[i].rule === raw) {
        promptAction.showToast({ message: '规则已存在' });
        return;
      }
    }
    const item: CustomAdRule = { rule: raw, enabled: true };
    const next: CustomAdRule[] = [item];
    for (let i = 0; i < this.adblockCustomRules.length; i++) {
      next.push(this.adblockCustomRules[i]);
    }
    this.adblockCustomRules = next;
    this.adblockRuleInput = '';
    this.persistState();
    this.rebuildEffectiveAdblock();
    if (this.page === 'web') {
      this.refreshActive();
    }
    promptAction.showToast({ message: '已添加自定义规则' });
  }

  private toggleCustomAdRule(idx: number): void {
    if (idx < 0 || idx >= this.adblockCustomRules.length) {
      return;
    }
    const next: CustomAdRule[] = [];
    for (let i = 0; i < this.adblockCustomRules.length; i++) {
      const r: CustomAdRule = this.adblockCustomRules[i];
      if (i === idx) {
        next.push({ rule: r.rule, enabled: !r.enabled });
      } else {
        next.push({ rule: r.rule, enabled: r.enabled });
      }
    }
    this.adblockCustomRules = next;
    this.persistState();
    this.rebuildEffectiveAdblock();
    if (this.page === 'web') {
      this.refreshActive();
    }
  }

  private removeCustomAdRule(idx: number): void {
    if (idx < 0 || idx >= this.adblockCustomRules.length) {
      return;
    }
    const next: CustomAdRule[] = [];
    for (let i = 0; i < this.adblockCustomRules.length; i++) {
      if (i !== idx) {
        next.push(this.adblockCustomRules[i]);
      }
    }
    this.adblockCustomRules = next;
    this.persistState();
    this.rebuildEffectiveAdblock();
    if (this.page === 'web') {
      this.refreshActive();
    }
  }

  private rebuildEffectiveAdblock(): void {
    const d: string[] = this.adblockBaseDomains.slice();
    const sels: string[] = this.adblockBaseSelectors.slice();
    const paths: string[] = this.adblockBasePaths.slice();
    const lines: string[] = [];
    for (let i = 0; i < this.adblockCustomRules.length; i++) {
      const cr: CustomAdRule = this.adblockCustomRules[i];
      if (cr.enabled) {
        const formatted: string = this.formatCustomRule(cr.rule);
        if (formatted.length > 0) {
          lines.push(formatted);
        }
      }
    }
    if (lines.length > 0) {
      this.parseAdblockText(lines.join('\n'), d, sels, paths);
    }
    this.adblockDomains = d;
    this.adblockSelectors = sels;
    this.adblockPathRules = paths;
    this.rebuildAdblockDomainSet();
    this.clearAdblockEffects();
    this.injectAdblockAll();
    this.applyNativeAdsBlock();
  }

  private async refreshAdblockRules(silent: boolean = false): Promise<void> {
    if (this.adblockUpdating) {
      return;
    }
    this.adblockUpdating = true;
    this.adblockSubStatus = '正在更新规则…';
    this.addLog('开始更新广告拦截规则');
    const allSubs: AdblockSub[] = [];
    for (let i = 0; i < ADBLOCK_SUBS.length; i++) {
      allSubs.push(ADBLOCK_SUBS[i]);
    }
    for (let i = 0; i < this.adblockSubs.length; i++) {
      allSubs.push(this.adblockSubs[i]);
    }
    const domains: string[] = [];
    const selectors: string[] = [];
    const paths: string[] = [];
    const rawParts: string[] = [];
    const client: http.HttpRequest = http.createHttp();
    let okCount: number = 0;
    for (let i = 0; i < allSubs.length; i++) {
      try {
        const resp: http.HttpResponse = await client.request(allSubs[i].url, {
          method: http.RequestMethod.GET,
          expectDataType: http.HttpDataType.STRING,
          connectTimeout: 15000,
          readTimeout: 25000
        });
        if (resp.responseCode >= 200 && resp.responseCode < 300) {
          const text: string = resp.result as string;
          if (text.length > 0) {
            this.parseAdblockText(text, domains, selectors, paths);
            rawParts.push(text);
            okCount = okCount + 1;
          }
        }
      } catch (e) {
        this.logError('refreshAdblockRules');
      }
    }
    try {
      client.destroy();
    } catch (e) {
      this.logError('refreshAdblockRules');
    }
    if (domains.length > 0 || selectors.length > 0) {
      this.adblockBaseDomains = domains;
      this.adblockBaseSelectors = selectors;
      this.adblockBasePaths = paths;
      this.adblockLastUpdateTs = Date.now();
      this.adblockRuleVersion = 2;
      this.adblockUpdatedAt = this.nowClock;
      this.applyAdblockRuleFile(rawParts.join('\n'));
      this.rebuildEffectiveAdblock();
      this.adblockSubStatus = '已更新 ' + okCount.toString() + '/' + allSubs.length.toString() + ' 个订阅 · 拦截域名 ' +
        this.adblockDomains.length.toString() + ' · 隐藏规则 ' + this.adblockSelectors.length.toString();
      this.persistState();
      this.addLog('广告规则更新完成: 域名 ' + this.adblockDomains.length.toString() + ' 条，样式 ' +
        this.adblockSelectors.length.toString() + ' 条');
      if (!silent) {
        promptAction.showToast({ message: '广告规则已更新' });
      }
    } else {
      this.adblockSubStatus = '更新失败，请检查网络后重试';
      this.addLog('广告规则更新失败');
      if (!silent) {
        promptAction.showToast({ message: '规则更新失败，请检查网络' });
      }
    }
    this.adblockUpdating = false;
  }

  private buildAdblockScript(): string {
    return buildAdblockScriptText(this.adblockDomains, this.adblockSelectors, this.adblockPathRules);
  }

  private injectImageRepair(tabId: number): void {
    const c: webview.WebviewController | undefined = this.controllers.get(tabId);
    if (c === undefined || !this.attachedTabs.has(tabId)) {
      return;
    }
    const js: string = '(function(){try{if(window.__gbImgRepairV4){return;}window.__gbImgRepairV4=true;var tm=null;function isImg(v){return /[.](jpe?g|png|gif|webp|bmp|ico)([?#]|$)/i.test(v)||v.indexOf("image")>=0;}function up(u){if(u.indexOf("http://")===0){return "https://"+u.substring(7);}if(u.indexOf("//")===0){return "https:"+u;}return u;}function bestSrc(img){var src=img.getAttribute("src")||"";if(src.indexOf("http")===0&&src!==location.href){return up(src);}var attrs=img.attributes;for(var i=0;i<attrs.length;i++){var a=attrs[i];if(a.name.indexOf("data-")===0&&a.value&&a.value.length>8){var v=String(a.value);if((v.indexOf("//")===0||v.indexOf("http")===0||v.indexOf("/")===0)&&isImg(v)){return up(v);}}}return "";}function fixBg(){try{var vh=window.innerHeight||800;var els=document.querySelectorAll("div,span,a");var n=Math.min(els.length,900);for(var i=0;i<n;i++){var el=els[i];if(el.getAttribute("data-gb-bg")==="1"){continue;}var r=el.getBoundingClientRect();if(r.top>vh+400||r.bottom<-400||r.width<20||r.height<20){continue;}var bg=getComputedStyle(el).backgroundImage;if(!bg||bg.indexOf("url(")!==0){continue;}if(bg.indexOf("http://")>=0){el.style.setProperty("background-image",bg.split("http://").join("https://"),"important");el.setAttribute("data-gb-bg","1");}}}catch(e){}}function fix(){try{fixBg();var vh=window.innerHeight||800;var imgs=document.querySelectorAll("img");for(var i=0;i<imgs.length;i++){var img=imgs[i];var r=img.getBoundingClientRect();var near=r.top<vh+500&&r.bottom>-500;if(!near){continue;}var raw=img.getAttribute("src")||"";var src=up(raw);var best=bestSrc(img);if(src.indexOf("http")===0&&src!==raw){img.src=src;continue;}if(best&&best!==raw){img.removeAttribute("loading");img.removeAttribute("data-gb-retry");img.removeAttribute("data-gb-err");img.src=best;continue;}if(img.getAttribute("loading")==="lazy"){img.setAttribute("loading","eager");}if((raw===""||raw.indexOf(location.href)===0||raw.indexOf("data:")===0||raw.indexOf("about:")===0)&&!best){var rc=parseInt(img.getAttribute("data-gb-empty")||"0",10);if(rc<2){img.setAttribute("data-gb-empty",String(rc+1));var all=img.attributes;for(var j=0;j<all.length;j++){var av=up(String(all[j].value||""));if(av.indexOf("http")===0||av.indexOf("//")===0){img.referrerPolicy="unsafe-url";img.src=av;break;}}continue;}}if(src.indexOf("http")===0&&img.complete===true&&img.naturalWidth===0){var rr=parseInt(img.getAttribute("data-gb-retry")||"0",10);if(rr===0){img.setAttribute("data-gb-retry","1");img.referrerPolicy="unsafe-url";img.src=src;}}}}catch(e){}}function schedule(){if(tm){return;}tm=setTimeout(function(){tm=null;fix();},200);}document.addEventListener("error",function(ev){try{var t=ev.target;if(t&&t.tagName==="IMG"&&t.getAttribute("data-gb-err")!=="1"){t.setAttribute("data-gb-err","1");t.referrerPolicy="unsafe-url";var s=up(t.getAttribute("src")||"");if(s.indexOf("http")===0){t.src=s;}}}catch(e){}},true);fix();setTimeout(fix,500);setTimeout(fix,1200);setTimeout(fix,2500);window.addEventListener("scroll",schedule,{passive:true});document.addEventListener("scroll",schedule,true);try{new MutationObserver(schedule).observe(document.documentElement,{childList:true,subtree:true,attributes:true,attributeFilter:["src","data-src","data-original","loading"]});}catch(e){}}catch(e){}})();';
    try {
      c.runJavaScript(js, (err: BusinessError) => {
        if (err) {
          this.logError('injectImageRepair');
        }
      });
    } catch (e) {
      this.logError('injectImageRepair');
    }
  }

  private logTiebaImageDiagnostic(tabId: number): void {
    const t: TabInfo = this.tabInfoById(tabId);
    if (hostOf(t.url).toLowerCase().indexOf('tieba.baidu.com') < 0) {
      return;
    }
    const c: webview.WebviewController | undefined = this.controllers.get(tabId);
    if (c === undefined || !this.attachedTabs.has(tabId)) {
      return;
    }
    const js: string = '(function(){try{var out={flag:!!window.__gbImgRepairV4,imgs:0,ok:0,bad:0,lazy:0,bgs:0,srcs:[],bg:[],html:""};var imgs=document.querySelectorAll("img");out.imgs=imgs.length;for(var i=0;i<imgs.length;i++){var im=imgs[i];var s=im.currentSrc||im.getAttribute("src")||"";if(im.getAttribute("loading")==="lazy"){out.lazy++;}if(s&&im.complete){if(im.naturalWidth>0){out.ok++;}else{out.bad++;if(out.srcs.length<3){out.srcs.push(s.slice(0,120));}}}}var all=document.querySelectorAll("div,span,a");for(var j=0;j<all.length&&j<900;j++){var bg=getComputedStyle(all[j]).backgroundImage;if(bg&&bg.indexOf("url(")===0){out.bgs++;if(out.bg.length<2){out.bg.push(bg.slice(0,120));}}}var first=document.querySelector("img");out.html=first?first.outerHTML.slice(0,180):"";return JSON.stringify(out);}catch(e){return "diag_err "+e;}})()';
    try {
      c.runJavaScript(js, (err: BusinessError, result: string) => {
        if (!err) {
          this.addLog('图片诊断: ' + (result || 'empty'));
        }
      });
    } catch (e) {
      this.logError('logTiebaImageDiagnostic');
    }
  }

  private injectTiebaBottomLift(tabId: number): void {
    const t: TabInfo = this.tabInfoById(tabId);
    if (hostOf(t.url).toLowerCase().indexOf('tieba.baidu.com') < 0) {
      return;
    }
    const c: webview.WebviewController | undefined = this.controllers.get(tabId);
    if (c === undefined || !this.attachedTabs.has(tabId)) {
      return;
    }
    const js: string = '(function(){try{if(window.__gbTiebaLift){return;}window.__gbTiebaLift=true;var tm=null;function lift(){try{var vw=window.innerWidth||360;var vh=window.innerHeight||800;var els=document.querySelectorAll("body *");var n=Math.min(els.length,1800);for(var i=0;i<n;i++){var el=els[i];if(el.getAttribute("data-gb-lift-done")==="1"){continue;}var cs=getComputedStyle(el);if(cs.position!=="fixed"){continue;}var r=el.getBoundingClientRect();if(r.width<vw*0.55||r.height<30||r.height>120){continue;}if(r.bottom<vh-8){continue;}if(el.querySelector("video,audio")){continue;}el.style.setProperty("bottom","16px","important");el.setAttribute("data-gb-lift-done","1");}}catch(e){}}function schedule(){if(tm){return;}tm=setTimeout(function(){tm=null;lift();},350);}lift();setTimeout(lift,800);setTimeout(lift,1800);try{new MutationObserver(schedule).observe(document.documentElement,{childList:true,subtree:true});}catch(e){}}catch(e){}})();';
    try {
      c.runJavaScript(js, (err: BusinessError) => {
        if (err) {
          this.logError('injectTiebaBottomLift');
        }
      });
    } catch (e) {
      this.logError('injectTiebaBottomLift');
    }
  }

  private injectAdblock(tabId: number): void {
    if (!this.adblockEnabled || (this.adblockDomains.length === 0 && this.adblockSelectors.length === 0)) {
      return;
    }
    const c: webview.WebviewController | undefined = this.controllers.get(tabId);
    if (c === undefined || !this.attachedTabs.has(tabId)) {
      return;
    }
    try {
      c.runJavaScript(this.buildAdblockScript());
    } catch (e) {
      this.logError('injectAdblock');
    }
  }

  private injectAdblockAll(): void {
    for (let i = 0; i < this.tabInfos.length; i++) {
      this.injectAdblock(this.tabInfos[i].id);
    }
  }

  private toggleAdblock(): void {
    this.adblockEnabled = !this.adblockEnabled;
    this.persistState();
    this.applyNativeAdsBlock();
    if (this.adblockEnabled) {
      if (this.adblockDomains.length === 0 && this.adblockSelectors.length === 0) {
        this.refreshAdblockRules();
      } else {
        this.injectAdblockAll();
      }
      promptAction.showToast({ message: '已开启广告拦截' });
    } else {
      promptAction.showToast({ message: '已关闭广告拦截' });
      this.clearAdblockEffects();
    }
  }

  private clearAdblockEffects(): void {
    for (let i = 0; i < this.tabInfos.length; i++) {
      const c: webview.WebviewController | undefined = this.controllers.get(this.tabInfos[i].id);
      if (c !== undefined && this.attachedTabs.has(this.tabInfos[i].id)) {
        try {
          c.runJavaScript('(function(){try{var e=document.getElementById("__gb_ad_style");if(e){e.remove();}}catch(x){}window.__gbAdblockReady=false;})();');
        } catch (e) {
          this.logError('clearAdblockEffects');
        }
      }
    }
  }

  private permissionLabel(resource: string): string {
    return permissionLabelText(resource);
  }

  private permissionNames(resources: string[]): string {
    return permissionNamesText(resources);
  }

  private findSitePermission(host: string, resource: string): SitePermissionRule | undefined {
    return findSitePermissionRule(this.sitePermissions, host, resource);
  }

  private sitePermissionHostCount(): number {
    return sitePermissionHostCountValue(this.sitePermissions);
  }

  private saveSitePermission(host: string, resource: string, decision: string): void {
    if (host.length === 0 || resource.length === 0) {
      return;
    }
    this.sitePermissions = saveSitePermissionRule(this.sitePermissions, host, resource, decision);
    this.persistState();
    this.addLog('网站权限: ' + host + ' · ' + this.permissionLabel(resource) + ' → ' +
      (decision === 'allow' ? '允许' : '拒绝'));
  }

  private removeSitePermission(host: string, resource: string): void {
    this.sitePermissions = removeSitePermissionRule(this.sitePermissions, host, resource);
    this.persistState();
  }

  private clearSitePermissions(): void {
    this.sitePermissions = [];
    this.permissionQuery = '';
    this.persistState();
    promptAction.showToast({ message: '已清除全部网站权限' });
  }

  private confirmClearSitePermissions(): void {
    if (this.sitePermissions.length === 0) {
      return;
    }
    promptAction.showDialog({
      title: '清空全部网站权限',
      message: '将清除已记住的 ' + this.sitePermissions.length.toString() + ' 条网站权限，下次访问时会重新询问。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '清空', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        this.clearSitePermissions();
      }
    }).catch((err: BusinessError) => {
    });
  }

  private allAuthGranted(results: Array<number>): boolean {
    if (results.length === 0) {
      return false;
    }
    for (let i = 0; i < results.length; i++) {
      if (results[i] !== 0) {
        return false;
      }
    }
    return true;
  }

  // 系统授权框被拒后不会再次弹出，此时改用系统权限设置半模态框让用户重新选择
  private requestSystemPermissionFlow(perms: Array<Permissions>, tag: string,
    callback: (granted: boolean) => void): void {
    if (perms.length === 0) {
      callback(true);
      return;
    }
    this.addLog(tag + '申请: ' + perms.join(','));
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
      atManager.requestPermissionsFromUser(ctx, perms).then((result: abilityAccessCtrl.PermissionRequestResult) => {
        const granted: boolean = this.allAuthGranted(result.authResults);
        const shown: Array<boolean> = result.dialogShownResults === undefined ? [] : result.dialogShownResults;
        let anyNotShown: boolean = shown.length === 0;
        let anyShown: boolean = false;
        for (let i = 0; i < shown.length; i++) {
          if (shown[i]) {
            anyShown = true;
          } else {
            anyNotShown = true;
          }
        }
        this.addLog(tag + '结果: ' + result.authResults.join(',') +
          (shown.length > 0 ? ' 弹窗:' + shown.join(',') : ''));
        if (granted) {
          callback(true);
          return;
        }
        if (!anyNotShown || anyShown) {
          callback(false);
          return;
        }
        // 二次授权只能传仍被拒绝的权限；已授权的权限混入会触发 12100012
        const deniedPerms: Array<Permissions> = [];
        let deniedCount: number = 0;
        for (let i = 0; i < perms.length; i++) {
          if (i >= result.authResults.length || result.authResults[i] !== 0) {
            deniedPerms.push(perms[i]);
            deniedCount++;
          }
        }
        if (deniedPerms.length === 0) {
          callback(false);
          return;
        }
        this.addLog(tag + '未显示系统授权框，打开系统权限设置: ' + deniedPerms.join(','));
        atManager.requestPermissionOnSetting(ctx, deniedPerms).then((status: Array<abilityAccessCtrl.GrantStatus>) => {
          let ok: boolean = status.length > 0;
          for (let i = 0; i < status.length; i++) {
            if (status[i] !== 0) {
              ok = false;
            }
          }
          this.addLog(tag + '设置结果: ' + status.join(',') + ' → ' + (ok ? '允许' : '拒绝') +
            (ok ? '' : '（拒绝数 ' + deniedCount.toString() + '）'));
          callback(ok);
        }).catch((err: BusinessError) => {
          this.addLog(tag + '设置失败: ' + err.code.toString() + ' ' + err.message);
          callback(false);
        });
      }).catch((err: BusinessError) => {
        this.addLog(tag + '申请失败: ' + err.code.toString() + ' ' + err.message);
        callback(false);
      });
    } catch (e) {
      this.addLog(tag + '申请异常: ' + JSON.stringify(e));
      callback(false);
    }
  }

  private requestSystemLocation(callback: (granted: boolean) => void): void {
    const perms: Array<Permissions> = [
      'ohos.permission.APPROXIMATELY_LOCATION',
      'ohos.permission.LOCATION'
    ];
    this.requestSystemPermissionFlow(perms, '位置权限', callback);
  }

  private systemPermissionsFor(resources: string[]): Array<Permissions> {
    const perms: Array<Permissions> = [];
    for (let i = 0; i < resources.length; i++) {
      const lower: string = resources[i].toLowerCase();
      if ((lower.indexOf('camera') >= 0 || lower.indexOf('video') >= 0) &&
        perms.indexOf('ohos.permission.CAMERA') < 0) {
        perms.push('ohos.permission.CAMERA');
      }
      if ((lower.indexOf('microphone') >= 0 || lower.indexOf('audio') >= 0) &&
        perms.indexOf('ohos.permission.MICROPHONE') < 0) {
        perms.push('ohos.permission.MICROPHONE');
      }
      if (lower.indexOf('location') >= 0) {
        if (perms.indexOf('ohos.permission.APPROXIMATELY_LOCATION') < 0) {
          perms.push('ohos.permission.APPROXIMATELY_LOCATION');
        }
        if (perms.indexOf('ohos.permission.LOCATION') < 0) {
          perms.push('ohos.permission.LOCATION');
        }
      }
    }
    return perms;
  }

  // 网页权限允许后，还必须向系统申请对应的麦克风/摄像头权限，ArkWeb 才能拿到实际采集能力
  private requestSystemPermissions(resources: string[], callback: (granted: boolean) => void): void {
    const perms: Array<Permissions> = this.systemPermissionsFor(resources);
    if (perms.length === 0) {
      this.addLog('系统权限: 资源无需系统授权 · ' + resources.join(','));
      callback(true);
      return;
    }
    this.requestSystemPermissionFlow(perms, '系统权限', callback);
  }

  private handleGeolocationRequest(origin: string, callback: (allow: boolean, retain: boolean) => void): void {
    const host: string = hostOf(origin);
    const resource: string = 'ohos.permission.LOCATION';
    const rule: SitePermissionRule | undefined = this.findSitePermission(host, resource);
    if (rule !== undefined && rule.decision !== 'allow') {
      callback(false, true);
      return;
    }
    // 不再弹浏览器自定义确认框，直接调用系统定位授权弹窗
    this.requestSystemLocation((granted: boolean) => {
      if (granted && rule === undefined) {
        this.saveSitePermission(host, resource, 'allow');
      }
      // retain 传 false：不把位置权限缓存在 ArkWeb，否则下次网页定位不会再触发 onGeolocationShow
      callback(granted, false);
    });
  }

  private originOf(u: string): string {
    const sep: number = u.indexOf('://');
    if (sep < 0) {
      return '';
    }
    const rest: string = u.substring(sep + 3);
    const slash: number = rest.indexOf('/');
    const hostPart: string = slash >= 0 ? rest.substring(0, slash) : rest;
    return u.substring(0, sep + 3) + hostPart;
  }

  private handlePermissionRequest(host: string, resources: string[], deny: () => void, grant: (res: string[]) => void): void {
    if (resources.length === 0) {
      deny();
      return;
    }
    this.addLog('网页权限请求: ' + host + ' · ' + resources.join(','));
    const requestable: string[] = [];
    const unknown: string[] = [];
    for (let i = 0; i < resources.length; i++) {
      const res: string = resources[i];
      const rule: SitePermissionRule | undefined = this.findSitePermission(host, res);
      if (rule !== undefined && rule.decision !== 'allow') {
        continue;
      }
      if (rule === undefined && unknown.indexOf(res) < 0) {
        unknown.push(res);
      }
      if (requestable.indexOf(res) < 0) {
        requestable.push(res);
      }
    }
    if (requestable.length === 0) {
      deny();
      return;
    }
    // 跳过浏览器自己的权限确认弹窗，直接向系统申请；系统同意后再授权给网页
    this.requestSystemPermissions(requestable, (ok: boolean) => {
      if (ok) {
        for (let i = 0; i < unknown.length; i++) {
          this.saveSitePermission(host, unknown[i], 'allow');
        }
        grant(requestable);
      } else {
        deny();
      }
    });
  }

  private askExternalScheme(url: string): void {
    let scheme: string = '外部应用';
    const sep: number = url.indexOf(':');
    if (sep > 0) {
      scheme = url.substring(0, sep);
    }
    promptAction.showDialog({
      title: '打开外部应用',
      message: '网页请求打开「' + scheme + '」链接，是否跳转到外部应用？',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '打开', color: AppColors.ACCENT }
      ]
    }).then((res: promptAction.showDialogSuccessResponse) => {
      if (res.index === 1) {
        this.launchExternalScheme(url);
      } else {
        promptAction.showToast({ message: '已取消跳转，本页不再询问；刷新网页或打开新网页后可重试' });
        this.addLog('用户取消外部协议跳转，本页后续不再询问');
      }
    }).catch((err: BusinessError) => {
    });
  }

  private launchExternalScheme(url: string): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      ctx.startAbility({
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: url
      }).then(() => {
        promptAction.showToast({ message: '正在打开外部应用' });
      }).catch((err: BusinessError) => {
        this.externalGuardTabId = -1;
        this.externalGuardUrl = '';
        const detail: string = err.message.length > 0 ? err.message : '未找到匹配应用';
        this.addLog('拉起外部应用失败: ' + detail);
        promptAction.showToast({ message: '未找到可打开该链接的应用' });
      });
    } catch (e) {
      this.externalGuardTabId = -1;
      this.externalGuardUrl = '';
      this.addLog('拉起外部应用失败');
      promptAction.showToast({ message: '未找到可打开该链接的应用' });
    }
  }

  private openDownloadFile(d: DownloadItem): void {
    if (d.path.length === 0) {
      promptAction.showToast({ message: '文件尚未保存，无法打开' });
      return;
    }
    try {
      const stat: fileIo.Stat = fileIo.statSync(d.path);
      if (stat.size <= 0) {
        this.addLog('打开文件失败：文件为空 ' + d.path);
        promptAction.showToast({ message: '文件内容为空，请重新下载' });
        return;
      }
    } catch (e) {
      this.addLog('打开文件失败：文件不存在 ' + d.path);
      promptAction.showToast({ message: '文件不存在，可能已被清理' });
      return;
    }
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const uri: string = fileUriForDownload(this.downloadFolderUri, d.path);
      // 沙箱文件需临时授权给目标应用，且不传 */*，让系统按后缀匹配打开方式
      const want: Want = {
        action: 'ohos.want.action.viewData',
        uri: uri,
        flags: wantConstant.Flags.FLAG_AUTH_READ_URI_PERMISSION
      };
      this.addLog('打开下载文件: ' + d.path);
      ctx.startAbility(want).catch((err: BusinessError) => {
        this.addLog('打开下载文件失败: ' + err.code.toString() + ' ' + err.message);
        this.openDownloadLocation(d);
      });
    } catch (e) {
      this.addLog('打开下载文件异常');
      this.openDownloadLocation(d);
    }
  }

  private removeDownload(id: string): void {
    this.downloads = removeDownloadRecord(this.downloads, id);
    this.persistState();
  }

  private confirmDeleteDownloadFile(d: DownloadItem): void {
    if (d.path.length === 0) {
      promptAction.showToast({ message: '文件尚未保存，无法删除' });
      return;
    }
    promptAction.showDialog({
      title: '删除文件',
      message: '将删除本地文件“' + d.name + '”及对应下载记录，删除后无法恢复。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '确认删除', color: AppColors.DANGER }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        this.deleteDownloadFile(d);
      }
    }).catch((err: BusinessError) => {
    });
  }

  private deleteDownloadFile(d: DownloadItem): void {
    let existed: boolean = false;
    try {
      existed = fileIo.accessSync(d.path);
      if (existed) {
        fileIo.unlinkSync(d.path);
      }
    } catch (e) {
      this.addLog('删除下载文件失败: ' + d.path);
      promptAction.showToast({ message: '删除文件失败，请检查文件是否被占用' });
      return;
    }
    this.downloads = removeDownloadRecord(this.downloads, d.id);
    this.persistState();
    this.addLog('删除下载文件: ' + d.path);
    promptAction.showToast({ message: existed ? '已删除文件和下载记录' : '文件已不存在，已删除下载记录' });
  }

  private clearFinishedDownloads(): void {
    const before: number = this.downloads.length;
    this.downloads = clearFinishedDownloadRecords(this.downloads);
    if (this.downloads.length < before) {
      this.persistState();
      promptAction.showToast({ message: '已清除已结束任务' });
    } else {
      promptAction.showToast({ message: '没有可清除的已结束任务' });
    }
  }

  private retryDownload(d: DownloadItem): void {
    const u: string = d.url !== undefined ? d.url : '';
    const lower: string = u.toLowerCase();
    if (u.length === 0 || !(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
      promptAction.showToast({ message: '缺少下载地址，无法重试' });
      return;
    }
    if (this.tabInfos.length >= MAX_TABS) {
      promptAction.showToast({ message: '标签页已达上限，请先关闭一些再重试' });
      return;
    }
    this.downloads = this.downloads.filter((x: DownloadItem) => x.id !== d.id);
    this.persistState();
    this.openLinkInNewTab(u, false);
    promptAction.showToast({ message: '已重新发起下载请求' });
  }

  private resetAddressSuggestions(): void {
    if (this.suggestTimer >= 0) {
      clearTimeout(this.suggestTimer);
      this.suggestTimer = -1;
    }
    this.suggestSeq = this.suggestSeq + 1;
    this.searchSuggestions = [];
    this.suggestLoading = false;
  }

  private scheduleSearchSuggestions(raw: string): void {
    if (this.suggestTimer >= 0) {
      clearTimeout(this.suggestTimer);
      this.suggestTimer = -1;
    }
    const q: string = raw.trim();
    if (q.length === 0 || looksLikeDirectUrl(q)) {
      this.suggestSeq = this.suggestSeq + 1;
      this.searchSuggestions = [];
      this.suggestLoading = false;
      return;
    }
    this.suggestLoading = true;
    const seq: number = this.suggestSeq + 1;
    this.suggestSeq = seq;
    this.suggestTimer = setTimeout(() => {
      this.suggestTimer = -1;
      this.fetchSearchSuggestions(q, seq);
    }, 260);
  }

  private parseBingSuggestions(text: string): string[] {
    const list: string[] = [];
    try {
      const arr: Object[] = JSON.parse(text) as Object[];
      if (arr.length >= 2 && Array.isArray(arr[1])) {
        const raw: string[] = arr[1] as string[];
        for (let i = 0; i < raw.length && list.length < 6; i++) {
          const item: string = raw[i];
          if (typeof item === 'string' && item.length > 0) {
            list.push(item);
          }
        }
      }
    } catch (e) {
      this.logError('parseBingSuggestions');
    }
    return list;
  }

  private parseBaiduSuggestions(text: string): string[] {
    const list: string[] = [];
    try {
      const obj: BaiduSugResp = JSON.parse(text) as BaiduSugResp;
      if (obj.g !== undefined && Array.isArray(obj.g)) {
        const items: BaiduSugItem[] = obj.g;
        for (let i = 0; i < items.length && list.length < 6; i++) {
          if (items[i].q !== undefined && items[i].q.length > 0) {
            list.push(items[i].q);
          }
        }
      }
    } catch (e) {
      this.logError('parseBaiduSuggestions');
    }
    return list;
  }

  private async requestSuggestUrl(client: http.HttpRequest, url: string, baidu: boolean): Promise<string[]> {
    try {
      const resp: http.HttpResponse = await client.request(url, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 3000,
        readTimeout: 3500
      });
      if (resp.responseCode >= 200 && resp.responseCode < 300) {
        const text: string = resp.result as string;
        const list: string[] = baidu ? this.parseBaiduSuggestions(text) : this.parseBingSuggestions(text);
        return list;
      }
    } catch (e) {
      this.logError('requestSuggestUrl');
    }
    return [];
  }

  private async fetchSearchSuggestions(q: string, seq: number): Promise<void> {
    const encoded: string = encodeURIComponent(q);
    const baiduUrl: string = 'https://www.baidu.com/sugrec?prod=pc&wd=' + encoded;
    const bingUrl: string = 'https://api.bing.com/osjson.aspx?query=' + encoded;
    const googleUrl: string = 'https://suggestqueries.google.com/complete/search?client=firefox&q=' + encoded;
    let list: string[] = [];
    const client: http.HttpRequest = http.createHttp();
    try {
      if (this.searchEngine === 'google') {
        list = await this.requestSuggestUrl(client, googleUrl, false);
        if (list.length === 0 && seq === this.suggestSeq) {
          list = await this.requestSuggestUrl(client, baiduUrl, true);
        }
      } else {
        // 国内网络优先百度联想词，失败再回退 Bing
        list = await this.requestSuggestUrl(client, baiduUrl, true);
        if (list.length === 0 && seq === this.suggestSeq) {
          list = await this.requestSuggestUrl(client, bingUrl, false);
        }
      }
      if (seq === this.suggestSeq) {
        this.searchSuggestions = list.slice(0, 4);
      }
    } catch (e) {
      if (seq === this.suggestSeq) {
        this.searchSuggestions = [];
      }
    } finally {
      if (seq === this.suggestSeq) {
        this.suggestLoading = false;
      }
      try {
        client.destroy();
      } catch (e) {
        this.logError('fetchSearchSuggestions');
      }
    }
  }

  private focusAddressInput(): void {
    const delays: number[] = [150, 320, 600];
    for (let i = 0; i < delays.length; i++) {
      setTimeout(() => {
        if (this.overlay !== 'address') {
          return;
        }
        try {
          focusControl.requestFocus('addressBarInput');
        } catch (e) {
          this.logError('focusAddressInput');
        }
      }, delays[i]);
    }
  }

  private addressSuggestions(): HistoryItem[] {
    const cap: number = this.searchSuggestions.length > 0 ? 2 : 3;
    const q: string = this.draftUrl.trim().toLowerCase();
    if (q.length === 0) {
      return this.history.slice(0, cap);
    }
    return this.history.filter((h: HistoryItem) =>
      h.title.toLowerCase().indexOf(q) >= 0 || h.url.toLowerCase().indexOf(q) >= 0
    ).slice(0, cap);
  }

  private addressDirectQuery(): string {
    const q: string = this.draftUrl.trim();
    if (q.length === 0 || looksLikeDirectUrl(q) || this.suggestLoading) {
      return '';
    }
    if (this.searchSuggestions.length > 0 || this.addressSuggestions().length > 0) {
      return '';
    }
    return q;
  }

  private removeAddressHistory(h: HistoryItem): void {
    let idx: number = -1;
    for (let i = 0; i < this.history.length; i++) {
      const x: HistoryItem = this.history[i];
      if (x.url === h.url && x.title === h.title && x.time === h.time) {
        idx = i;
        break;
      }
    }
    if (idx < 0) {
      return;
    }
    this.history = removeHistoryItem(this.history, idx);
    this.persistState();
  }

  private addressPanelHeight(): number {
    const n: number = this.addressSuggestions().length;
    const s: number = this.searchSuggestions.length;
    const histHead: number = n > 0 ? 30 : 0;
    const direct: number = this.addressDirectQuery().length > 0 ? 54 : 0;
    return 172 + direct + (n > 0 ? n * 48 + 8 + histHead : 0) + (s > 0 ? s * 40 + 26 : 0);
  }

  private pickAddressSuggestion(url: string): void {
    this.resetAddressSuggestions();
    this.draftUrl = url;
    this.draftUrlInput = url;
    this.submitAddress();
  }

  private pickSearchSuggestion(q: string): void {
    this.resetAddressSuggestions();
    this.draftUrl = q;
    this.draftUrlInput = q;
    this.submitAddress();
  }

  private isValidReadingStyle(key: string): boolean {
    return key === 'paper16' || key === 'paper18' || key === 'paper21' || key === 'white18'
      || key === 'white21' || key === 'night18' || key === 'night21';
  }

  private readingModeCss(): string {
    let bg: string = '#f7f4ec';
    let fg: string = '#222222';
    let size: number = 18;
    let line: number = 1.9;
    if (this.readingStyle === 'paper16') {
      size = 16;
      line = 1.75;
    } else if (this.readingStyle === 'paper21') {
      size = 21;
      line = 1.85;
    } else if (this.readingStyle === 'white18') {
      bg = '#ffffff';
      fg = '#1a1a1a';
    } else if (this.readingStyle === 'white21') {
      bg = '#ffffff';
      fg = '#1a1a1a';
      size = 21;
      line = 1.85;
    } else if (this.readingStyle === 'night18') {
      bg = '#151515';
      fg = '#d8d8d8';
    } else if (this.readingStyle === 'night21') {
      bg = '#151515';
      fg = '#d8d8d8';
      size = 21;
      line = 1.85;
    }
    const css: string = 'html{background:' + bg + '!important;}'
      + 'body{max-width:760px!important;margin:0 auto!important;padding:18px 16px 60px!important;background:' + bg
      + '!important;color:' + fg + '!important;font-size:' + size.toString() + 'px!important;line-height:'
      + line.toString() + '!important;box-shadow:none!important;}'
      + 'article,main{background:transparent!important;color:' + fg + '!important;}'
      + 'p,li{line-height:' + line.toString() + '!important;}'
      + 'header,nav,footer,aside,iframe,form,[class*=ad-],[id*=ad-],[class*=ads-],[id*=ads-],[class*=banner],[id*=banner],[class*=recommend],[id*=recommend]{display:none!important;}'
      + 'img,video{max-width:100%!important;height:auto!important;}'
      + 'a{color:' + (bg === '#151515' ? '#7fb3ff' : '#1a5fb4') + '!important;}'
      + 'pre,code{white-space:pre-wrap!important;word-break:break-word!important;}';
    return css;
  }

  private readingStyleLabelOf(key: string): string {
    if (key === 'paper16') {
      return '米色 小字';
    }
    if (key === 'paper18') {
      return '米色 标准';
    }
    if (key === 'paper21') {
      return '米色 大字';
    }
    if (key === 'white18') {
      return '纯白 标准';
    }
    if (key === 'white21') {
      return '纯白 大字';
    }
    if (key === 'night18') {
      return '夜间 标准';
    }
    if (key === 'night21') {
      return '夜间 大字';
    }
    return '米色 标准';
  }

  private translateTargetLabelOf(key: string): string {
    if (key === 'zh') {
      return '简体中文';
    }
    if (key === 'en') {
      return 'English';
    }
    if (key === 'ja') {
      return '日本語';
    }
    if (key === 'ko') {
      return '한국어';
    }
    if (key === 'fr') {
      return 'Français';
    }
    if (key === 'de') {
      return 'Deutsch';
    }
    return '';
  }

  private applyReadingMode(on: boolean, notify: boolean): void {
    if (this.page !== 'web') {
      if (notify) {
        promptAction.showToast({ message: '打开网页后可使用阅读模式' });
      }
      return;
    }
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      if (notify) {
        promptAction.showToast({ message: '网页尚未就绪' });
      }
      return;
    }
    const css: string = this.readingModeCss();
    const onJs: string = '(function(){var id="__gb_reader_style";var st=document.getElementById(id);if(!st){st=document.createElement("style");st.id=id;(document.head||document.documentElement).appendChild(st);}st.textContent=' + JSON.stringify(css) + ';})();';
    const js: string = on ? onJs
      : '(function(){var st=document.getElementById("__gb_reader_style");if(st){st.remove();}var a=document.querySelectorAll("article,main");for(var i=0;i<a.length;i++){a[i].style.maxWidth="";a[i].style.margin="";a[i].style.padding="";}document.documentElement.style.background="";document.body.style.background="";})();';
    c.runJavaScript(js, (err: BusinessError, result: string) => {
      if (err) {
        if (notify) {
          promptAction.showToast({ message: on ? '开启阅读模式失败' : '退出阅读模式失败' });
        }
        return;
      }
      this.readingMode = on;
      if (notify) {
        promptAction.showToast({ message: on ? '已开启阅读模式' : '已退出阅读模式' });
      }
    });
  }

  private setReadingMode(on: boolean): void {
    this.applyReadingMode(on, true);
  }

  private setReadingStyle(key: string): void {
    if (!this.isValidReadingStyle(key)) {
      return;
    }
    this.readingStyle = key;
    this.persistState();
    if (this.readingMode) {
      this.applyReadingMode(true, false);
    }
    promptAction.showToast({ message: '阅读样式：' + this.readingStyleLabelOf(key) });
  }

  private setTranslateTarget(key: string): void {
    if (this.translateTargetLabelOf(key).length === 0) {
      return;
    }
    this.translateTarget = key;
    this.persistState();
    promptAction.showToast({ message: '翻译语言：' + this.translateTargetLabelOf(key) });
  }

  private runJsOnController(c: webview.WebviewController, js: string): Promise<string> {
    return new Promise<string>((resolve, reject) => {
      try {
        c.runJavaScript(js, (err: BusinessError, result: string) => {
          if (err) {
            reject(new Error('runJavaScript failed'));
            return;
          }
          resolve(result === undefined || result === null ? '' : result);
        });
      } catch (e) {
        reject(new Error('runJavaScript exception'));
      }
    });
  }

  private edgeLangCode(key: string): string {
    if (key === 'zh') {
      return 'zh-Hans';
    }
    return key;
  }

  private async requestEdgeTranslate(texts: string[], targetLang: string): Promise<string[]> {
    const client: http.HttpRequest = http.createHttp();
    try {
      const ua: string = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
      const headers: EdgeTranslateHeader = {
        'Content-Type': 'application/json',
        'User-Agent': ua,
        Referer: '',
        userAgent: ua,
        referer: ''
      };
      const url: string = 'https://edge.microsoft.com/translate/translatetext?to=' + this.edgeLangCode(targetLang) +
        '&isEnterpriseClient=false';
      let resp: http.HttpResponse | null = null;
      try {
        resp = await client.request(url, {
          method: http.RequestMethod.POST,
          header: headers,
          extraData: JSON.stringify(texts),
          expectDataType: http.HttpDataType.STRING,
          connectTimeout: 8000,
          readTimeout: 15000
        });
      } catch (reqErr) {
        let errText: string = '';
        try {
          const be: BusinessError = reqErr as BusinessError;
          errText = (be.code !== undefined ? be.code.toString() : '') + ' ' + (be.message || '');
        } catch (parseErr) {
          errText = String(reqErr);
        }
        this.addLog('微软翻译请求异常: ' + errText.substring(0, 120));
        throw new Error('edge request failed');
      }
      if (resp === null) {
        throw new Error('edge request failed');
      }
      if (resp.responseCode !== 200) {
        const bodyStr: string = typeof resp.result === 'string' ? resp.result as string : String(resp.result);
        this.addLog('微软翻译 HTTP ' + resp.responseCode.toString() + ': ' + bodyStr.substring(0, 120));
        throw new Error('HTTP ' + resp.responseCode.toString());
      }
      const raw: string = typeof resp.result === 'string' ? resp.result as string : String(resp.result);
      const parsed: EdgeTranslateItem[] = JSON.parse(raw) as EdgeTranslateItem[];
      if (!Array.isArray(parsed) || parsed.length !== texts.length) {
        this.addLog('微软翻译返回异常: ' + raw.substring(0, 120));
        throw new Error('edge response mismatch');
      }
      const out: string[] = [];
      for (let i = 0; i < texts.length; i++) {
        const item: EdgeTranslateItem = parsed[i];
        const trs: EdgeTranslateText[] | undefined = item.translations;
        if (trs !== undefined && Array.isArray(trs) && trs.length > 0 && typeof trs[0].text === 'string' &&
          (trs[0].text as string).length > 0) {
          out.push(trs[0].text as string);
        } else {
          out.push(texts[i]);
        }
      }
      return out;
    } finally {
      try {
        client.destroy();
      } catch (e) {
        this.logError('requestEdgeTranslate');
      }
    }
  }

  private async requestTransmart(texts: string[], targetLang: string): Promise<string[]> {
    const client: http.HttpRequest = http.createHttp();
    try {
      const req: TransmartRequest = {
        header: {
          fn: 'auto_translation',
          session: '',
          client_key: 'browser-chrome-110.0.0-Mac OS'
        },
        type: 'plain',
        model_category: 'normal',
        source: {
          lang: 'auto',
          text_list: texts
        },
        target: {
          lang: targetLang
        }
      };
      const ua: string = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
      const ref: string = 'https://transmart.qq.com/zh-CN/index';
      const headers: TransmartHttpHeader = {
        'Content-Type': 'application/json',
        'Referer': ref,
        'User-Agent': ua,
        userAgent: ua,
        referer: ref
      };
      let resp: http.HttpResponse | null = null;
      try {
        resp = await client.request('https://transmart.qq.com/api/imt', {
          method: http.RequestMethod.POST,
          header: headers,
          extraData: JSON.stringify(req),
          expectDataType: http.HttpDataType.STRING,
          connectTimeout: 8000,
          readTimeout: 15000
        });
      } catch (reqErr) {
        let errText: string = '';
        try {
          const be: BusinessError = reqErr as BusinessError;
          errText = (be.code !== undefined ? be.code.toString() : '') + ' ' + (be.message || '');
        } catch (parseErr) {
          errText = String(reqErr);
        }
        this.addLog('翻译请求异常: ' + errText.substring(0, 140));
        throw new Error('request failed');
      }
      if (resp === null) {
        throw new Error('request failed');
      }
      if (resp.responseCode !== 200) {
        const bodyStr: string = typeof resp.result === 'string' ? resp.result as string : String(resp.result);
        this.addLog('翻译接口 HTTP ' + resp.responseCode.toString() + ': ' + bodyStr.substring(0, 120));
        throw new Error('HTTP ' + resp.responseCode.toString());
      }
      const raw: string = typeof resp.result === 'string' ? resp.result as string : String(resp.result);
      const parsed: TransmartResp = JSON.parse(raw) as TransmartResp;
      const arr: string[] | undefined = parsed.auto_translation;
      if (arr === undefined || !Array.isArray(arr) || arr.length !== texts.length) {
        this.addLog('翻译接口返回异常: ' + raw.substring(0, 120));
        throw new Error('translate response mismatch');
      }
      const out: string[] = [];
      for (let i = 0; i < texts.length; i++) {
        const v: string = arr[i];
        out.push(typeof v === 'string' && v.length > 0 ? v : texts[i]);
      }
      return out;
    } finally {
      try {
        client.destroy();
      } catch (e) {
        this.logError('requestTransmart');
      }
    }
  }

  private async performPageTranslation(tabId: number, c: webview.WebviewController, targetLang: string): Promise<void> {
    const collectJs: string = '(function(){try{var sels="p,li,h1,h2,h3,h4,h5,h6,td,th,blockquote,figcaption,dd,dt,div";var els=document.querySelectorAll(sels);var out=[];for(var i=0;i<els.length&&out.length<60;i++){var el=els[i];if(el.closest("script,style,noscript,code,pre,textarea,input,select,button,[contenteditable]")){continue;}if(el.querySelector("p,li,h1,h2,h3,h4,h5,h6,td,th,blockquote,figcaption,dd,dt,ul,ol,div")){continue;}var t=(el.innerText||el.textContent||"").replace(/\\s+/g," ").trim();if(t.length<2||t.length>800){continue;}el.setAttribute("data-gb-tr-idx",String(out.length));out.push(t);}return JSON.stringify(out);}catch(e){return "[]";}})()';
    const raw: string = await this.runJsOnController(c, collectJs);
    let texts: string[] = [];
    try {
      let jsonText: string = raw;
      if (raw.length > 1 && raw.charAt(0) === '"') {
        // ArkWeb runJavaScript 对字符串结果会再包一层 JSON 引号，这里先解一层
        jsonText = JSON.parse(raw) as string;
      }
      const parsed: string[] = JSON.parse(jsonText) as string[];
      if (Array.isArray(parsed)) {
        texts = parsed;
      }
    } catch (e) {
      this.addLog('翻译正文解析失败: ' + raw.substring(0, 100));
      texts = [];
    }
    if (texts.length === 0) {
      this.addLog('网页翻译: 未找到可翻译正文');
      throw new Error('no text');
    }
    this.addLog('翻译提取到正文 ' + texts.length.toString() + ' 段');
    const chunks: string[][] = [];
    let cur: string[] = [];
    let chars: number = 0;
    for (let i = 0; i < texts.length; i++) {
      const len: number = texts[i].length;
      if (cur.length > 0 && (cur.length >= 12 || chars + len > 1800)) {
        chunks.push(cur);
        cur = [];
        chars = 0;
      }
      cur.push(texts[i]);
      chars = chars + len;
    }
    if (cur.length > 0) {
      chunks.push(cur);
    }
    const translated: string[] = [];
    for (let i = 0; i < chunks.length; i++) {
      if (this.activeTabId !== tabId) {
        throw new Error('tab changed');
      }
      let part: string[] = [];
      try {
        part = await this.requestEdgeTranslate(chunks[i], targetLang);
      } catch (edgeErr) {
        this.addLog('微软翻译不可用，尝试备用腾讯翻译');
        part = await this.requestTransmart(chunks[i], targetLang);
      }
      for (let j = 0; j < part.length; j++) {
        translated.push(part[j]);
      }
    }
    if (this.activeTabId !== tabId || this.page !== 'web') {
      throw new Error('tab changed');
    }
    const payload: string = JSON.stringify(JSON.stringify(translated));
    const applyJs: string = '(function(){try{var tr=JSON.parse(' + payload + ');var els=document.querySelectorAll("[data-gb-tr-idx]");var n=0;for(var i=0;i<els.length;i++){var el=els[i];var idx=parseInt(el.getAttribute("data-gb-tr-idx")||"-1",10);if(idx>=0&&idx<tr.length){if(typeof el.__gbTrOrig==="undefined"){el.__gbTrOrig=el.innerHTML;}el.innerText=tr[idx];n++;}}return String(n);}catch(e){return "0";}})()';
    let applied: string = await this.runJsOnController(c, applyJs);
    if (applied.length > 1 && applied.charAt(0) === '"') {
      try {
        applied = JSON.parse(applied) as string;
      } catch (e) {
        // 保留原始计数文本
      }
    }
    this.addLog('网页翻译完成 · 目标 ' + targetLang + ' · 段落 ' + applied);
    this.pageTranslated = true;
  }

  private restorePageTranslation(): void {
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      this.pageTranslated = false;
      return;
    }
    const js: string = '(function(){try{var els=document.querySelectorAll("[data-gb-tr-idx]");for(var i=0;i<els.length;i++){var el=els[i];if(typeof el.__gbTrOrig!=="undefined"){el.innerHTML=el.__gbTrOrig;delete el.__gbTrOrig;}el.removeAttribute("data-gb-tr-idx");}return "ok";}catch(e){return "0";}})()';
    c.runJavaScript(js, (err: BusinessError, result: string) => {
      if (err) {
        promptAction.showToast({ message: '还原原文失败' });
        return;
      }
      this.pageTranslated = false;
      promptAction.showToast({ message: '已还原原文' });
    });
  }

  private translateCurrentPage(): void {
    if (this.page !== 'web' || this.url.length === 0) {
      promptAction.showToast({ message: '当前没有可翻译的网页' });
      return;
    }
    if (this.pageTranslated) {
      this.restorePageTranslation();
      return;
    }
    if (this.translating) {
      promptAction.showToast({ message: '正在翻译，请稍候' });
      return;
    }
    const tabId: number = this.activeTabId;
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      promptAction.showToast({ message: '网页尚未就绪' });
      return;
    }
    const targetLang: string = this.translateTarget;
    const label: string = this.translateTargetLabelOf(targetLang);
    this.addLog('开始翻译网页: ' + this.logUrlFor(this.activeTabId, this.url).substring(0, 64));
    this.translating = true;
    this.overlay = '';
    promptAction.showToast({ message: '正在翻译网页为' + label + '…' });
    this.performPageTranslation(tabId, c, targetLang).then(() => {
      this.translating = false;
      promptAction.showToast({ message: '已翻译为' + label });
    }).catch((err: Error) => {
      this.translating = false;
      this.addLog('网页翻译失败: ' + err.message);
      promptAction.showToast({ message: '翻译失败，请检查网络或稍后重试' });
    });
  }

  private scrollActiveToTop(): void {
    if (this.page === 'web') {
      const c: webview.WebviewController | undefined = this.activeController();
      if (c !== undefined) {
        try {
          c.runJavaScript('window.scrollTo({top:0,behavior:"smooth"});');
        } catch (e) {
          this.logError('scrollActiveToTop');
        }
      }
      this.topCollapsed = false;
      this.dockCollapsed = false;
      this.lastScrollY = -1;
      return;
    }
    try {
      this.startScroller.scrollEdge(Edge.Top);
    } catch (e) {
      this.logError('scrollActiveToTop');
    }
    this.startScrollY = 0;
    this.topCollapsed = false;
    this.dockCollapsed = false;
    this.lastScrollY = -1;
  }

  private submitAddress(): void {
    if (this.overlay !== 'address') {
      return;
    }
    let u: string = this.draftUrlInput.trim();
    if (u.length === 0) {
      return;
    }
    const lower: string = u.toLowerCase();
    const hasHttp: boolean = lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0;
    if (!hasHttp) {
      const colon: number = u.indexOf(':');
      const dot: number = u.indexOf('.');
      const slash: number = u.indexOf('/');
      const looksLikeScheme: boolean = colon > 0 && (dot < 0 || colon < dot) && (slash < 0 || colon < slash);
      if (looksLikeScheme && lower.indexOf('localhost:') !== 0) {
        u = this.searchUrl(u);
      } else if (lower.indexOf('localhost') === 0 || lower.indexOf('127.0.0.1') === 0) {
        u = 'http://' + u;
      } else if (dot >= 0 && u.indexOf(' ') < 0) {
        u = 'https://' + u;
      } else {
        u = this.searchUrl(u);
      }
    }
    if (u === 'http://' || u === 'https://') {
      return;
    }
    this.resetAddressSuggestions();
    this.overlay = '';
    this.openUrl(u);
  }

  private goBack(): void {
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      this.addLog('系统返回：Web 控制器尚未就绪，直接回到开始页');
      this.resetTabToStart(this.activeTabId);
      return;
    }
    let canBack: boolean = false;
    try {
      canBack = c.accessBackward();
      this.addLog('后退检测：accessBackward=' + (canBack ? 'true' : 'false'));
    } catch (e) {
      this.addLog('后退检测异常');
    }
    if (canBack) {
      try {
        this.tabNavAllowRedirectUntil.set(this.activeTabId, Date.now() + 8000);
        this.backGuardTabId = this.activeTabId;
        c.backward();
        this.dockCollapsed = false;
        this.topCollapsed = false;
        this.lastScrollY = -1;
        this.addLog('系统返回：已执行网页后退一级');
        return;
      } catch (e) {
        this.addLog('网页后退调用失败');
      }
    }
    this.addLog('系统返回：没有更早的网页历史，回到开始页');
    try {
      c.loadUrl('about:blank');
    } catch (e) {
      this.logError('goBack');
    }
    this.resetTabToStart(this.activeTabId);
  }

  private goForward(): void {
    if (this.page !== 'web') {
      return;
    }
    const c: webview.WebviewController | undefined = this.activeController();
    if (c === undefined) {
      return;
    }
    try {
      if (c.accessForward()) {
        this.tabNavAllowRedirectUntil.set(this.activeTabId, Date.now() + 8000);
        c.forward();
        this.addLog('网页前进一级');
      } else {
        this.addLog('前进检测：没有下一页');
      }
    } catch (e) {
      this.addLog('网页前进调用失败');
    }
  }

  private refreshActive(): void {
    this.resetExternalGuard();
    this.lastWebTouchTs = 0;
    this.tabNavAllowRedirectUntil.set(this.activeTabId, Date.now() + 10000);
    const c: webview.WebviewController | undefined = this.activeController();
    if (c !== undefined) {
      try {
        c.refresh();
      } catch (e) {
        this.logError('refreshActive');
      }
    }
  }

  private clearHideTimer(): void {
    if (this.hideTimer >= 0) {
      clearTimeout(this.hideTimer);
      this.hideTimer = -1;
    }
  }

  private scheduleAutoHide(): void {
    this.clearHideTimer();
    if (!this.autoCollapse || !this.autoHideEnabled || this.page !== 'web' || this.isFullOverlay() || this.hideDelaySec <= 0) {
      return;
    }
    this.hideTimer = setTimeout(() => {
      this.hideTimer = -1;
      if (this.autoCollapse && this.autoHideEnabled && this.page === 'web' && !this.isFullOverlay()) {
        this.dockCollapsed = true;
        this.topCollapsed = true;
      }
    }, this.hideDelaySec * 1000);
  }

  private noteUserActivity(): void {
    this.scheduleAutoHide();
  }

  private handleScroll(y: number): void {
    if (!this.autoCollapse) {
      this.topCollapsed = false;
      this.dockCollapsed = false;
      this.lastScrollY = -1;
      return;
    }
    this.scheduleAutoHide();
    if (this.lastScrollY < 0) {
      this.lastScrollY = y;
      return;
    }
    const dy: number = y - this.lastScrollY;
    if (dy > 10 && y > 70) {
      if (!this.dockCollapsed) {
        this.dockCollapsed = true;
      }
      if (!this.topCollapsed) {
        this.topCollapsed = true;
      }
    } else if (dy < -8) {
      // 只有向上滑动页面时才恢复顶部按钮和底栏；继续下滑保持隐藏
      if (this.dockCollapsed) {
        this.dockCollapsed = false;
      }
      if (this.topCollapsed) {
        this.topCollapsed = false;
      }
    }
    this.lastScrollY = y;
  }

  // 全屏浮层激活时隐藏底层浏览器内容与顶/底栏，避免透出卡片、按钮残影
  private isFullOverlay(): boolean {
    return this.overlay === 'history' || this.overlay === 'bookmarks' || this.overlay === 'downloads'
      || this.overlay === 'logs' || this.overlay === 'settings' || this.overlay === 'tabs'
      || this.overlay === 'sitePermissions' || this.overlay === 'adblock' || this.overlay === 'fontSize' || this.overlay === 'webSettings' || this.overlay === 'siteOverrides' || this.overlay === 'siteDetail' || this.overlay === 'toolbarCustomize'
      || this.overlay === 'maliciousGuard' || this.overlay === 'wallpaper' || this.overlay === 'startup' || this.overlay === 'addressDisplay' || this.overlay === 'tabAutoClose'
      || this.overlay === 'websitePrivacy' || this.overlay === 'bookmarkTransfer' || this.overlay === 'settingsTransfer'
      || this.overlay === 'exitClearItems' || this.overlay === 'clearNow' || this.overlay === 'openSource' || this.overlay === 'about'
      || this.overlay === 'userScripts' || this.overlay === 'resources' || this.overlay === 'streamPlay';
  }

  // 系统沉浸光感材质：全量开启交互形变、跟手流光和官方阴影，不做降级限制
  private glassMaterial(style: uiMaterial.ImmersiveStyle): uiMaterial.ImmersiveMaterial {
    return createGlassMaterial(style);
  }

  // 页面卡片材质：保留交互光感与形变，但关闭官方投影，避免卡片底部出现灰色阴影底
  private cardMaterial(style: uiMaterial.ImmersiveStyle): uiMaterial.ImmersiveMaterial {
    return createCardMaterial(style);
  }

  // 官方沉浸光感按钮材质：薄材质 + 自动反色 + 交互形变 + 跟手流光 + 官方阴影
  private glassButtonMaterial(): uiMaterial.ImmersiveMaterial {
    return createGlassButtonMaterial();
  }

  @Builder
  RefreshHeader() {
    RefreshHeaderView()
  }

  @Builder
  WebPages() {
    Stack() {
      ForEach(this.tabInfos, (tab: TabInfo) => {
        if (this.mountedTabsVersion >= 0 && this.mountedTabs.has(tab.id)) {
        Refresh({ refreshing: $$this.webRefreshing, builder: this.RefreshHeader() }) {
        Web({ src: this.sourceOf(tab.id), controller: this.controllerOf(tab.id), incognitoMode: tab.incognito })
          .id('webpage_' + tab.id.toString())
          .width('100%')
          .height('100%')
          .backgroundColor(Color.Transparent)
          .textZoomRatio(this.effectiveFontZoomFor(this.webHostFor(tab.id, this.webHostVersion)))
          .zoomAccess(true)
          .geolocationAccess(true)
          .javaScriptAccess(this.effectiveJsFor(this.webHostFor(tab.id, this.webHostVersion)))
          .domStorageAccess(this.effectiveCookiesFor(this.webHostFor(tab.id, this.webHostVersion)))
          .javaScriptOnDocumentStart(this.scriptStartItems)
          .javaScriptOnDocumentEnd(this.scriptEndItems)
          .imageAccess(this.effectiveImagesFor(this.webHostFor(tab.id, this.webHostVersion)))
          .multipleAccess(this.effectivePopupsFor(this.webHostFor(tab.id, this.webHostVersion)))
          .darkMode(this.isHostDark(this.webHostFor(tab.id, this.webHostVersion)) ? WebDarkMode.On : WebDarkMode.Off)
          .forceDarkAccess(this.isHostDark(this.webHostFor(tab.id, this.webHostVersion)))
          .onControllerAttached(() => {
            if (!this.hasTab(tab.id)) {
              return;
            }
            const controller: webview.WebviewController = this.controllerOf(tab.id);
            this.attachedTabs.add(tab.id);
            this.pendingClearHistory.add(tab.id);
            this.bindDownloadDelegate(controller);
            try {
              controller.enableAdsBlock(this.adblockEnabled);
            } catch (e) {
              this.logError('WebPages');
            }
            this.applyDesktopUA(controller, hostOf(this.tabInfoById(tab.id).url));
            this.applyBackForwardCache(controller, hostOf(this.tabInfoById(tab.id).url));
            const current: TabInfo = this.tabInfoById(tab.id);
            const src: string = this.sourceOf(tab.id);
            this.addLog('Web 控制器就绪 #' + tab.id.toString());
            if (current.url.length > 0 && current.url !== src) {
              try {
                controller.loadUrl(current.url);
                this.addLog('就绪后加载: ' + this.logUrlFor(tab.id, current.url));
              } catch (e) {
                this.addLog('加载调用失败: ' + this.logUrlFor(tab.id, current.url));
              }
            }
          })
          .visibility(tab.id === this.activeTabId && this.page === 'web' ? Visibility.Visible : Visibility.None)
          .onTouch((event: TouchEvent) => {
            if (event.type === TouchType.Down || event.type === TouchType.Up || event.type === TouchType.Move) {
              this.lastWebTouchTs = Date.now();
            }
          })
          .onLoadIntercept((event) => {
            let req: string = '';
            try {
              req = event.data.getRequestUrl();
            } catch (e) {
              this.logError('WebPages');
            }
            const rl: string = req.toLowerCase();
            if (rl.indexOf('http://') === 0 || rl.indexOf('https://') === 0) {
              let isMainFrame: boolean = true;
              try {
                isMainFrame = event.data.isMainFrame();
              } catch (e) {
                isMainFrame = true;
              }
              if (this.maliciousBlockEnabled) {
                if (isMainFrame && this.maliciousAllowedUrl !== req) {
                  const hit: MaliciousHit | null = this.maliciousHitFor(req);
                  if (hit !== null) {
                    this.maliciousWarningUrl = req;
                    this.maliciousWarningHost = hit.host;
                    this.maliciousWarningReason = hit.reason;
                    this.maliciousWarningTabId = tab.id;
                    this.maliciousWarningVisible = true;
                    this.recordMaliciousBlock(hit);
                    this.addLog('已拦截可疑网址: ' + hit.host);
                    return true;
                  }
                }
              }
              if (this.blockAutoRedirect) {
                let isRedirectMain: boolean = false;
                try {
                  isRedirectMain = event.data.isRedirect() && event.data.isMainFrame();
                } catch (e) {
                  isRedirectMain = false;
                }
                if (isRedirectMain) {
                  const nowTs: number = Date.now();
                  const recentTouch: boolean = this.lastWebTouchTs > 0 && (nowTs - this.lastWebTouchTs) <= 2500;
                  const beginTs: number | undefined = this.tabPageBeginTs.get(tab.id);
                  const initialPhase: boolean = beginTs !== undefined && (nowTs - beginTs) <= 1500;
                  const navGrace: boolean = (this.tabNavAllowRedirectUntil.get(tab.id) || 0) > nowTs;
                  const targetHost: string = hostOf(req).toLowerCase();
                  const currentHost: string = hostOf(this.tabInfoById(tab.id).url).toLowerCase();
                  if (!recentTouch && !initialPhase && !navGrace && targetHost.length > 0 && currentHost.length > 0 && targetHost !== currentHost) {
                    this.addLog('已拦截自动重定向: ' + currentHost + ' → ' + targetHost);
                    promptAction.showToast({ message: '已拦截自动重定向：' + targetHost });
                    return true;
                  }
                }
              }
              // 主框架导航在请求发出前就切换到目标站点配置，页面首次加载即使用新站点的 JS/图片/Cookies/弹窗等覆盖项
              if (isMainFrame) {
                const targetHost: string = hostOf(req);
                if (tab.id === this.activeTabId) {
                  this.applyCookiePolicy(targetHost);
                }
                this.setWebHost(tab.id, targetHost);
              }
              return false;
            }
            if (req.length === 0 || rl.indexOf('about:') === 0 || rl.indexOf('data:') === 0 || rl.indexOf('blob:') === 0 ||
              rl.indexOf('javascript:') === 0) {
              return false;
            }
            const shortReq: string = req.length > 48 ? req.substring(0, 48) + '...' : req;
            let fromGesture: boolean = false;
            try {
              fromGesture = event.data.isRequestGesture();
            } catch (e) {
              fromGesture = false;
            }
            const safeOk: boolean = isSafeExternalUrl(req);
            if (!safeOk) {
              this.addLog('已拦截外部协议（危险协议）: ' + shortReq);
              return true;
            }
            // 只响应真实用户点击：网页脚本自动跳转（包括白名单协议）直接拦截，不再静默拉起外部应用
            const recentTouch: boolean = this.lastWebTouchTs > 0 && (Date.now() - this.lastWebTouchTs) <= 2500;
            if (!fromGesture || !recentTouch) {
              this.addLog('已拦截外部协议（非用户点击）: ' + shortReq);
              return true;
            }
            const currentPageUrl: string = this.tabInfoById(tab.id).url;
            if (this.externalGuardTabId === tab.id && this.externalGuardUrl === currentPageUrl) {
              this.addLog('外部协议本页已询问过，忽略重复请求: ' + shortReq);
              return true;
            }
            this.externalGuardTabId = tab.id;
            this.externalGuardUrl = currentPageUrl;
            this.addLog('外部协议校验: safe=true gesture=' + fromGesture.toString());
            this.addLog('等待确认拉起外部应用: ' + shortReq);
            this.askExternalScheme(req);
            return true;
          })
          .onInterceptRequest((event) => {
            if (!event) {
              return null;
            }
            let reqUrl: string = '';
            let mainFrame: boolean = false;
            let sniffHint: string = '';
            let sniffDest: string = '';
            let sniffAccept: string = '';
            let sniffCt: string = '';
            let sniffHasRange: boolean = false;
            try {
              reqUrl = event.request.getRequestUrl();
              mainFrame = event.request.isMainFrame();
            } catch (e) {
              this.logError('WebPages');
            }
            try {
              const hs = event.request.getRequestHeader();
              for (let hi = 0; hi < hs.length; hi++) {
                const hk: string = (hs[hi].headerKey || '').toLowerCase();
                const hv: string = hs[hi].headerValue || '';
                if (hk === 'sec-fetch-dest') {
                  sniffDest = hv;
                } else if (hk === 'accept') {
                  sniffAccept = hv;
                } else if (hk === 'content-type') {
                  sniffCt = hv;
                } else if (hk === 'range') {
                  sniffHasRange = true;
                }
              }
              sniffHint = sniffHintOfHeaders(sniffDest, sniffAccept, sniffCt);
            } catch (e) {
              sniffHint = '';
            }
            if (!mainFrame && reqUrl.length > 0) {
              if (!sniffIsStaticAsset(reqUrl)) {
                this.recordSniffDiag(sniffRequestDiagLine(reqUrl, sniffDest, sniffAccept, sniffCt, sniffHasRange, sniffHint));
              }
              this.recordSniffedUrl(tab.id, reqUrl, sniffHint);
            }
            if (!this.adblockEnabled || mainFrame || reqUrl.length === 0) {
              return null;
            }
            if (this.isImageLikeUrl(reqUrl) && !this.adblockHostBlocked(hostOf(reqUrl))) {
              return null;
            }
            if (this.adblockUrlBlocked(reqUrl)) {
              if (this.isImageLikeUrl(reqUrl)) {
                this.addLog('广告拦截图片: ' + hostOf(reqUrl));
              }
              return this.createBlockedResponse();
            }
            return null;
          })
          .onPermissionRequest((event) => {
            if (!event) {
              return;
            }
            let host: string = hostOf(this.tabInfoById(tab.id).url);
            try {
              const origin: string = event.request.getOrigin();
              if (origin.length > 0) {
                host = hostOf(origin);
              }
            } catch (e) {
              this.logError('permissionOrigin');
            }
            event.request.getAccessibleResource().then((resources: Array<string>) => {
              this.handlePermissionRequest(host, resources,
                () => { event.request.deny(); },
                (res: string[]) => { event.request.grant(res); });
            }).catch((err: BusinessError) => {
              event.request.deny();
            });
          })
          .onGeolocationShow((event) => {
            if (!event) {
              return;
            }
            const origin: string = event.origin;
            this.addLog('网页请求位置权限: ' + hostOf(origin));
            this.handleGeolocationRequest(origin, (allow: boolean, retain: boolean) => {
              try {
                event.geolocation.invoke(origin, allow, retain);
              } catch (e) {
                this.addLog('位置权限授权调用失败');
              }
            });
          })
          .onWindowNew((event) => {
            if (!this.effectivePopupsFor(hostOf(this.tabInfoById(tab.id).url))) {
              this.addLog('已拦截弹出窗口');
              return;
            }
            this.addLog('网页请求打开新窗口');
            this.openWindowInNewTab(event.handler, tab.incognito);
          })
          .onContextMenuShow((event: OnContextMenuShowEvent) => {
            return this.handleContextMenu(event);
          })
          .onShowFileSelector((event) => {
            if (!event) {
              return false;
            }
            try {
              const opts: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
              let multi: boolean = false;
              try {
                multi = event.fileSelector.getMode() === FileSelectorMode.FileOpenMultipleMode;
              } catch (e) {
                this.logError('WebPages');
              }
              opts.maxSelectNumber = multi ? 9 : 1;
              const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
              documentPicker.select(opts).then((result: Array<string>) => {
                try {
                  event.result.handleFileList(result);
                } catch (e) {
                  this.logError('WebPages');
                }
              }).catch((err: BusinessError) => {
                try {
                  event.result.handleFileList([]);
                } catch (e) {
                  this.logError('WebPages');
                }
              });
              return true;
            } catch (e) {
              return false;
            }
          })
          .onScroll((event) => {
            if (tab.id === this.activeTabId && this.page === 'web') {
              this.tabScrollY.set(tab.id, event.yOffset < 0 ? 0 : event.yOffset);
              this.handleScroll(event.yOffset);
            }
          })
          .onPageBegin((event) => {
            if (!this.hasTab(tab.id)) {
              return;
            }
            if (event.url === 'about:blank') {
              if (this.backGuardTabId === tab.id && tab.id === this.activeTabId && this.page === 'web') {
                this.backGuardTabId = -1;
                this.addLog('系统返回命中空白页，直接回到开始页');
                this.resetTabToStart(tab.id);
              }
              return;
            }
            const beginLower: string = event.url.toLowerCase();
            if (!(beginLower.indexOf('http://') === 0 || beginLower.indexOf('https://') === 0)) {
              return;
            }
            this.clearSniffedForTab(tab.id);
            if (tab.id === this.activeTabId) {
              this.toolbarPushedTabId = -1;
            }
            this.tabPageBeginTs.set(tab.id, Date.now());
            if (tab.id === this.activeTabId && this.adPickActive) {
              this.stopAdPickPolling();
            }
            if (this.externalGuardTabId === tab.id && this.externalGuardUrl !== event.url) {
              this.resetExternalGuard();
            }
            this.tabError.delete(tab.id);
            this.tabProgress.set(tab.id, 5);
            const pageHost: string = hostOf(event.url);
            this.setWebHost(tab.id, pageHost);
            const origin: string = this.originOf(event.url);
            if (origin.length > 0) {
              try {
                webview.GeolocationPermissions.deleteAllGeolocation();
              } catch (e) {
                this.logError('deleteAllGeolocation');
              }
            }
            this.applyDesktopUA(this.controllerOf(tab.id), pageHost);
            this.applyBackForwardCache(this.controllerOf(tab.id), pageHost);
            if (tab.id === this.activeTabId) {
              this.applyCookiePolicy(pageHost);
            }
            if (this.tabInfoById(tab.id).url.length === 0) {
              this.applyPageUrl(tab.id, event.url);
            }
            if (tab.id === this.activeTabId && this.page === 'web') {
              this.addLog('开始加载: ' + this.logUrlFor(tab.id, event.url.length > 0 ? event.url : this.url));
              this.pageLoading = true;
              this.loadProgress = 5;
              this.loadError = '';
              this.readingMode = false;
            }
          })
          .onProgressChange((event) => {
            if (!this.hasTab(tab.id)) {
              return;
            }
            const p: number = Math.min(100, Math.max(0, event.newProgress));
            this.tabProgress.set(tab.id, p);
            if (tab.id === this.activeTabId && this.page === 'web') {
              this.loadProgress = p;
              this.pageLoading = p < 100 && this.loadError.length === 0;
            }
          })
          .onTitleReceive((event) => {
            if (!this.hasTab(tab.id)) {
              return;
            }
            this.updateTabTitle(tab.id, event.title);
          })
          .onPageEnd((event) => {
            if (!this.hasTab(tab.id)) {
              return;
            }
            if (tab.id === this.activeTabId) {
              this.pageTranslated = false;
            }
            const pageUrl: string = event.url.length > 0 ? event.url : '';
            const current: TabInfo = this.tabInfoById(tab.id);
            if (pageUrl === 'about:blank') {
              // 后退落回初始空白页时直接回开始页；其余情况忽略，避免把刚打开的网页重置回开始页
              if (this.backGuardTabId === tab.id && tab.id === this.activeTabId && this.page === 'web') {
                this.backGuardTabId = -1;
                this.addLog('系统返回命中空白页，直接回到开始页');
                this.resetTabToStart(tab.id);
              }
              return;
            }
            if (this.backGuardTabId === tab.id) {
              this.backGuardTabId = -1;
            }
            const endLower: string = pageUrl.toLowerCase();
            if (pageUrl.length > 0 && !(endLower.indexOf('http://') === 0 || endLower.indexOf('https://') === 0)) {
              // 忽略 bilibili:// 等外部协议跳转，避免错误页覆盖当前网页
              return;
            }
            this.tabProgress.set(tab.id, 100);
            if (pageUrl.length > 0) {
              this.applyPageUrl(tab.id, pageUrl);
            }
            if (tab.id === this.activeTabId) {
              this.loadProgress = 100;
              this.pageLoading = false;
              if (this.page === 'web') {
                this.addLog('加载完成: ' + this.logUrlFor(tab.id, pageUrl.length > 0 ? pageUrl : this.url));
                this.scheduleAutoHide();
              }
              this.injectAdblock(tab.id);
              this.injectImageRepair(tab.id);
              this.injectTiebaBottomLift(tab.id);
              if (hostOf(pageUrl).toLowerCase().indexOf('tieba.baidu.com') >= 0) {
                const diagTab: number = tab.id;
                setTimeout(() => {
                  if (this.hasTab(diagTab) && diagTab === this.activeTabId) {
                    this.logTiebaImageDiagnostic(diagTab);
                  }
                }, 3000);
              }
            }
            const restoreRaw: number | undefined = this.pendingRestoreScroll.get(tab.id);
            if (restoreRaw !== undefined && restoreRaw > 0) {
              this.pendingRestoreScroll.delete(tab.id);
              const restoreVal: number = Math.round(restoreRaw);
              setTimeout(() => {
                if (!this.hasTab(tab.id)) {
                  return;
                }
                try {
                  this.controllerOf(tab.id).runJavaScript('window.scrollTo(0,' + restoreVal.toString() + ');');
                } catch (e) {
                  this.logError('restoreScroll');
                }
              }, 160);
            }
            if (this.pendingClearHistory.has(tab.id)) {
              this.pendingClearHistory.delete(tab.id);
              try {
                this.controllerOf(tab.id).clearHistory();
              } catch (e) {
                this.logError('clearHistory');
              }
            }
          })
          .onErrorReceive((event) => {
            if (!event.request.isMainFrame() || !this.hasTab(tab.id)) {
              return;
            }
            const code: number = event.error.getErrorCode();
            if (code === -3 || code === -302) {
              return;
            }
            let reqUrl: string = '';
            try {
              reqUrl = event.request.getRequestUrl();
            } catch (e) {
              this.logError('WebPages');
            }
            if (reqUrl.length > 0) {
              const reqLower: string = reqUrl.toLowerCase();
              if (!(reqLower.indexOf('http://') === 0 || reqLower.indexOf('https://') === 0)) {
                return;
              }
            }
            const msg: string = this.friendlyError(code, event.error.getErrorInfo());
            this.addLog('加载失败(' + code.toString() + '): ' + msg + ' · ' + event.error.getErrorInfo());
            this.tabError.set(tab.id, msg);
            if (tab.id === this.activeTabId && this.page === 'web') {
              this.loadError = msg;
              this.pageLoading = false;
            }
          })
        }
        .width('100%')
        .height('100%')
        .onRefreshing(() => {
          if (tab.id === this.activeTabId && this.page === 'web') {
            this.addLog('下拉刷新: ' + this.logUrlFor(tab.id, this.url));
            this.vibrateTap(40);
            this.refreshActive();
          }
          setTimeout(() => {
            this.webRefreshing = false;
          }, 700);
        })
        // 只隐藏内部 Web 不够：非当前标签的 Refresh 仍占满整屏并会拦截手势。
        // 同时把非当前标签整体移到屏幕外并禁用交互，避免 ArkWeb 原生画面留在最上层挡住触摸。
        .visibility(tab.id === this.activeTabId && this.page === 'web' ? Visibility.Visible : Visibility.None)
        .hitTestBehavior(tab.id === this.activeTabId && this.page === 'web' ? HitTestMode.Default : HitTestMode.None)
        .enabled(tab.id === this.activeTabId && this.page === 'web')
        .position({ x: tab.id === this.activeTabId && this.page === 'web' ? 0 : -4096, y: 0 })
        .zIndex(tab.id === this.activeTabId ? 1 : 0)
        }
      }, (tab: TabInfo) => tab.id.toString() + '_' + (tab.incognito ? '1' : '0'))
    }
    .width('100%')
    .height('100%')
    .clip(true)
    // 网页内容从状态栏下方开始，顶部不再被状态栏遮挡
    .padding({ top: this.statusBarHeight })
    // 全屏浮层打开时不再把 ArkWeb 设为 Visibility.Hidden：部分机型恢复显示后 Web 内部滚动会失效。
    // 改为透明 + 关闭命中测试，Web 保持挂载和渲染状态。
    .opacity(this.page === 'web' && !this.isFullOverlay() ? 1 : 0)
    .animation({ duration: 240, curve: Curve.EaseOut })
    .visibility(Visibility.Visible)
    .hitTestBehavior(this.page === 'web' && !this.isFullOverlay() ? HitTestMode.Default : HitTestMode.None)
  }

  @Builder
  SliderGlyph(size: number, color: string) {
    Stack() {
      Row().width(size * 0.86).height(2).borderRadius(1).backgroundColor(color).offset({ x: 0, y: -size * 0.32 })
      Row().width(size * 0.86).height(2).borderRadius(1).backgroundColor(color).offset({ x: 0, y: 0 })
      Row().width(size * 0.86).height(2).borderRadius(1).backgroundColor(color).offset({ x: 0, y: size * 0.32 })
      Row().width(size * 0.26).height(size * 0.26).borderRadius(size * 0.13).backgroundColor(color).offset({ x: size * 0.24, y: -size * 0.32 })
      Row().width(size * 0.26).height(size * 0.26).borderRadius(size * 0.13).backgroundColor(color).offset({ x: -size * 0.16, y: 0 })
      Row().width(size * 0.26).height(size * 0.26).borderRadius(size * 0.13).backgroundColor(color).offset({ x: size * 0.08, y: size * 0.32 })
    }
    .width(size)
    .height(size)
  }

  @Builder
  DockAction(item: string) {
    if (item === 'back') {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left'))
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
          .fontColor([AppColors.INK])
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .opacity(this.page === 'web' ? 1 : 0.36)
      .accessibilityText('后退')
      .onClick(() => {
        if (this.page === 'web') {
          this.goBack();
        }
      })
    } else if (item === 'forward') {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
          .fontColor([AppColors.INK])
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .opacity(this.page === 'web' ? 1 : 0.36)
      .accessibilityText('前进')
      .onClick(() => {
        this.goForward();
      })
    } else if (item === 'address') {
      Row() {
        Text(this.addressBarText())
          .fontSize(12)
          .fontColor(this.page === 'web' ? AppColors.INK_DARK : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(2)
      .height(40)
      .padding({ left: 10, right: 10 })
      .backgroundColor('rgba(255,255,255,0.24)')
      .borderRadius(20)
      .alignItems(VerticalAlign.Center)
      .gesture(
        GestureGroup(GestureMode.Exclusive,
          TapGesture({ count: 2 })
            .onAction(() => {
              this.scrollActiveToTop();
            }),
          TapGesture({ count: 1 })
            .onAction(() => {
              this.resetAddressSuggestions();
              this.draftUrl = this.page === 'web' ? this.url : '';
              this.draftUrlInput = this.draftUrl;
              this.overlay = 'address';
              this.focusAddressInput();
            }),
          PanGesture({ direction: PanDirection.Horizontal, distance: 24 })
            .onActionEnd((event: GestureEvent) => {
              if (this.page !== 'web') {
                return;
              }
              if (event.offsetX > 50) {
                this.goBack();
              } else if (event.offsetX < -50) {
                this.goForward();
              }
            })
        )
      )
    } else if (item === 'share') {
      Row() {
        SymbolGlyph($r('sys.symbol.share'))
          .fontSize(19)
          .fontWeight(FontWeight.Medium)
          .fontColor([AppColors.INK])
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('分享')
      .onClick(() => {
        this.overlay = 'share';
      })
    } else if (item === 'bookmark') {
      Row() {
        SymbolGlyph($r('sys.symbol.bookmark'))
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor([AppColors.INK])
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('添加书签')
      .onClick(() => {
        this.bookmarkQuery = '';
        this.overlay = 'bookmarks';
      })
    } else if (item === 'tabs') {
      Stack({ alignContent: Alignment.TopEnd }) {
        Row() {
          SymbolGlyph($r('sys.symbol.square_on_square'))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor([AppColors.INK])
        }
        .width(34)
        .height(44)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        if (this.tabInfos.length > 1) {
          Text(this.tabInfos.length.toString())
            .fontSize(8)
            .fontColor(AppColors.WHITE)
            .width(15)
            .height(15)
            .textAlign(TextAlign.Center)
            .backgroundColor(AppColors.ACCENT)
            .borderRadius(8)
            .margin({ top: 4, right: 0 })
        }
      }
      .layoutWeight(1)
      .height(44)
      .accessibilityText('标签页')
      .onClick(() => {
        this.openTabsOverlay();
      })
    } else if (item === 'history') {
      Stack({ alignContent: Alignment.TopEnd }) {
        Row() {
          SymbolGlyph($r('sys.symbol.clock'))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor([AppColors.INK])
        }
        .width(34)
        .height(44)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        if (this.history.length > 0) {
          Text(this.history.length > 99 ? '99' : this.history.length.toString())
            .fontSize(8)
            .fontColor(AppColors.WHITE)
            .width(15)
            .height(15)
            .textAlign(TextAlign.Center)
            .backgroundColor(AppColors.ACCENT)
            .borderRadius(8)
            .margin({ top: 4, right: 0 })
        }
      }
      .layoutWeight(1)
      .height(44)
      .accessibilityText('历史记录')
      .onClick(() => {
        this.overlay = 'history';
      })
    } else if (item === 'home') {
      Row() {
        SymbolGlyph($r('sys.symbol.house'))
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor([AppColors.INK])
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('主页')
      .onClick(() => {
        this.overlay = '';
        if (this.page === 'web') {
          this.resetTabToStart(this.activeTabId);
        } else {
          this.scrollActiveToTop();
        }
      })
    } else if (item === 'refresh') {
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_clockwise'))
          .fontSize(20)
          .fontColor([this.page === 'web' ? AppColors.INK : 'rgba(23,26,34,0.36)'])
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('刷新')
      .onClick(() => {
        if (this.page === 'web') {
          this.refreshActive();
        } else {
          promptAction.showToast({ message: '当前已在主页' });
        }
      })
    } else if (item === 'downloads') {
      Row() {
        Text('↓')
          .fontSize(21)
          .fontColor(AppColors.INK)
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('下载')
      .onClick(() => {
        this.overlay = 'downloads';
      })
    } else if (item === 'tools') {
      Row() {
        Text('Aa')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.page === 'web' ? AppColors.INK : 'rgba(23,26,34,0.36)')
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('网页工具')
      .onClick(() => {
        if (this.page === 'web') {
          this.overlay = 'tools';
        } else {
          promptAction.showToast({ message: '打开网页后可使用网页工具' });
        }
      })
    } else if (item === 'settings') {
      Row() {
        this.SliderGlyph(18, AppColors.INK)
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('设置')
      .onClick(() => {
        this.overlay = 'settings';
      })
    } else if (item === 'top') {
      Row() {
        Text('↑')
          .fontSize(20)
          .fontColor(AppColors.INK)
      }
      .layoutWeight(1)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .accessibilityText('回到顶部')
      .onClick(() => {
        this.scrollActiveToTop();
      })
    }
  }

  @Builder
  BottomDock() {
    Stack() {
      Stack({ alignContent: Alignment.TopStart }) {
        Row() {
          ForEach(this.visibleToolbarItems(), (item: string) => {
            this.DockAction(item)
          }, (item: string) => item)
        }
        .width('100%')
        .height('100%')
        .padding({ left: 8, right: 6 })
        .alignItems(VerticalAlign.Center)

        // 顶部高光装饰：不参与触摸，不影响材质跟手形变
        Column()
          .width('100%')
          .height(1)
          .linearGradient({
            angle: 90,
            colors: [
              ['rgba(255,255,255,0.0)', 0.0],
              ['rgba(255,255,255,0.58)', 0.5],
              ['rgba(255,255,255,0.0)', 1.0]
            ]
          })
          .hitTestBehavior(HitTestMode.None)

        // 加载进度：融入底栏顶部，从左向右形成蓝色渐变流光
        if (this.page === 'web' && this.pageLoading) {
          Stack({ alignContent: Alignment.TopStart }) {
            Column()
              .width('100%')
              .height('100%')
              .linearGradient({
                angle: 90,
                colors: [
                  ['rgba(10,89,247,0.46)', 0.0],
                  ['rgba(10,89,247,0.31)', 0.48],
                  ['rgba(10,89,247,0.22)', 0.78],
                  ['rgba(10,89,247,0.12)', 1.0]
                ]
              })
          }
          .width('100%')
          .height('100%')
          .align(Alignment.TopStart)
          .hitTestBehavior(HitTestMode.None)
          .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
        }

        // 粒子进度光：鸿蒙蓝粒子从左向右飘动，随加载结束淡出
        if (this.page === 'web' && this.pageLoading) {
          Particle({
            particles: [
              {
                emitter: {
                  particle: {
                    type: ParticleType.POINT,
                    config: {
                      radius: 0.9 + this.particleStrength / 200
                    },
                    count: this.particleCount * 3,
                    lifetime: 1700,
                    lifetimeRange: 300
                  },
                  emitRate: Math.max(4, Math.round(this.particleCount * 0.62)),
                  position: [0, 0],
                  size: [4, '100%'],
                  shape: ParticleEmitterShape.RECTANGLE
                },
                color: {
                  range: ['#0A59F7', '#4D8DFF']
                },
                opacity: {
                  range: [0.25, 0.85],
                  updater: {
                    type: ParticleUpdater.CURVE,
                    config: [
                      { from: 0.0, to: Math.min(1, 0.62 * this.particleStrength / 90), startMillis: 0, endMillis: 350, curve: Curve.EaseOut },
                      { from: Math.min(1, 0.62 * this.particleStrength / 90), to: Math.min(1, 0.62 * this.particleStrength / 90), startMillis: 350, endMillis: 1000, curve: Curve.Linear },
                      { from: Math.min(1, 0.62 * this.particleStrength / 90), to: 0.0, startMillis: 1000, endMillis: 1700, curve: Curve.EaseIn }
                    ]
                  }
                },
                scale: {
                  range: [1.0, 1.0],
                  updater: {
                    type: ParticleUpdater.CURVE,
                    config: [
                      { from: 0.7, to: 1.05, startMillis: 0, endMillis: 350, curve: Curve.EaseOut },
                      { from: 1.05, to: 1.0, startMillis: 350, endMillis: 1000, curve: Curve.Linear },
                      { from: 1.0, to: 0.55, startMillis: 1000, endMillis: 1700, curve: Curve.EaseIn }
                    ]
                  }
                },
                velocity: {
                  speed: [70, 120],
                  angle: [-3, 3]
                }
              }
            ]
          })
            .width('100%')
            .height('100%')
            .hitTestBehavior(HitTestMode.None)
            .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
        }
      }
      .borderRadius(this.compactWindow ? 24 : 28)
      .clip(true)
      .systemMaterial(this.glassMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))
      .width('100%')
      .height(this.compactWindow ? 50 : 58)
    }
    .borderRadius(this.compactWindow ? 24 : 28)
    .border({ width: 0.6, color: 'rgba(20,32,60,0.12)' })
    .backgroundColor('rgba(255,255,255,0.01)')
    .shadow({ radius: this.compactWindow ? 22 : 28, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: this.compactWindow ? 7 : 9 })
    .width('100%')
    .height(this.compactWindow ? 50 : 58)
  }

  // 仅历史记录页私有：清空确认弹窗，保留原清空后的持久化与 Toast 逻辑
  private confirmClearHistory(): void {
    if (this.history.length === 0) {
      return;
    }
    promptAction.showDialog({
      title: '清空历史记录',
      message: '将删除全部浏览记录，且无法恢复。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '清空', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        this.history = [];
        this.persistState();
        promptAction.showToast({ message: '已清空历史记录' });
      }
    }).catch((err: BusinessError) => {
    });
  }









  private confirmClearKind(kind: string): void {
    let title: string = '立即清理';
    let msg: string = '';
    if (kind === 'cache') {
      title = '清理网页缓存';
      msg = '将清除所有标签页的网页缓存，不影响书签、历史和登录状态。';
    } else if (kind === 'cookies') {
      title = '清理 Cookies';
      msg = '将清除全部网站登录 Cookie，部分网站可能需要重新登录。';
    } else if (kind === 'history') {
      title = '清理浏览历史';
      if (this.history.length === 0) {
        promptAction.showToast({ message: '暂无历史记录' });
        return;
      }
      msg = '将删除全部 ' + this.history.length.toString() + ' 条历史记录，不影响书签。';
    } else if (kind === 'downloads') {
      title = '清理下载记录';
      const done: number = this.clearedDownloadCount();
      if (done === 0) {
        promptAction.showToast({ message: '暂无可清理的下载记录' });
        return;
      }
      msg = '将清除 ' + done.toString() + ' 条已完成/失败/已取消的下载记录，正在下载的任务会保留。';
    }
    promptAction.showDialog({
      title: title,
      message: msg,
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '清理', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.ShowDialogSuccessResponse) => {
      if (res.index === 1) {
        if (kind === 'cache') {
          this.clearCacheOnly();
        } else if (kind === 'cookies') {
          this.clearCookiesOnly();
        } else if (kind === 'history') {
          this.clearHistoryOnly();
        } else if (kind === 'downloads') {
          this.clearDownloadsOnly();
        }
        if (kind === 'history' || kind === 'downloads') {
          this.persistState();
        }
        promptAction.showToast({ message: title + '完成' });
      }
    }).catch((err: BusinessError) => {
    });
  }

  private settingsSearchEntries(): SettingSearchEntry[] {
    const state: SettingsSearchState = {
      wallpaperMode: this.wallpaperMode,
      wallpaperLabel: this.wallpaperLabel(),
      autoCollapse: this.autoCollapse,
      autoHideEnabled: this.autoHideEnabled,
      visibleToolbarCount: this.visibleToolbarItems().length,
      startupModeLabel: this.startupModeLabel(),
      addressBarDisplayLabel: this.addressDisplayLabel(),
      tabAutoCloseLabel: this.tabAutoCloseLabel(),
      showRecent: this.showRecent,
      showShortcutCards: this.showShortcutCards,
      showLogCard: this.showLogCard,
      saveHistory: this.saveHistory,
      fontFollowSystem: this.fontFollowSystem,
      darkWeb: this.darkWeb,
      desktopMode: this.desktopMode,
      javaScriptEnabled: this.javaScriptEnabled,
      imagesAllowed: this.imagesAllowed,
      cookiesEnabled: this.cookiesEnabled,
      popupEnabled: this.popupEnabled,
      backNoReload: this.backNoReload,
      sitePermissionHostCount: this.sitePermissionHostCount(),
      adblockRuleCount: this.adblockRuleCount(),
      adblockEnabled: this.adblockEnabled,
      maliciousBlockEnabled: this.maliciousBlockEnabled,
      blockAutoRedirect: this.blockAutoRedirect,
      userScriptCount: this.userScripts.length,
      userScriptsEnabled: this.userScriptsEnabled,
      bookmarkCount: this.bookmarks.length,
      downloadCount: this.downloads.length,
      downloadModeText: this.downloadModeText(),
      exitClearEnabled: this.exitClearEnabled,
      exitClearSelectedCount: this.exitClearSelectedCount(),
      logCount: this.logs.length,
      particleCount: this.particleCount,
      particleStrength: this.particleStrength,
      hapticEnabled: this.hapticEnabled,
      appIconStyleLabel: this.appIconLabel()
    };
    return buildSettingSearchEntries(state);
  }

  private filteredSettingsEntries(): SettingSearchEntry[] {
    return filterSettingSearchEntries(this.settingsSearchEntries(), this.settingsQuery);
  }

  private applySettingSearchEntry(e: SettingSearchEntry): void {
    if (e.kind === 'overlay' && e.target === 'onboarding') {
      this.settingsQuery = '';
      this.reopenOnboarding();
      return;
    }
    if (e.kind === 'overlay') {
      this.settingsQuery = '';
      this.captureCurrentScroll();
      if (e.target === 'siteOverrides') {
        this.siteOverridesParent = 'settings';
      }
      if (e.target === 'userScripts') {
        this.resetUserScriptEditor();
      }
      this.overlayReturn = 'settings';
      this.overlay = e.target;
      return;
    }
    if (e.kind === 'toggle') {
      this.toggleSettingBySearch(e.target);
      if (e.target !== 'desktopMode') {
        promptAction.showToast({ message: e.title + ' 已更新' });
      }
      return;
    }
    if (e.target === 'toolbarSettings' || e.target === 'toolbarCustomize') {
      this.settingsQuery = '';
      if (e.target === 'toolbarCustomize') {
        this.captureCurrentScroll();
        this.overlayReturn = 'settings';
        this.overlay = 'toolbarCustomize';
      }
      return;
    }
    if (e.target === 'exportBookmarks') {
      this.exportBookmarks();
    } else if (e.target === 'importBookmarks') {
      this.importBookmarks();
    } else if (e.target === 'exportSettingsBackup') {
      this.exportSettingsBackup();
    } else if (e.target === 'importSettingsBackup') {
      this.importSettingsBackup();
    } else if (e.target === 'exportLogs') {
      this.exportLogs();
    } else if (e.target === 'wallpaperGradient') {
      this.setWallpaperMode('gradient');
    } else if (e.target === 'wallpaperGray') {
      this.setWallpaperMode('gray');
    } else if (e.target === 'wallpaperCustom') {
      this.pickCustomWallpaper();
    }
  }

  private toggleSettingBySearch(key: string): void {
    let needWebRefresh: boolean = false;
    if (key === 'autoCollapse') {
      this.autoCollapse = !this.autoCollapse;
      if (!this.autoCollapse) {
        this.dockCollapsed = false;
        this.topCollapsed = false;
        this.clearHideTimer();
      } else {
        this.scheduleAutoHide();
      }
    } else if (key === 'autoHideEnabled') {
      this.autoHideEnabled = !this.autoHideEnabled;
      if (!this.autoHideEnabled) {
        this.clearHideTimer();
      } else if (this.autoCollapse) {
        this.scheduleAutoHide();
      }
    } else if (key === 'darkWeb') {
      this.darkWeb = !this.darkWeb;
    } else if (key === 'desktopMode') {
      this.toggleDesktopMode();
      return;
    } else if (key === 'javaScriptEnabled') {
      this.javaScriptEnabled = !this.javaScriptEnabled;
      needWebRefresh = true;
    } else if (key === 'imagesAllowed') {
      this.imagesAllowed = !this.imagesAllowed;
      needWebRefresh = true;
    } else if (key === 'cookiesEnabled') {
      this.cookiesEnabled = !this.cookiesEnabled;
      needWebRefresh = true;
    } else if (key === 'popupEnabled') {
      this.popupEnabled = !this.popupEnabled;
      needWebRefresh = true;
    } else if (key === 'backNoReload') {
      this.backNoReload = !this.backNoReload;
      needWebRefresh = true;
    } else if (key === 'maliciousBlockEnabled') {
      this.maliciousBlockEnabled = !this.maliciousBlockEnabled;
    } else if (key === 'adblockEnabled') {
      this.toggleAdblock();
      return;
    } else if (key === 'exitClearEnabled') {
      this.exitClearEnabled = !this.exitClearEnabled;
    } else if (key === 'showRecent') {
      this.showRecent = !this.showRecent;
    } else if (key === 'showShortcutCards') {
      this.showShortcutCards = !this.showShortcutCards;
    } else if (key === 'showLogCard') {
      this.showLogCard = !this.showLogCard;
    } else if (key === 'saveHistory') {
      this.saveHistory = !this.saveHistory;
    } else if (key === 'fontFollowSystem') {
      this.fontFollowSystem = !this.fontFollowSystem;
    }
    this.persistState();
    if (needWebRefresh) {
      this.applyAllWebPreferences();
      if (this.page === 'web') {
        this.refreshActive();
      }
    }
  }

  private vibrateTap(duration: number = 30): void {
    hapticTap(this.hapticEnabled, duration);
  }

  private setSettingToggleValue(key: string, v: boolean): void {
    if (key === 'autoCollapse') {
      this.autoCollapse = v;
      if (!v) {
        this.dockCollapsed = false;
        this.topCollapsed = false;
        this.clearHideTimer();
      } else {
        this.scheduleAutoHide();
      }
    } else if (key === 'autoHideEnabled') {
      this.autoHideEnabled = v;
      if (!v) {
        this.clearHideTimer();
      } else if (this.autoCollapse) {
        this.scheduleAutoHide();
      }
    } else if (key === 'darkWeb') {
      this.darkWeb = v;
    } else if (key === 'exitClearEnabled') {
      this.exitClearEnabled = v;
    } else if (key === 'maliciousBlockEnabled') {
      this.maliciousBlockEnabled = v;
    } else if (key === 'showRecent') {
      this.showRecent = v;
    } else if (key === 'showShortcutCards') {
      this.showShortcutCards = v;
    } else if (key === 'showLogCard') {
      this.showLogCard = v;
    } else if (key === 'saveHistory') {
      this.saveHistory = v;
    } else if (key === 'hapticEnabled') {
      this.hapticEnabled = v;
      syncHapticEnabled(v);
    }
    this.vibrateTap(30);
    this.persistState();
  }

  private adblockRuleCount(): number {
    return this.adblockDomains.length + this.adblockSelectors.length + this.adblockPathRules.length + this.adblockCustomRules.length;
  }

  private exitClearSelectedCount(): number {
    let n: number = 0;
    if (this.exitClearCache) {
      n = n + 1;
    }
    if (this.exitClearCookies) {
      n = n + 1;
    }
    if (this.exitClearHistory) {
      n = n + 1;
    }
    if (this.exitClearDownloads) {
      n = n + 1;
    }
    return n;
  }

  private settingsSubpageTitle(kind: string): string {
    if (kind === 'wallpaper') {
      return '壁纸';
    }
    if (kind === 'startup') {
      return '启动时打开';
    }
    if (kind === 'addressDisplay') {
      return '地址栏显示内容';
    }
    if (kind === 'tabAutoClose') {
      return '自动关闭旧标签页';
    }
    if (kind === 'websitePrivacy') {
      return '网站设定与权限';
    }
    if (kind === 'bookmarkTransfer') {
      return '导入/导出书签';
    }
    if (kind === 'settingsTransfer') {
      return '导入/导出设置';
    }
    if (kind === 'exitClearItems') {
      return '退出清理项目';
    }
    if (kind === 'clearNow') {
      return '立即清理数据';
    }
    if (kind === 'maliciousGuard') {
      return '恶意网址管理';
    }
    if (kind === 'openSource') {
      return '开源项目说明';
    }
    if (kind === 'about') {
      return '关于 流璃浏览器';
    }
    return '设置';
  }

  private openSettingsSubpage(kind: string): void {
    this.cancelOverlayScrollRestore();
    this.captureCurrentScroll();
    if (kind === 'userScripts') {
      this.resetUserScriptEditor();
    }
    this.overlayReturn = 'settings';
    this.overlay = kind;
  }

  // ---------- 用户脚本（轻量版油猴脚本） ----------
  private refreshUserScriptInjection(): void {
    const start: ScriptItem[] = [];
    const end: ScriptItem[] = [];
    const sniffHook: ScriptItem = {
      script: buildSnifferHookScript(),
      scriptRules: ['*']
    };
    start.push(sniffHook);
    if (this.userScriptsEnabled) {
      for (let i = 0; i < this.userScripts.length; i++) {
        const item: UserScript = this.userScripts[i];
        if (!item.enabled || item.code.trim().length === 0) {
          continue;
        }
        const scriptItem: ScriptItem = {
          script: buildUserScriptWrapper(item),
          scriptRules: ['*']
        };
        if (item.runAt === USER_SCRIPT_RUN_START) {
          start.push(scriptItem);
        } else {
          end.push(scriptItem);
        }
      }
    }
    this.scriptStartItems = start;
    this.scriptEndItems = end;
  }

  private resetUserScriptEditor(): void {
    this.scriptEditorOpen = false;
    this.scriptEditId = '';
    this.scriptNameInput = '';
    this.scriptMatchesInput = '';
    this.scriptExcludesInput = '';
    this.scriptRunAtInput = USER_SCRIPT_RUN_END;
    this.scriptCodeInput = '';
  }

  private openNewUserScript(): void {
    this.resetUserScriptEditor();
    this.scriptEditorOpen = true;
  }

  private addBuiltinUserScript(key: string): void {
    const builtin: BuiltinUserScript | null = findBuiltinUserScript(key);
    if (builtin === null) {
      return;
    }
    const id: string = builtinUserScriptId(key);
    const next: UserScript[] = [];
    let existingIndex: number = -1;
    for (let i = 0; i < this.userScripts.length; i++) {
      if (this.userScripts[i].id === id) {
        existingIndex = i;
      }
      next.push(this.userScripts[i]);
    }
    if (existingIndex >= 0) {
      const old: UserScript = this.userScripts[existingIndex];
      if (old.version === builtin.version) {
        promptAction.showToast({ message: '内置脚本「' + builtin.name + '」已添加' });
        return;
      }
      const updated: UserScript = createUserScriptFromBuiltin(builtin);
      updated.enabled = old.enabled;
      next[existingIndex] = updated;
      this.userScripts = next;
      this.refreshUserScriptInjection();
      this.persistState();
      this.addLog('已更新内置脚本: ' + builtin.name);
      promptAction.showToast({ message: '已更新「' + builtin.name + '」，刷新网页后生效' });
      return;
    }
    const script: UserScript = createUserScriptFromBuiltin(builtin);
    next.push(script);
    this.userScripts = next;
    this.refreshUserScriptInjection();
    this.persistState();
    this.addLog('已添加内置脚本: ' + builtin.name);
    promptAction.showToast({ message: '已添加「' + builtin.name + '」，刷新网页后生效' });
  }

  private openEditUserScript(id: string): void {
    for (let i = 0; i < this.userScripts.length; i++) {
      const item: UserScript = this.userScripts[i];
      if (item.id === id) {
        this.scriptEditId = item.id;
        this.scriptNameInput = item.name;
        this.scriptMatchesInput = scriptRulesText(item.matches);
        this.scriptExcludesInput = scriptRulesText(item.excludes);
        this.scriptRunAtInput = item.runAt;
        this.scriptCodeInput = item.code;
        this.scriptEditorOpen = true;
        return;
      }
    }
  }

  private closeScriptEditor(): void {
    this.resetUserScriptEditor();
  }

  private toggleUserScriptsEnabled(): void {
    this.userScriptsEnabled = !this.userScriptsEnabled;
    this.refreshUserScriptInjection();
    this.persistState();
    promptAction.showToast({ message: this.userScriptsEnabled ? '已开启用户脚本，刷新网页后生效' : '已关闭用户脚本，刷新网页后生效' });
  }

  private toggleUserScript(id: string, enabled: boolean): void {
    const next: UserScript[] = [];
    for (let i = 0; i < this.userScripts.length; i++) {
      const item: UserScript = this.userScripts[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          name: item.name,
          namespace: item.namespace,
          description: item.description,
          version: item.version,
          matches: item.matches,
          includes: item.includes,
          excludes: item.excludes,
          runAt: item.runAt,
          enabled: enabled,
          code: item.code
        });
      } else {
        next.push(item);
      }
    }
    this.userScripts = next;
    this.refreshUserScriptInjection();
    this.persistState();
    promptAction.showToast({ message: enabled ? '脚本已启用，刷新网页后生效' : '脚本已关闭，刷新网页后生效' });
  }

  private saveUserScript(): void {
    const name: string = this.scriptNameInput.trim();
    if (name.length === 0) {
      promptAction.showToast({ message: '请输入脚本名称' });
      return;
    }
    const matches: string[] = normalizeScriptLines(this.scriptMatchesInput);
    if (matches.length === 0) {
      promptAction.showToast({ message: '请至少填写一条匹配网址' });
      return;
    }
    const code: string = this.scriptCodeInput.trim();
    if (code.length === 0) {
      promptAction.showToast({ message: '请输入脚本代码' });
      return;
    }
    const excludes: string[] = normalizeScriptLines(this.scriptExcludesInput);
    const runAt: string = this.scriptRunAtInput === USER_SCRIPT_RUN_START ? USER_SCRIPT_RUN_START : USER_SCRIPT_RUN_END;
    let savedId: string = this.scriptEditId;
    let found: boolean = false;
    const next: UserScript[] = [];
    for (let i = 0; i < this.userScripts.length; i++) {
      const item: UserScript = this.userScripts[i];
      if (item.id === savedId && savedId.length > 0) {
        found = true;
        next.push({
          id: item.id,
          name: name,
          namespace: item.namespace,
          description: item.description,
          version: item.version,
          matches: matches,
          includes: [],
          excludes: excludes,
          runAt: runAt,
          enabled: item.enabled,
          code: code
        });
      } else {
        next.push(item);
      }
    }
    if (!found) {
      savedId = newUserScriptId();
      next.push({
        id: savedId,
        name: name,
        namespace: '',
        description: '',
        version: '1.0.0',
        matches: matches,
        includes: [],
        excludes: excludes,
        runAt: runAt,
        enabled: true,
        code: code
      });
    }
    this.userScripts = next;
    this.resetUserScriptEditor();
    this.refreshUserScriptInjection();
    this.persistState();
    this.addLog('已保存脚本: ' + name);
    promptAction.showToast({ message: '脚本已保存，刷新网页后生效' });
  }

  private confirmDeleteUserScript(id: string): void {
    let targetName: string = '';
    for (let i = 0; i < this.userScripts.length; i++) {
      if (this.userScripts[i].id === id) {
        targetName = this.userScripts[i].name;
        break;
      }
    }
    if (targetName.length === 0) {
      return;
    }
    promptAction.showDialog({
      title: '删除脚本',
      message: '确定删除“' + targetName + '”吗？删除后无法恢复。',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '删除', color: AppColors.WARNING }
      ]
    }).then((res: promptAction.showDialogSuccessResponse) => {
      if (res.index === 1) {
        this.deleteUserScript(id);
      }
    }).catch((err: BusinessError) => {
    });
  }

  private deleteUserScript(id: string): void {
    const next: UserScript[] = [];
    let removedName: string = '';
    for (let i = 0; i < this.userScripts.length; i++) {
      if (this.userScripts[i].id === id) {
        removedName = this.userScripts[i].name;
      } else {
        next.push(this.userScripts[i]);
      }
    }
    if (removedName.length === 0) {
      return;
    }
    this.userScripts = next;
    if (this.scriptEditId === id) {
      this.resetUserScriptEditor();
    }
    this.refreshUserScriptInjection();
    this.persistState();
    this.addLog('已删除脚本: ' + removedName);
    promptAction.showToast({ message: '已删除脚本' });
  }

  private importUserScript(): void {
    try {
      const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
      options.maxSelectNumber = 1;
      options.fileSuffixFilters = ['油猴脚本|.js', '文本文件|.txt'];
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      documentPicker.select(options).then((result: Array<string>) => {
        if (result.length === 0) {
          return;
        }
        try {
          const path: string = new fileUri.FileUri(result[0]).path;
          const text: string = fileIo.readTextSync(path);
          this.applyImportedUserScript(text);
        } catch (e) {
          this.addLog('脚本导入读取失败');
          promptAction.showToast({ message: '导入失败，请检查文件' });
        }
      }).catch((err: BusinessError) => {
        this.addLog('脚本导入取消或失败');
      });
    } catch (e) {
      promptAction.showToast({ message: '导入失败，请重试' });
    }
  }

  private applyImportedUserScript(text: string): void {
    const parsed: ParsedUserScript | null = parseUserScriptSource(text);
    if (parsed === null) {
      this.addLog('脚本导入失败：元数据不完整');
      promptAction.showToast({ message: '脚本格式不正确：需要 @name、@match/@include 和脚本代码' });
      return;
    }
    const matches: string[] = [];
    for (let i = 0; i < parsed.matches.length; i++) {
      matches.push(parsed.matches[i]);
    }
    for (let i = 0; i < parsed.includes.length; i++) {
      if (matches.indexOf(parsed.includes[i]) < 0) {
        matches.push(parsed.includes[i]);
      }
    }
    const runAt: string = parsed.runAt === USER_SCRIPT_RUN_START ? USER_SCRIPT_RUN_START : USER_SCRIPT_RUN_END;
    let replaced: boolean = false;
    let replacedId: string = '';
    const next: UserScript[] = [];
    for (let i = 0; i < this.userScripts.length; i++) {
      const item: UserScript = this.userScripts[i];
      if (item.name === parsed.name && item.namespace === parsed.namespace) {
        replaced = true;
        replacedId = item.id;
        next.push({
          id: item.id,
          name: parsed.name,
          namespace: parsed.namespace,
          description: parsed.description,
          version: parsed.version,
          matches: matches,
          includes: [],
          excludes: parsed.excludes,
          runAt: runAt,
          enabled: item.enabled,
          code: parsed.code
        });
      } else {
        next.push(item);
      }
    }
    if (!replaced) {
      replacedId = newUserScriptId();
      next.push({
        id: replacedId,
        name: parsed.name,
        namespace: parsed.namespace,
        description: parsed.description,
        version: parsed.version,
        matches: matches,
        includes: [],
        excludes: parsed.excludes,
        runAt: runAt,
        enabled: true,
        code: parsed.code
      });
    }
    this.userScripts = next;
    this.refreshUserScriptInjection();
    this.persistState();
    this.addLog((replaced ? '已更新脚本: ' : '已导入脚本: ') + parsed.name);
    promptAction.showToast({ message: (replaced ? '已更新脚本，刷新网页后生效' : '已导入脚本，刷新网页后生效') });
  }







  @Builder
  FullBrowserUI() {
    Stack() {
      // 壁纸层：供玻璃透出颜色
      WallpaperLayer({
        wallpaperMode: this.wallpaperMode,
        wallpaperPath: this.wallpaperPath
      })

      // 状态栏区域：与网页顶部背景自适应黑白衔接，避免割裂；网页内容紧贴状态栏下方开始
      if (this.page === 'web' && !this.isFullOverlay()) {
        Column() {
        }
        .width('100%')
        .height(this.statusBarHeight)
        .backgroundColor(this.webHeaderDark() ? AppColors.BLACK_SOFT : AppColors.WHITE)
        .position({ x: 0, y: 0 })
        .hitTestBehavior(HitTestMode.None)
        .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
      }

      this.WebPages()

      // 网页页左右边缘滑动：右滑后退、左滑前进
      if (this.page === 'web' && !this.isFullOverlay()) {
        Stack({ alignContent: Alignment.Start }) {
          Column() {
          }
          .width(18)
          .height('100%')
          .gesture(
            PanGesture({ direction: PanDirection.Horizontal, distance: 20 })
              .onActionEnd((event: GestureEvent) => {
                if (event.offsetX > 60) {
                  this.goBack();
                }
              })
          )
        }
        .width('100%')
        .height('100%')
        .hitTestBehavior(HitTestMode.Transparent)

        Stack({ alignContent: Alignment.End }) {
          Column() {
          }
          .width(18)
          .height('100%')
          .gesture(
            PanGesture({ direction: PanDirection.Horizontal, distance: 20 })
              .onActionEnd((event: GestureEvent) => {
                if (event.offsetX < -60) {
                  this.goForward();
                }
              })
          )
        }
        .width('100%')
        .height('100%')
        .hitTestBehavior(HitTestMode.Transparent)
      }

      if (this.page === 'start') {
        StartPageContent({
          greeting: this.greeting,
          nowClock: this.nowClock,
          chromeText: this.chromeText(),
          bookmarks: this.bookmarks,
          history: this.history,
          showRecent: this.showRecent,
          showShortcutCards: this.showShortcutCards,
          showLogCard: this.showLogCard,
          logs: this.logs,
          downloadSummary: this.downloadCardSummary(),
          hidden: this.isFullOverlay(),
          compact: this.compactWindow,
          startScrollY: $startScrollY,
          startContentHeight: $startContentHeight,
          startViewportHeight: $startViewportHeight,
          scroller: this.startScroller,
          onOpenUrl: (url: string) => { this.openUrl(url); },
          onOpenBookmarks: () => {
            this.bookmarkQuery = '';
            this.overlay = 'bookmarks';
          },
          onOpenHistory: () => { this.overlay = 'history'; },
          onOpenDownloads: () => { this.overlay = 'downloads'; },
          onOpenLogs: () => {
            this.captureCurrentScroll();
            this.overlayReturn = '';
            this.overlay = 'logs';
          },
          onEditBookmark: (f: FavItem) => { this.openBookmarkEditor(f, true); },
          onScrollY: (y: number) => { this.handleScroll(y); }
        })
      }

      if (this.page === 'web' && this.loadError.length > 0) {
        ErrorPage({
          message: this.loadError,
          hidden: this.isFullOverlay(),
          onRetry: () => { this.retryActive(); }
        })
      }

      // 顶栏（全高标题栏区域内，系统材质生效）；全屏浮层打开时隐藏，避免透出按钮残影
      if (!this.isFullOverlay()) {
        Column() {
          if (this.showFindBar && this.page === 'web') {
            Column() {
              FindBar({
                query: this.findQuery,
                status: this.findStatus,
                onQueryChange: (v: string) => {
                  this.findQuery = v;
                  this.runFind(v);
                },
                onStep: (delta: number) => { this.stepFind(delta); },
                onClose: () => { this.closeFindBar(); }
              })
            }
            .width('100%')
            .height('100%')
            .padding({ left: 14, right: 14, top: 54 })
            .justifyContent(FlexAlign.Start)
            .transition(TransitionEffect.OPACITY.animation({ duration: 160, curve: Curve.EaseOut }))
          }

          TopBarView({
            headerDark: this.webHeaderDark(),
            collapsed: this.topCollapsed,
            isStartPage: this.page === 'start',
            incognitoMode: this.activeIncognito,
            onMenu: () => { this.overlay = 'settings'; },
            onTools: () => {
              if (this.page === 'web') {
                this.overlay = 'tools';
              } else {
                promptAction.showToast({ message: '打开网页后可调整页面' });
              }
            },
            onRefresh: () => {
              if (this.page === 'web') {
                this.refreshActive();
              }
            },
            onToggleIncognito: () => {
              this.toggleIncognitoMode();
            }
          })
        }
        .width('100%')
        .padding({ left: this.compactWindow ? 10 : 14, right: this.compactWindow ? 10 : 14, top: this.compactWindow ? 34 : 44 })
        .position({ x: 0, y: 0 })
        .translate({ y: this.topCollapsed ? -14 : 0 })
        .opacity(this.topCollapsed ? 0 : 1)
        .animation({ duration: 420, curve: Curve.EaseInOut })
        // 顶部外层仅定位，不拦截触摸；空白区域与 padding 全部透传给网页，按钮由 TopBarView 内部自行拦截
        .hitTestBehavior(HitTestMode.None)
        .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))

        // 底部单胶囊：向下滚动收起，向上滚动展开；键盘弹出时保持原位置不被顶起
        Column() {
          this.BottomDock()
        }
        .width('100%')
        .height('100%')
        .padding({ left: this.compactWindow ? 10 : 14, right: this.compactWindow ? 10 : 14, bottom: this.compactWindow ? 20 : 28 })
        .justifyContent(FlexAlign.End)
        .translate({ y: this.dockCollapsed ? 96 : 0 })
        .opacity(this.dockCollapsed ? 0 : 1)
        .animation({ duration: 460, curve: Curve.EaseInOut })
        .hitTestBehavior(HitTestMode.None)
        .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
      }

      if (this.overlay === 'history') {
        HistoryOverlay({
          history: this.history,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.overlay = ''; },
          onClear: () => { this.confirmClearHistory(); },
          onOpen: (url: string) => {
            this.overlay = '';
            this.openUrl(url);
          },
          onRemove: (idx: number) => { this.removeHistoryAt(idx); },
          onClearSite: (h: HistoryItem) => { this.confirmClearHistorySite(h); }
        })
      } else if (this.overlay === 'bookmarks') {
        BookmarksOverlay({
          bookmarks: this.filteredBookmarks(),
          query: this.bookmarkQuery,
          canCollectCurrent: this.page === 'web' && this.url.length > 0 && !this.activeTabInfo().incognito,
          canRefresh: this.page === 'web',
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.overlay = ''; },
          onRefresh: () => {
            if (this.page === 'web') {
              this.refreshActive();
            }
          },
          onQueryChange: (v: string) => { this.bookmarkQuery = v; },
          onAddCurrent: () => { this.addBookmark(); },
          onSort: () => { this.sortBookmarksByName(); },
          onNewBookmark: () => { this.openNewBookmarkEditor(); },
          onOpen: (url: string) => {
            this.overlay = '';
            this.openUrl(url);
          },
          onEdit: (f: FavItem) => { this.openBookmarkEditor(f); }
        })
      } else if (this.overlay === 'downloads') {
        DownloadsOverlay({
          downloads: this.downloads,
          filter: this.downloadFilter,
          saveMode: this.downloadSaveMode,
          saveSummary: this.downloadSaveSummary(),
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onClearFinished: () => { this.clearFinishedDownloads(); },
          onModeAsk: () => {
            this.downloadSaveMode = 'ask';
            this.downloadAskPath = true;
            this.persistState();
          },
          onChooseFolder: () => { this.chooseDownloadFolder(); },
          onModeApp: () => {
            this.downloadSaveMode = 'app';
            this.downloadAskPath = false;
            this.persistState();
            promptAction.showToast({ message: '后续下载将保存到应用目录（文件管理中不可见）' });
          },
          onFilterChange: (kind: string) => { this.downloadFilter = kind; },
          onPause: (id: string) => { this.pauseDownload(id); },
          onResume: (id: string) => { this.resumeDownload(id); },
          onCancel: (id: string) => { this.cancelDownload(id); },
          onOpenFile: (d: DownloadItem) => { this.openDownloadFile(d); },
          onRetry: (d: DownloadItem) => { this.retryDownload(d); },
          onRemove: (id: string) => { this.removeDownload(id); },
          onDeleteFile: (d: DownloadItem) => { this.confirmDeleteDownloadFile(d); }
        })
      } else if (this.overlay === 'logs') {
        LogsOverlay({
          logs: this.logs,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onCopy: () => { this.copyLogs(); },
          onExport: () => { this.exportLogs(); }
        })
      } else if (this.overlay === 'userScripts') {
        UserScriptsOverlay({
          enabledKind: this.userScriptsEnabled,
          scripts: this.userScripts,
          editorOpen: this.scriptEditorOpen,
          editId: this.scriptEditId,
          nameInput: this.scriptNameInput,
          matchesInput: this.scriptMatchesInput,
          excludesInput: this.scriptExcludesInput,
          runAtInput: this.scriptRunAtInput,
          codeInput: this.scriptCodeInput,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onToggleEnabled: () => { this.toggleUserScriptsEnabled(); },
          onImport: () => { this.importUserScript(); },
          onNewScript: () => { this.openNewUserScript(); },
          onAddBuiltin: (key: string) => { this.addBuiltinUserScript(key); },
          onEditScript: (id: string) => { this.openEditUserScript(id); },
          onDeleteScript: (id: string) => { this.confirmDeleteUserScript(id); },
          onToggleScript: (id: string, enabled: boolean) => { this.toggleUserScript(id, enabled); },
          onEditorBack: () => { this.closeScriptEditor(); },
          onNameChange: (v: string) => { this.scriptNameInput = v; },
          onMatchesChange: (v: string) => { this.scriptMatchesInput = v; },
          onExcludesChange: (v: string) => { this.scriptExcludesInput = v; },
          onRunAtChange: (v: string) => { this.scriptRunAtInput = v; },
          onCodeChange: (v: string) => { this.scriptCodeInput = v; },
          onSaveScript: () => { this.saveUserScript(); }
        })
      } else if (this.overlay === 'resources') {
        ResourceSnifferOverlay({
          resources: this.sniffedResources,
          scanning: this.snifferScanning,
          hostLabel: this.page === 'web' ? hostOf(this.url) : '',
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onRescan: () => { this.refreshSniffFromPage(); },
          onCopyDiagnostics: () => { this.copySniffDiagnostics(); },
          onClear: () => { this.clearSniffedForActiveTab(); },
          onCopy: (url: string) => { this.copyTextValue(url, '资源链接已复制'); },
          onOpen: (url: string, ext: string) => {
            if (ext === 'm3u8' || this.isHlsResourceUrl(url, '')) {
              this.openStreamPlayer(url, 'index.m3u8');
              return;
            }
            this.closeOverlay();
            this.openLinkInNewTab(url, true);
          },
          onDownload: (name: string, url: string) => { this.downloadSniffedResource(name, url); }
        })
      } else if (this.overlay === 'streamPlay') {
        StreamPlayerOverlay({
          url: this.playerUrl,
          title: this.playerTitle,
          host: this.playerHost,
          bottomInset: this.bottomInset,
          onClose: () => { this.closeOverlay(); },
          onDownload: () => { this.startHlsDownload(this.playerTitle, this.playerUrl); }
        })
      } else if (this.overlay === 'settings') {
        Stack() {
          SettingsOverlay({
            query: this.settingsQuery,
            results: this.filteredSettingsEntries(),
            initialScrollY: this.settingsScrollY,
            bottomInset: this.bottomInset,
            chromeText: this.chromeText(),
            chromeMuted: this.chromeMuted(),
            chromeSoft: this.chromeSoft(),
            autoCollapse: this.autoCollapse,
            autoHideEnabled: this.autoHideEnabled,
            hideDelaySec: this.hideDelaySec,
            showRecent: this.showRecent,
            showShortcutCards: this.showShortcutCards,
            showLogCard: this.showLogCard,
            searchEngine: this.searchEngine,
            searchEngineName: this.searchEngineName(),
            darkWeb: this.darkWeb,
            fontFollowSystem: this.fontFollowSystem,
            fontZoomText: this.effectiveFontZoom().toString() + '%',
            saveHistory: this.saveHistory,
            sitePermissionHostCount: this.sitePermissionHostCount(),
            adblockRuleCount: this.adblockRuleCount(),
            userScriptCount: this.userScripts.length,
            userScriptsEnabled: this.userScriptsEnabled,
            bookmarkCount: this.bookmarks.length,
            downloadCount: this.downloads.length,
            downloadModeText: this.downloadModeText(),
            exitClearEnabled: this.exitClearEnabled,
            exitClearSelectedCount: this.exitClearSelectedCount(),
            logsCount: this.logs.length,
            toolbarVisibleCount: this.visibleToolbarItems().length,
            wallpaperLabel: this.wallpaperLabel(),
            startupModeLabel: this.startupModeLabel(),
            addressDisplayLabel: this.addressDisplayLabel(),
            tabAutoCloseLabel: this.tabAutoCloseLabel(),
            particleCount: this.particleCount,
            particleStrength: this.particleStrength,
            hapticEnabled: this.hapticEnabled,
            onClose: () => {
              this.cancelOverlayScrollRestore();
              this.settingsScrollY = 0;
              this.settingsQuery = '';
              this.overlay = '';
            },
            onQueryChange: (v: string) => { this.settingsQuery = v; },
            onApplySearch: (e: SettingSearchEntry) => { this.applySettingSearchEntry(e); },
            maliciousBlockEnabled: this.maliciousBlockEnabled,
            maliciousBlockedCount: this.maliciousBlockedCount,
            maliciousWhitelistCount: this.maliciousWhitelist.length,
            onToggle: (key: string, v: boolean) => { this.setSettingToggleValue(key, v); },
            onSetDelay: (sec: number) => {
              this.hideDelaySec = sec;
              this.persistState();
              this.scheduleAutoHide();
            },
            onSetEngine: (key: string) => {
              this.searchEngine = key;
              this.persistState();
            },
            onParticleCountChange: (v: number) => {
              this.particleCount = Math.max(8, Math.min(60, Math.round(v)));
              this.persistState();
            },
            onParticleStrengthChange: (v: number) => {
              this.particleStrength = Math.max(20, Math.min(220, Math.round(v)));
              this.persistState();
            },
            onOpenOnboarding: () => { this.reopenOnboarding(); },
          onOpenSubpage: (kind: string) => { this.openSettingsSubpage(kind); },
            onScrollY: (y: number) => { this.settingsScrollY = y; }
          })
        }
      } else if (this.overlay === 'maliciousGuard' || this.overlay === 'wallpaper' || this.overlay === 'startup' || this.overlay === 'addressDisplay' || this.overlay === 'tabAutoClose' ||
        this.overlay === 'websitePrivacy' || this.overlay === 'bookmarkTransfer' ||
        this.overlay === 'settingsTransfer' || this.overlay === 'exitClearItems' || this.overlay === 'clearNow' ||
        this.overlay === 'openSource' || this.overlay === 'about') {
        SettingsSubpageOverlay({
          kind: this.overlay,
          title: this.settingsSubpageTitle(this.overlay),
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          appIconStyle: this.appIconStyle,
          onSetAppIcon: (style: string) => { this.setAppIconStyle(style); },
          wallpaperMode: this.wallpaperMode,
          wallpaperLabel: this.wallpaperLabel(),
          startupMode: this.startupMode,
          startupUrl: this.startupUrl,
          addressBarDisplay: this.addressBarDisplay,
          tabAutoCloseDays: this.tabAutoCloseDays,
          maliciousBlockedCount: this.maliciousBlockedCount,
          maliciousWhitelist: this.maliciousWhitelist,
          maliciousBlockRecords: this.maliciousBlockRecords,
          onMaliciousWhitelistInput: (v: string) => { this.maliciousWhitelistInput = v; },
          onAddMaliciousWhitelist: () => { this.addMaliciousWhitelist(this.maliciousWhitelistInput); },
          onRemoveMaliciousWhitelist: (host: string) => { this.removeMaliciousWhitelist(host); },
          onClearMaliciousRecords: () => { this.clearMaliciousRecords(); },
          maliciousWhitelistInput: this.maliciousWhitelistInput,
          sitePermissionHostCount: this.sitePermissionHostCount(),
          bookmarkCount: this.bookmarks.length,
          tabCount: this.tabInfos.length,
          historyCount: this.history.length,
          downloadCount: this.downloads.length,
          clearedDownloadCount: this.clearedDownloadCount(),
          exitClearCache: this.exitClearCache,
          exitClearCookies: this.exitClearCookies,
          exitClearHistory: this.exitClearHistory,
          exitClearDownloads: this.exitClearDownloads,
          onClose: () => { this.closeOverlay(); },
          onSetWallpaper: (mode: string) => { this.setWallpaperMode(mode); },
          onPickCustomWallpaper: () => { this.pickCustomWallpaper(); },
          onSetStartupMode: (mode: string) => { this.setStartupMode(mode); },
          onStartupUrlChange: (v: string) => {
            this.startupUrl = v;
            this.persistState();
          },
          onSetAddressDisplay: (v: string) => {
            this.addressBarDisplay = v;
            this.persistState();
          },
          onSetTabAutoCloseDays: (days: number) => { this.setTabAutoCloseDays(days); },
          onOpenWebSettings: () => {
            this.captureCurrentScroll();
            this.overlayReturn = 'websitePrivacy';
            this.overlay = 'webSettings';
          },
          onOpenSitePermissions: () => {
            this.captureCurrentScroll();
            this.overlayReturn = 'websitePrivacy';
            this.overlay = 'sitePermissions';
          },
          onExportBookmarks: () => { this.exportBookmarks(); },
          onImportBookmarks: () => { this.importBookmarks(); },
          onExportSettingsBackup: () => { this.exportSettingsBackup(); },
          onImportSettingsBackup: () => { this.importSettingsBackup(); },
          onExitClearChange: (key: string, v: boolean) => {
            if (key === 'cache') {
              this.exitClearCache = v;
            } else if (key === 'cookies') {
              this.exitClearCookies = v;
            } else if (key === 'history') {
              this.exitClearHistory = v;
            } else if (key === 'downloads') {
              this.exitClearDownloads = v;
            }
            this.persistState();
          },
          onConfirmClear: (kind: string) => { this.confirmClearKind(kind); }
        })
      } else if (this.overlay === 'webSettings') {
        Stack() {
          WebsiteSettingsOverlay({
            siteOverrideCount: this.siteOverrideList().length,
            fontZoomText: this.effectiveFontZoom().toString() + '%',
            uaText: this.webUaLabel(),
            desktopText: this.desktopMode ? '打开' : '关闭',
            imagesText: this.imagesAllowed ? '允许' : '禁止',
            jsText: this.javaScriptEnabled ? '允许' : '禁止',
            cookiesText: this.cookiesEnabled ? '允许' : '禁止',
            popupsText: this.popupEnabled ? '允许' : '禁止',
            backText: this.backNoReload ? '打开' : '关闭',
            redirectText: this.blockAutoRedirect ? '打开' : '关闭',
            initialScrollY: this.webSettingsScrollY,
            bottomInset: this.bottomInset,
            chromeText: this.chromeText(),
            chromeMuted: this.chromeMuted(),
            onClose: () => { this.closeOverlay(); },
            onOpenAllSites: () => {
              this.captureCurrentScroll();
              this.siteOverridesParent = 'webSettings';
              this.overlayReturn = 'webSettings';
              this.overlay = 'siteOverrides';
            },
            onFontSize: () => {
              this.captureCurrentScroll();
              this.overlayReturn = 'webSettings';
              this.overlay = 'fontSize';
            },
            onOpenWebOption: (kind: string) => { this.openWebOption(kind); },
            onScrollY: (y: number) => { this.webSettingsScrollY = y; }
          })
          if (this.webOptionKind.length > 0) {
            OptionSheet({
              title: this.webOptionTitle(),
              options: this.webOptionValues(),
              current: this.webOptionCurrent(),
              bottomInset: this.bottomInset,
              onPick: (label: string) => { this.chooseWebOption(label); },
              onDismiss: () => { this.webOptionKind = ''; }
            })
          }
        }
      } else if (this.overlay === 'siteOverrides') {
        SiteOverridesOverlay({
          overrides: this.siteOverrideList(),
          filtered: this.filteredSiteOverrideList(),
          query: this.siteOverrideQuery,
          currentHost: this.siteHost(),
          initialScrollY: this.siteOverridesScrollY,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onAddCurrent: () => { this.addCurrentSiteOverride(); },
          onQueryChange: (v: string) => { this.siteOverrideQuery = v; },
          onOpen: (host: string) => {
            this.siteDetailHost = host;
            this.captureCurrentScroll();
            this.overlayReturn = 'siteOverrides';
            this.overlay = 'siteDetail';
          },
          onClearAll: () => { this.confirmClearAllSiteOverrides(); },
          onScrollY: (y: number) => { this.siteOverridesScrollY = y; }
        })
      } else if (this.overlay === 'siteDetail') {
        Stack() {
          SiteDetailOverlay({
            host: this.siteDetailHost,
            fontText: siteOptionCurrentText('font', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            uaText: siteOptionCurrentText('ua', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            desktopText: siteOptionCurrentText('desktop', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            jsText: siteOptionCurrentText('js', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            cookiesText: siteOptionCurrentText('cookies', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            popupsText: siteOptionCurrentText('popups', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            backText: siteOptionCurrentText('back', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            imagesText: siteOptionCurrentText('images', findSiteOverride(this.siteOverrides, this.siteDetailHost)),
            bottomInset: this.bottomInset,
            chromeText: this.chromeText(),
            onClose: () => { this.closeOverlay(); },
            onPick: (kind: string) => { this.siteOptionKind = kind; },
            onReset: () => { this.confirmDeleteSiteOverride(this.siteDetailHost); }
          })
          if (this.siteOptionKind.length > 0) {
            OptionSheet({
              title: this.siteOptionTitle(),
              options: this.siteOptionValues(),
              current: this.siteOptionCurrent(),
              bottomInset: this.bottomInset,
              onPick: (label: string) => { this.chooseSiteOption(label); },
              onDismiss: () => { this.siteOptionKind = ''; }
            })
          }
        }
      } else if (this.overlay === 'toolbarCustomize') {
        ToolbarCustomizeOverlay({
          visibleItems: this.visibleToolbarItems(),
          toolbarOrder: this.toolbarOrder,
          toolbarHidden: this.toolbarHidden,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onReset: () => { this.resetToolbarDefaults(); },
          particleCount: this.particleCount,
          particleStrength: this.particleStrength,
          onMove: (key: string, delta: number) => { this.moveToolbarItem(key, delta); },
          onReorder: (from: number, to: number) => { this.moveToolbarItemTo(from, to); },
          onSetHidden: (key: string, hidden: boolean) => { this.setToolbarHidden(key, hidden); },
          onParticleCountChange: (v: number) => {
            this.particleCount = Math.max(8, Math.min(60, Math.round(v)));
            this.persistState();
          },
          onParticleStrengthChange: (v: number) => {
            this.particleStrength = Math.max(20, Math.min(220, Math.round(v)));
            this.persistState();
          },
          onHaptic: () => { this.vibrateTap(30); }
        })
      } else if (this.overlay === 'sitePermissions') {
        SitePermissionsOverlay({
          permissions: this.sitePermissions,
          query: this.permissionQuery,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onClearAll: () => { this.confirmClearSitePermissions(); },
          onQueryChange: (v: string) => { this.permissionQuery = v; },
          onToggle: (host: string, resource: string, decision: string) => {
            this.saveSitePermission(host, resource, decision);
          },
          onRemove: (host: string, resource: string) => {
            this.removeSitePermission(host, resource);
          }
        })
      } else if (this.overlay === 'adblock') {
        AdblockOverlay({
          enabled: this.adblockEnabled,
          autoLabel: this.adblockAutoLabel(),
          updatedAt: this.adblockUpdatedAt,
          subs: this.adblockSubs,
          showSubForm: this.adblockShowSubForm,
          subTitleInput: this.adblockSubTitleInput,
          subUrlInput: this.adblockSubUrlInput,
          updating: this.adblockUpdating,
          subStatus: this.adblockSubStatus,
          ruleInput: this.adblockRuleInput,
          customRules: this.adblockCustomRules,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => { this.closeOverlay(); },
          onToggle: () => { this.toggleAdblock(); },
          onSetAuto: (label: string) => { this.setAdblockAutoUpdate(label); },
          onToggleSubForm: () => { this.adblockShowSubForm = !this.adblockShowSubForm; },
          onSubTitleChange: (v: string) => { this.adblockSubTitleInput = v; },
          onSubUrlChange: (v: string) => { this.adblockSubUrlInput = v; },
          onAddSub: () => { this.addAdblockSub(); },
          onRemoveSub: (url: string) => { this.removeAdblockSub(url); },
          onRefreshRules: () => { this.refreshAdblockRules(); },
          onRuleInputChange: (v: string) => { this.adblockRuleInput = v; },
          onAddRule: () => { this.addCustomAdRule(); },
          onToggleRule: (idx: number) => { this.toggleCustomAdRule(idx); },
          onRemoveRule: (idx: number) => { this.removeCustomAdRule(idx); }
        })
      } else if (this.overlay === 'fontSize') {
        FontSizeOverlay({
          fontFollowSystem: this.fontFollowSystem,
          zoomValue: this.fontFollowSystem ? this.systemFontZoom() : Math.round(this.fontZoom),
          exceptions: this.fontZoomExceptions,
          exceptionInput: this.fontExceptionInput,
          showExceptionInput: this.showFontExceptionInput,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeMuted: this.chromeMuted(),
          onClose: () => { this.closeOverlay(); },
          onToggleFollow: (on: boolean) => {
            this.fontFollowSystem = on;
            this.persistState();
          },
          onZoomChange: (value: number, save: boolean) => {
            this.fontZoom = value;
            if (save) {
              this.persistState();
            }
          },
          onToggleExceptionInput: () => {
            this.showFontExceptionInput = !this.showFontExceptionInput;
          },
          onExceptionInputChange: (v: string) => { this.fontExceptionInput = v; },
          onAddException: () => { this.addFontException(); },
          onRemoveException: (host: string) => {
            const next: string[] = [];
            for (let i = 0; i < this.fontZoomExceptions.length; i++) {
              if (this.fontZoomExceptions[i] !== host) {
                next.push(this.fontZoomExceptions[i]);
              }
            }
            this.fontZoomExceptions = next;
            this.persistState();
          }
        })
      } else if (this.overlay === 'contextMenu') {
        ContextMenuOverlay({
          kind: this.ctxMenuKind,
          link: this.ctxMenuLink,
          image: this.ctxMenuImage,
          text: this.ctxMenuText,
          bottomInset: this.bottomInset,
          onClose: () => { this.closeContextMenu(); },
          onOpenLink: (url: string, activate: boolean) => { this.openLinkInNewTab(url, activate); },
          onCopyLink: (url: string) => {
            this.closeContextMenu();
            this.copyTextValue(url, '链接已复制');
          },
          onSaveImage: () => {
            this.saveContextImage();
            this.closeContextMenu();
          },
          onCopyImage: (url: string) => {
            this.closeContextMenu();
            this.copyTextValue(url, '图片地址已复制');
          },
          onCopyText: (text: string) => {
            this.closeContextMenu();
            this.copyTextValue(text, '文字已复制');
          }
        })
      } else if (this.overlay === 'tools') {
        ToolsOverlay({
          readingMode: this.readingMode,
          readingStyleLabel: this.readingStyleLabelOf(this.readingStyle),
          translateTargetLabel: this.translateTargetLabelOf(this.translateTarget),
          translated: this.pageTranslated,
          uaLabel: this.page === 'web' ? this.effectiveUaLabelFor(this.siteHost()) : this.webUaLabel(),
          resourceCount: this.sniffedResources.length,
          bottomInset: this.bottomInset,
          onClose: () => { this.closeOverlay(); },
          onResources: () => {
            this.closeOverlay();
            this.openResourceSniffer();
          },
          onPickAd: () => {
            this.closeOverlay();
            this.startAdPick();
          },
          onFind: () => { this.openFindBar(); },
          onZoomIn: () => { this.zoomWebPage(true); },
          onZoomOut: () => { this.zoomWebPage(false); },
          onToggleReading: (on: boolean) => { this.setReadingMode(on); },
          onTop: () => {
            this.scrollActiveToTop();
            this.closeOverlay();
          },
          onTranslate: () => { this.translateCurrentPage(); },
          onPickReadingStyle: (key: string) => { this.setReadingStyle(key); },
          onPickTranslateTarget: (key: string) => { this.setTranslateTarget(key); },
          onSaveHtml: () => { this.saveCurrentPageHtml(); },
          onSaveScreenshot: () => { this.saveCurrentPageScreenshot(); },
          onChooseUa: (label: string) => { this.chooseToolsUa(label); }
        })
      } else if (this.overlay === 'share') {
        ShareOverlay({
          bottomInset: this.bottomInset,
          onCopyLink: () => {
            if (this.copyLink()) {
              this.overlay = '';
            }
          },
          onAddBookmark: () => {
            this.addBookmark();
            this.overlay = '';
          },
          onCancel: () => { this.overlay = ''; }
        })
      } else if (this.overlay === 'address') {
        AddressOverlay({
          draftUrl: this.draftUrl,
          searchSuggestions: this.searchSuggestions,
          historySuggestions: this.addressSuggestions(),
          panelHeight: this.addressPanelHeight(),
          keyboardHeight: this.keyboardHeight,
          bottomInset: this.bottomInset,
          directSearchQuery: this.addressDirectQuery(),
          onInputChange: (v: string) => {
            this.draftUrl = v;
            this.draftUrlInput = v;
            this.scheduleSearchSuggestions(v);
          },
          onSubmit: () => { this.submitAddress(); },
          onClear: () => { this.clearAddressInput(); },
          onPickSuggestion: (sug: string) => { this.pickSearchSuggestion(sug); },
          onPickHistory: (url: string) => { this.pickAddressSuggestion(url); },
          onRemoveHistory: (h: HistoryItem) => { this.removeAddressHistory(h); },
          onClearHistory: () => { this.confirmClearHistory(); },
          onDirectSearch: () => { this.pickSearchSuggestion(this.draftUrl.trim()); },
          onCancel: () => {
            this.resetAddressSuggestions();
            this.overlay = '';
          },
          onDismissKeyboard: () => { this.dismissKeyboard(); }
        })
      } else if (this.overlay === 'tabs') {
        TabsOverlay({
          tabs: this.tabInfos,
          activeTabId: this.activeTabId,
          query: this.tabQuery,
          viewMode: this.tabViewMode,
          snapshotTick: this.tabSnapshotTick,
          menuTabId: this.tabMenuId,
          snapshots: this.tabSnapshots,
          bottomInset: this.bottomInset,
          chromeText: this.chromeText(),
          chromeSoft: this.chromeSoft(),
          onClose: () => {
            this.overlay = '';
            this.tabQuery = '';
            this.tabMenuId = 0;
          },
          onIncognitoTab: () => { this.newIncognitoTab(); },
          onNewTab: () => { this.newTab(); },
          onQueryChange: (v: string) => { this.tabQuery = v; },
          onViewModeChange: (mode: string) => { this.setTabViewMode(mode); },
          onSwitch: (id: number) => { this.switchTab(id); },
          onCloseTab: (id: number) => { this.closeTab(id); },
          onMove: (id: number, delta: number) => { this.moveTab(id, delta); },
          onCloseDuplicates: () => { this.confirmCloseDuplicateTabs(); },
          onCloseAll: () => { this.confirmCloseAllTabs(); },
          onMenuChange: (id: number) => { this.tabMenuId = id; }
        })
      } else if (this.overlay === 'bookmarkEdit') {
        BookmarkEditOverlay({
          oldUrl: this.editBmOldUrl,
          bookmarkName: this.editBmName,
          bookmarkUrl: this.editBmUrl,
          keyboardHeight: this.keyboardHeight,
          bottomInset: this.bottomInset,
          onNameChange: (v: string) => { this.editBmName = v; },
          onUrlChange: (v: string) => { this.editBmUrl = v; },
          onOpen: () => { this.openEditingBookmark(); },
          onMoveUp: () => { this.moveEditingBookmark(-1); },
          onMoveDown: () => { this.moveEditingBookmark(1); },
          onDelete: () => { this.deleteEditingBookmark(); },
          onCancel: () => { this.exitBookmarkEdit(); },
          onSave: () => { this.saveBookmarkEdit(); },
          onDismissKeyboard: () => { this.dismissKeyboard(); }
        })
      }
      if (this.maliciousWarningVisible) {
        MaliciousWarningDialog({
          host: this.maliciousWarningHost,
          url: this.maliciousWarningUrl,
          reason: this.maliciousWarningReason,
          onBack: () => { this.dismissMaliciousWarning(); },
          onContinue: () => { this.continueMaliciousUrl(); },
          onWhitelist: () => { this.whitelistAndContinue(); }
        })
      }
      if (this.showOnboarding) {
        OnboardingOverlay({
          bottomInset: this.bottomInset,
          onDone: () => { this.finishOnboarding(); },
          onSkip: () => { this.finishOnboarding(); }
        })
      }
      if (this.tabUndoTitle.length > 0 && !this.showOnboarding) {
        Column() {
          Row() {
            Text(this.tabUndoTitle)
              .fontSize(12)
              .fontColor(AppColors.WHITE)
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text('撤销')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.WHITE)
              .height(34)
              .padding({ left: 12, right: 12 })
              .backgroundColor('rgba(255,255,255,0.16)')
              .borderRadius(12)
              .textAlign(TextAlign.Center)
              .margin({ left: 8 })
              .onClick(() => {
                this.undoCloseTab();
              })
          }
          .width('100%')
          .height(46)
          .padding({ left: 16, right: 8 })
          .backgroundColor('rgba(23,34,59,0.88)')
          .borderRadius(18)
          .alignItems(VerticalAlign.Center)
          .shadow({ radius: 28, color: 'rgba(8,16,36,0.28)', offsetX: 0, offsetY: 12 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .position({ x: 0, y: Math.max(0, this.rootHeight - 138 - this.bottomInset) })
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.KEYBOARD], [SafeAreaEdge.BOTTOM])
    .onAreaChange((oldValue: Area, newValue: Area) => {
      const w: number = Number(newValue.width);
      const h: number = Number(newValue.height);
      if (w > 0 && h > 0) {
        this.compactWindow = w < 360 || h < 680;
        if (h !== this.rootHeight) {
          this.rootHeight = h;
        }
      }
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.clearHideTimer();
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.noteUserActivity();
      }
    })
  }

  private cancelOverlayScrollRestore(): void {
    if (this.overlayScrollTimer >= 0) {
      clearTimeout(this.overlayScrollTimer);
      this.overlayScrollTimer = -1;
    }
  }

  private restoreOverlayScroll(scroller: Scroller, y: number): void {
    this.cancelOverlayScrollRestore();
    if (y <= 0) {
      return;
    }
    // 只补一次，且尽早完成；之前 30/120/260/450ms 连跳四次，用户马上滑动会被反复拽回
    this.overlayScrollTimer = setTimeout(() => {
      this.overlayScrollTimer = -1;
      try {
        scroller.scrollTo({ xOffset: 0, yOffset: y, animation: false });
      } catch (e) {
        this.logError('restoreOverlayScroll');
      }
    }, 50);
  }

  private captureCurrentScroll(): void {
    // 滚动位置已由 SettingsOverlay / WebsiteSettingsOverlay / SiteOverridesOverlay 通过 onScrollY 实时同步；
    // 这里不能读取未绑定的 Scroller，否则会把记录的位置覆盖成 0，导致返回时回到顶部
  }

  private closeOverlay(): void {
    this.cancelOverlayScrollRestore();
    if (this.overlay === 'contextMenu') {
      this.closeContextMenu();
      return;
    }
    if (this.overlay === 'address') {
      this.resetAddressSuggestions();
    }
    this.captureCurrentScroll();
    const ret: string = this.overlayReturn;
    this.overlayReturn = '';
    if (ret === 'settings' || ret === 'bookmarks') {
      this.overlay = ret;
      return;
    }
    if (ret === 'websitePrivacy') {
      // 网站设定与权限：返回后保留上一级“设置”
      this.overlay = 'websitePrivacy';
      this.overlayReturn = 'settings';
      return;
    }
    if (ret === 'webSettings') {
      // 网站设定：上一级为“网站设定与权限”
      this.overlay = 'webSettings';
      this.overlayReturn = 'websitePrivacy';
      return;
    }
    if (ret === 'siteOverrides') {
      // 所有网站列表：返回到进入它的页面（网站设定或设置搜索）
      this.overlay = 'siteOverrides';
      this.overlayReturn = this.siteOverridesParent;
      return;
    }
    if (this.overlay === 'settings') {
      this.settingsScrollY = 0;
    } else if (this.overlay === 'webSettings') {
      this.webSettingsScrollY = 0;
    } else if (this.overlay === 'siteOverrides') {
      this.siteOverridesScrollY = 0;
    }
    this.overlay = '';
  }

  private handleBack(): boolean {
    this.addLog('系统返回：page=' + this.page + (this.overlay.length > 0 ? ' overlay=' + this.overlay : ''));
    if (this.adPickActive) {
      this.cancelAdPick();
      return true;
    }
    if (this.tabMenuId !== 0) {
      this.tabMenuId = 0;
      return true;
    }
    if (this.overlay.length > 0) {
      if (this.overlay === 'userScripts' && this.scriptEditorOpen) {
        this.closeScriptEditor();
        return true;
      }
      // 选项弹层优先关闭，返回仍停留在当前设定页
      if (this.webOptionKind.length > 0) {
        this.webOptionKind = '';
        return true;
      }
      if (this.siteOptionKind.length > 0) {
        this.siteOptionKind = '';
        return true;
      }
      if (this.topCollapsed || this.dockCollapsed) {
        this.topCollapsed = false;
        this.dockCollapsed = false;
        this.lastScrollY = -1;
      }
      this.closeOverlay();
      return true;
    }
    if (this.page === 'web' && (this.topCollapsed || this.dockCollapsed)) {
      // 顶部按钮/底栏隐藏时，系统返回只负责唤出工具栏，不触发网页后退
      this.topCollapsed = false;
      this.dockCollapsed = false;
      this.lastScrollY = -1;
      this.scheduleAutoHide();
      this.addLog('系统返回：唤出工具栏');
      return true;
    }
    if (this.page === 'web') {
      this.goBack();
      return true;
    }
    return false;
  }

  private maliciousHitFor(rawUrl: string): MaliciousHit | null {
    if (!this.maliciousBlockEnabled) {
      return null;
    }
    const hit: MaliciousHit | null = checkMaliciousUrl(rawUrl);
    if (hit === null) {
      return null;
    }
    if (isMaliciousWhitelisted(hit.host, this.maliciousWhitelist)) {
      return null;
    }
    return hit;
  }

  private recordMaliciousBlock(hit: MaliciousHit): void {
    this.maliciousBlockedCount = this.maliciousBlockedCount + 1;
    const d: Date = new Date();
    const time: string = this.pad2(d.getMonth() + 1) + '-' + this.pad2(d.getDate()) + ' ' + this.pad2(d.getHours()) + ':' + this.pad2(d.getMinutes());
    const rec: MaliciousBlockRecord = { host: hit.host, reason: hit.reason, time: time };
    const next: MaliciousBlockRecord[] = [rec];
    for (let i = 0; i < this.maliciousBlockRecords.length && i < 29; i++) {
      next.push(this.maliciousBlockRecords[i]);
    }
    this.maliciousBlockRecords = next;
    this.persistState();
  }

  private addMaliciousWhitelist(input: string): void {
    const host: string = normalizeWhitelistHost(input);
    if (host.length === 0) {
      promptAction.showToast({ message: '请输入有效域名' });
      return;
    }
    if (!isMaliciousWhitelisted(host, this.maliciousWhitelist)) {
      const next: string[] = this.maliciousWhitelist.slice();
      next.push(host);
      this.maliciousWhitelist = next;
      this.persistState();
    }
    this.maliciousWhitelistInput = '';
    promptAction.showToast({ message: '已加入白名单' });
  }

  private removeMaliciousWhitelist(host: string): void {
    const next: string[] = [];
    for (let i = 0; i < this.maliciousWhitelist.length; i++) {
      if (this.maliciousWhitelist[i] !== host) {
        next.push(this.maliciousWhitelist[i]);
      }
    }
    this.maliciousWhitelist = next;
    this.persistState();
  }

  private clearMaliciousRecords(): void {
    this.maliciousBlockRecords = [];
    this.persistState();
  }

  private whitelistAndContinue(): void {
    const host: string = this.maliciousWarningHost;
    this.addMaliciousWhitelist(host);
    this.continueMaliciousUrl();
  }

  private dismissMaliciousWarning(): void {
    this.maliciousWarningVisible = false;
    let backed: boolean = false;
    if (this.page === 'web') {
      try {
        const c: webview.WebviewController = this.controllerOf(this.activeTabId);
        if (c.accessBackward()) {
          c.backward();
          backed = true;
        }
      } catch (e) {
        backed = false;
      }
    }
    if (!backed) {
      this.resetTabToStart(this.activeTabId);
    }
    this.addLog('已返回安全页面');
  }

  private continueMaliciousUrl(): void {
    const url: string = this.maliciousWarningUrl;
    const tabId: number = this.maliciousWarningTabId;
    this.maliciousWarningVisible = false;
    if (url.length === 0) {
      return;
    }
    this.maliciousAllowedUrl = url;
    if (this.page !== 'web') {
      this.openUrl(url);
      return;
    }
    try {
      this.controllerOf(tabId).loadUrl(url);
    } catch (e) {
      this.logError('continueMaliciousUrl');
    }
  }

  private finishOnboarding(): void {
    this.showOnboarding = false;
    const p: preferences.Preferences | null = this.pref;
    if (p !== null) {
      p.put('onboardingDone', true).then(() => {
        p.flush();
      }).catch((e: BusinessError) => {
        this.logError('onboardingDone');
      });
    }
  }

  private reopenOnboarding(): void {
    this.overlay = '';
    this.showOnboarding = true;
  }

  onBackPress(): boolean {
    if (this.maliciousWarningVisible) {
      this.dismissMaliciousWarning();
      return true;
    }
    if (this.showOnboarding) {
      this.finishOnboarding();
      return true;
    }
    return this.handleBack();
  }

  build() {
    // 系统材质只在 Navigation 标题栏 / Tabs 底栏生效，
    // 故把整页 UI 放进全高 title builder，让白名单外的组件也能使用沉浸光感。
    Navigation() {
      Column() {
      }
      .width('100%')
      .height('100%')
    }
    .title({ builder: this.FullBrowserUI, height: '100%' })
    .hideBackButton(true)
    .mode(NavigationMode.Stack)
    .backgroundColor(Color.Transparent)
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.KEYBOARD], [SafeAreaEdge.BOTTOM])
  }
}

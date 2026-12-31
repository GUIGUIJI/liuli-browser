import { uiMaterial } from '@kit.ArkUI';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { WallpaperSettingsPage, StartupSettingsPage, AddressDisplaySettingsPage, TabAutoCloseSettingsPage } from './SettingsSimplePages';
import { MaliciousGuardPage } from './MaliciousGuardPage';
import { MaliciousBlockRecord } from '../common/MaliciousUrlGuard';
import { WebsitePrivacySettingsPage, BookmarkTransferSettingsPage, SettingsTransferPage, ExitClearItemsSettingsPage, ClearNowSettingsPage, OpenSourceSettingsPage } from './SettingsDataPages';
import { AboutSettingsPage } from './AboutSettingsPage';

@Component
export struct SettingsSubpageOverlay {
  @Prop kind: string = '';
  @Prop title: string = '';
  @Prop bottomInset: number = 0;
  @Prop wallpaperMode: string = '';
  @Prop chromeText: string = '';
  @Prop wallpaperLabel: string = '';
  @Prop startupMode: string = '';
  @Prop startupUrl: string = '';
  @Prop addressBarDisplay: string = '';
  @Prop tabAutoCloseDays: number = 0;
  @Prop sitePermissionHostCount: number = 0;
  @Prop bookmarkCount: number = 0;
  @Prop tabCount: number = 0;
  @Prop historyCount: number = 0;
  @Prop downloadCount: number = 0;
  @Prop clearedDownloadCount: number = 0;
  @Prop exitClearCache: boolean = false;
  @Prop exitClearCookies: boolean = false;
  @Prop exitClearHistory: boolean = false;
  @Prop exitClearDownloads: boolean = false;
  @Prop appIconStyle: string = 'flow_ring';
  onClose: () => void = () => {};
  onSetWallpaper: (mode: string) => void = () => {};
  onPickCustomWallpaper: () => void = () => {};
  onSetStartupMode: (mode: string) => void = () => {};
  onStartupUrlChange: (v: string) => void = () => {};
  onSetAddressDisplay: (v: string) => void = () => {};
  onSetTabAutoCloseDays: (days: number) => void = () => {};
  onOpenWebSettings: () => void = () => {};
  onOpenSitePermissions: () => void = () => {};
  onExportBookmarks: () => void = () => {};
  onImportBookmarks: () => void = () => {};
  onExportSettingsBackup: () => void = () => {};
  onImportSettingsBackup: () => void = () => {};
  onExitClearChange: (key: string, v: boolean) => void = () => {};
  onConfirmClear: (kind: string) => void = () => {};
  onSetAppIcon: (style: string) => void = () => {};
  @Prop maliciousBlockedCount: number = 0;
  @Prop maliciousWhitelist: string[] = [];
  @Prop maliciousBlockRecords: MaliciousBlockRecord[] = [];
  @Prop maliciousWhitelistInput: string = '';
  onMaliciousWhitelistInput: (v: string) => void = () => {};
  onAddMaliciousWhitelist: () => void = () => {};
  onRemoveMaliciousWhitelist: (host: string) => void = () => {};
  onClearMaliciousRecords: () => void = () => {};

  build() {
    Stack() {
      Column() {
        Row() {
          Stack() {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Stack({ alignContent: Alignment.Center }) {
                Column()
                  .width('100%')
                  .height('100%')
                  .borderRadius(20)
                  .linearGradient({
                    angle: 180,
                    colors: [
                      ['rgba(255,255,255,0.34)', 0.0],
                      ['rgba(255,255,255,0.06)', 0.55],
                      ['rgba(255,255,255,0.0)', 1.0]
                    ]
                  })
                  .hitTestBehavior(HitTestMode.None)
                SymbolGlyph($r('sys.symbol.chevron_left'))
                  .fontSize(21)
                  .fontWeight(FontWeight.Medium)
                  .fontColor([this.chromeText])
                  .offset({ x: -1 })
              }
              .width('100%')
              .height('100%')
            }
              .padding(0)
              .width(40)
              .height(40)
              .backgroundColor('rgba(255,255,255,0.42)')
              .border({ width: 0.8, color: 'rgba(20,32,60,0.16)' })
              .systemMaterial(glassButtonMaterial())
              .shadow({ radius: 8, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: 2 })
              .onClick(() => {
                this.onClose();
              })
          }
          .width(40)
          .height(40)
          .borderRadius(20)
          .shadow({ radius: 22, color: 'rgba(8,16,36,0.16)', offsetX: 0, offsetY: 8 })
          Text(this.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Row() {
          }
          .width(40)
          .height(40)
          .hitTestBehavior(HitTestMode.None)
        }
        .width('100%')
        .height(56)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 16, right: 16 })

        Scroll() {
          Column({ space: 12 }) {
            if (this.kind === 'about') {
              AboutSettingsPage({
                appIconStyle: this.appIconStyle,
                onSetAppIcon: (style: string) => { this.onSetAppIcon(style); }
              })
            } else {
            Column() {
              if (this.kind === 'maliciousGuard') {
                MaliciousGuardPage({
                  blockedCount: this.maliciousBlockedCount,
                  whitelist: this.maliciousWhitelist,
                  records: this.maliciousBlockRecords,
                  inputValue: this.maliciousWhitelistInput,
                  onInputChange: (v: string) => { this.onMaliciousWhitelistInput(v); },
                  onAddWhitelist: () => { this.onAddMaliciousWhitelist(); },
                  onRemoveWhitelist: (host: string) => { this.onRemoveMaliciousWhitelist(host); },
                  onClearRecords: () => { this.onClearMaliciousRecords(); }
                })
              } else if (this.kind === 'wallpaper') {
                WallpaperSettingsPage({
                  wallpaperMode: this.wallpaperMode,
                  wallpaperLabel: this.wallpaperLabel,
                  onSetWallpaper: (mode: string) => { this.onSetWallpaper(mode); },
                  onPickCustomWallpaper: () => { this.onPickCustomWallpaper(); }
                })
              } else if (this.kind === 'startup') {
                StartupSettingsPage({
                  startupMode: this.startupMode,
                  startupUrl: this.startupUrl,
                  onSetStartupMode: (mode: string) => { this.onSetStartupMode(mode); },
                  onStartupUrlChange: (v: string) => { this.onStartupUrlChange(v); }
                })
              } else if (this.kind === 'tabAutoClose') {
                TabAutoCloseSettingsPage({
                  days: this.tabAutoCloseDays,
                  onSetDays: (days: number) => { this.onSetTabAutoCloseDays(days); }
                })
              } else if (this.kind === 'addressDisplay') {
                AddressDisplaySettingsPage({
                  addressBarDisplay: this.addressBarDisplay,
                  onSetAddressDisplay: (v: string) => { this.onSetAddressDisplay(v); }
                })
              } else if (this.kind === 'websitePrivacy') {
                WebsitePrivacySettingsPage({
                  sitePermissionHostCount: this.sitePermissionHostCount,
                  onOpenWebSettings: () => { this.onOpenWebSettings(); },
                  onOpenSitePermissions: () => { this.onOpenSitePermissions(); }
                })
              } else if (this.kind === 'bookmarkTransfer') {
                BookmarkTransferSettingsPage({
                  bookmarkCount: this.bookmarkCount,
                  onExportBookmarks: () => { this.onExportBookmarks(); },
                  onImportBookmarks: () => { this.onImportBookmarks(); }
                })
              } else if (this.kind === 'settingsTransfer') {
                SettingsTransferPage({
                  onExportSettingsBackup: () => { this.onExportSettingsBackup(); },
                  onImportSettingsBackup: () => { this.onImportSettingsBackup(); }
                })
              } else if (this.kind === 'exitClearItems') {
                ExitClearItemsSettingsPage({
                  tabCount: this.tabCount,
                  historyCount: this.historyCount,
                  downloadCount: this.downloadCount,
                  exitClearCache: this.exitClearCache,
                  exitClearCookies: this.exitClearCookies,
                  exitClearHistory: this.exitClearHistory,
                  exitClearDownloads: this.exitClearDownloads,
                  onExitClearChange: (key: string, v: boolean) => { this.onExitClearChange(key, v); }
                })
              } else if (this.kind === 'clearNow') {
                ClearNowSettingsPage({
                  tabCount: this.tabCount,
                  historyCount: this.historyCount,
                  clearedDownloadCount: this.clearedDownloadCount,
                  onConfirmClear: (kind: string) => { this.onConfirmClear(kind); }
                })
              } else if (this.kind === 'openSource') {
                OpenSourceSettingsPage()
              }
            }
            .width('100%')
            .borderRadius(24)
            .clip(true)
            .border({ width: 0.9, color: 'rgba(20,32,60,0.12)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
            .shadow({ radius: 28, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: 9 })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 24 + this.bottomInset })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 36 })).animation({ duration: 520, curve: Curve.FastOutSlowIn }))
  }
}

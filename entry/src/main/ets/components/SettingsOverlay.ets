import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { SettingSearchEntry } from '../common/SettingsSearch';
import { SettingDivider, SettingRow } from './SettingRow';
import { APP_VERSION_LABEL } from '../common/AppMeta';

@Component
export struct SettingsOverlay {
  @Prop query: string = '';
  @Prop results: SettingSearchEntry[] = [];
  @Prop initialScrollY: number = 0;
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeMuted: string = '';
  @Prop chromeSoft: string = '';
  @Prop autoCollapse: boolean = true;
  @Prop autoHideEnabled: boolean = false;
  @Prop hideDelaySec: number = 3;
  @Prop showRecent: boolean = true;
  @Prop showShortcutCards: boolean = true;
  @Prop showLogCard: boolean = true;
  @Prop searchEngine: string = 'bing';
  @Prop searchEngineName: string = '';
  @Prop darkWeb: boolean = false;
  @Prop fontFollowSystem: boolean = false;
  @Prop fontZoomText: string = '';
  @Prop saveHistory: boolean = true;
  @Prop sitePermissionHostCount: number = 0;
  @Prop adblockRuleCount: number = 0;
  @Prop maliciousBlockEnabled: boolean = true;
  @Prop maliciousBlockedCount: number = 0;
  @Prop maliciousWhitelistCount: number = 0;
  @Prop userScriptCount: number = 0;
  @Prop userScriptsEnabled: boolean = true;
  @Prop bookmarkCount: number = 0;
  @Prop downloadCount: number = 0;
  @Prop downloadModeText: string = '';
  @Prop exitClearEnabled: boolean = false;
  @Prop exitClearSelectedCount: number = 0;
  @Prop logsCount: number = 0;
  @Prop toolbarVisibleCount: number = 0;
  @Prop wallpaperLabel: string = '';
  @Prop startupModeLabel: string = '';
  @Prop addressDisplayLabel: string = '';
  @Prop tabAutoCloseLabel: string = '关闭';
  @Prop particleCount: number = 24;
  @Prop particleStrength: number = 90;
  @Prop hapticEnabled: boolean = true;
  onClose: () => void = () => {};
  onQueryChange: (v: string) => void = () => {};
  onApplySearch: (e: SettingSearchEntry) => void = () => {};
  onToggle: (key: string, v: boolean) => void = () => {};
  onSetDelay: (sec: number) => void = () => {};
  onSetEngine: (key: string) => void = () => {};
  onParticleCountChange: (v: number) => void = () => {};
  onParticleStrengthChange: (v: number) => void = () => {};
  onOpenSubpage: (kind: string) => void = () => {};
  onOpenOnboarding: () => void = () => {};
  onScrollY: (y: number) => void = () => {};
  private scroller: Scroller = new Scroller();
  @State restoring: boolean = false;
  private restoreTimer: number = -1;
  private restoreToken: number = 0;

  @Builder
  GroupTitle(text: string) {
    Text(text)
      .fontSize(12)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.chromeMuted)
      .width('100%')
      .padding({ left: 8 })
  }

  @Builder
  EngineChip(label: string, key: string) {
    Text(label)
      .fontSize(11)
      .fontWeight(this.searchEngine === key ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.searchEngine === key ? AppColors.TEXT_PRIMARY : 'rgba(20,23,31,0.62)')
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(30)
      .backgroundColor(this.searchEngine === key ? 'rgba(255,255,255,0.82)' : 'rgba(255,255,255,0.0)')
      .borderRadius(11)
      .onClick(() => {
        this.onSetEngine(key);
      })
  }

  @Builder
  DelayChip(label: string, sec: number) {
    Text(label)
      .fontSize(11)
      .fontWeight(this.hideDelaySec === sec && this.autoCollapse && this.autoHideEnabled ? FontWeight.Medium : FontWeight.Regular)
      .fontColor((!this.autoCollapse || !this.autoHideEnabled) ? 'rgba(20,23,31,0.35)' :
        (this.hideDelaySec === sec ? AppColors.TEXT_PRIMARY : 'rgba(20,23,31,0.62)'))
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(30)
      .backgroundColor(this.hideDelaySec === sec && this.autoCollapse && this.autoHideEnabled ? 'rgba(255,255,255,0.82)' : 'rgba(255,255,255,0.0)')
      .borderRadius(11)
      .onClick(() => {
        if (!this.autoCollapse || !this.autoHideEnabled) {
          return;
        }
        this.onSetDelay(sec);
      })
  }

  private searchParts(text: string): string[] {
    const raw: string = this.query.trim();
    if (raw.length === 0) {
      return [text];
    }
    let key: string = raw;
    const sp: number = raw.indexOf(' ');
    if (sp > 0) {
      key = raw.substring(0, sp);
    }
    const lower: string = text.toLowerCase();
    const q: string = key.toLowerCase();
    const out: string[] = [];
    let from: number = 0;
    let idx: number = lower.indexOf(q, from);
    while (idx >= 0) {
      if (idx > from) {
        out.push(text.substring(from, idx));
      }
      out.push(text.substring(idx, idx + q.length));
      from = idx + q.length;
      idx = lower.indexOf(q, from);
    }
    if (from < text.length) {
      out.push(text.substring(from));
    }
    return out.length > 0 ? out : [text];
  }

  @Builder
  SearchText(text: string, size: number, weight: FontWeight, color: string) {
    Text() {
      ForEach(this.searchParts(text), (seg: string, i: number) => {
        Span(seg)
          .fontSize(size)
          .fontWeight(i % 2 === 1 ? FontWeight.Bold : weight)
          .fontColor(i % 2 === 1 ? AppColors.LINK : color)
      }, (seg: string, i: number) => i.toString() + '_' + seg)
    }
    .width('100%')
    .maxLines(1)
    .textOverflow({ overflow: TextOverflow.Ellipsis })
  }

  @Builder
  SearchResults() {
    Column({ space: 8 }) {
      if (this.results.length === 0) {
        Column({ space: 10 }) {
          Stack({ alignContent: Alignment.Center }) {
            SymbolGlyph($r('sys.symbol.magnifyingglass'))
              .fontSize(28)
              .fontColor([this.chromeSoft])
          }
          .width(62)
          .height(62)
          .borderRadius(20)
          .backgroundColor('rgba(255,255,255,0.28)')
          .border({ width: 0.8, color: 'rgba(255,255,255,0.52)' })
          Text('没有找到相关设置')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
          Text('换个关键词试试，例如「粒子」「字体」「广告」。')
            .fontSize(11)
            .fontColor(this.chromeSoft)
            .textAlign(TextAlign.Center)
          Button('清空搜索', { type: ButtonType.Capsule, stateEffect: true })
            .height(36)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.WHITE)
            .backgroundColor(AppColors.LINK)
            .padding({ left: 18, right: 18 })
            .margin({ top: 4 })
            .onClick(() => {
              this.onQueryChange('');
            })
        }
        .width('100%')
        .padding({ top: 30, bottom: 24, left: 16, right: 16 })
        .alignItems(HorizontalAlign.Center)
      } else {
        Column() {
          ForEach(this.results, (e: SettingSearchEntry, idx: number) => {
            Row({ space: 10 }) {
              Column({ space: 2 }) {
                this.SearchText(e.title, 14, FontWeight.Medium, this.chromeText)
                this.SearchText(e.subtitle, 11, FontWeight.Regular, this.chromeSoft)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text(e.kind === 'toggle' ? (e.stateOn ? '已开启 · 点击关闭' : '已关闭 · 点击开启') : (e.kind === 'overlay' ? '进入 ›' : '执行 ›'))
                .fontSize(11)
                .fontColor(e.kind === 'toggle' ? (e.stateOn ? AppColors.GREEN_PALE : 'rgba(255,255,255,0.8)') : 'rgba(255,255,255,0.86)')
            }
            .width('100%')
            .height(58)
            .padding({ left: 14, right: 14 })
            .onClick(() => {
              this.onApplySearch(e);
            })
            if (idx < this.results.length - 1) {
              SettingDivider()
            }
          }, (e: SettingSearchEntry, idx: number) => e.title + '_' + idx.toString())
        }
        .width('100%')
        .borderRadius(22)
        .clip(true)
        .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
        .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
      }
    }
    .width('100%')
  }

  private cancelRestore(): void {
    this.restoreToken++;
    if (this.restoreTimer >= 0) {
      clearTimeout(this.restoreTimer);
      this.restoreTimer = -1;
    }
    this.restoring = false;
  }

  private restoreScrollTick(target: number, token: number, attempt: number): void {
    this.restoreTimer = setTimeout(() => {
      this.restoreTimer = -1;
      if (token !== this.restoreToken) {
        return;
      }
      let current: number = 0;
      try {
        current = this.scroller.currentOffset().yOffset;
      } catch (e) {
        current = 0;
      }
      if (current >= target - 3) {
        this.restoring = false;
        return;
      }
      try {
        this.scroller.scrollTo({ xOffset: 0, yOffset: target, animation: false });
      } catch (e) {
      }
      let after: number = 0;
      try {
        after = this.scroller.currentOffset().yOffset;
      } catch (e) {
        after = 0;
      }
      if (after >= target - 3 || attempt >= 12) {
        this.restoring = false;
        return;
      }
      this.restoreScrollTick(target, token, attempt + 1);
    }, attempt === 0 ? 30 : 110);
  }

  private restoreInitialScroll(): void {
    this.cancelRestore();
    const target: number = this.initialScrollY;
    if (target <= 0) {
      return;
    }
    const token: number = this.restoreToken;
    this.restoring = true;
    this.restoreScrollTick(target, token, 0);
  }


  aboutToDisappear(): void {
    this.cancelRestore();
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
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
              .accessibilityText('返回')
              .onClick(() => {
                this.onClose();
              })
          }
          .width(40)
          .height(40)
          .borderRadius(20)
          .shadow({ radius: 22, color: 'rgba(8,16,36,0.16)', offsetX: 0, offsetY: 8 })
          Text('设置')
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

        Scroll(this.scroller) {
          Column({ space: 14 }) {
            if (this.query.trim().length > 0) {
              this.SearchResults()
            } else {
              Column({ space: 7 }) {
                this.GroupTitle('工具栏与启动')
                Column() {
                  SettingRow({
                    title: '工具栏自动收起',
                    subtitle: '',
                    isOn: this.autoCollapse,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('autoCollapse', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '无操作自动隐藏',
                    subtitle: '',
                    isOn: this.autoHideEnabled,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('autoHideEnabled', v); }
                  })
                  Column() {
                    Row({ space: 2 }) {
                      this.DelayChip('1 秒', 1)
                      this.DelayChip('3 秒', 3)
                      this.DelayChip('5 秒', 5)
                    }
                    .width('100%')
                    .padding(3)
                    .backgroundColor('rgba(255,255,255,0.24)')
                    .borderRadius(14)
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 0, bottom: 10 })
                  .alignItems(HorizontalAlign.Start)
                  .opacity(this.autoCollapse && this.autoHideEnabled ? 1 : 0.42)

                  SettingDivider()
                  SettingRow({
                    title: '工具栏设置',
                    subtitle: this.toolbarVisibleCount.toString() + ' 个按钮 · 粒子 ' + this.particleCount.toString() + ' 个 / ' + this.particleStrength.toString() + '%',
                    showToggle: false,
                    actionText: '自定义',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('toolbarCustomize'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '触感反馈',
                    subtitle: '开关、拖动、关闭标签时轻震动',
                    isOn: this.hapticEnabled,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('hapticEnabled', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '壁纸',
                    subtitle: '',
                    showToggle: false,
                    actionText: this.wallpaperLabel,
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('wallpaper'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '启动时打开',
                    subtitle: '',
                    showToggle: false,
                    actionText: this.startupModeLabel,
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('startup'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '自动关闭旧标签页',
                    subtitle: '超过设定天数未访问时自动关闭并释放',
                    showToggle: false,
                    actionText: this.tabAutoCloseLabel,
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('tabAutoClose'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '地址栏显示内容',
                    subtitle: '',
                    showToggle: false,
                    actionText: this.addressDisplayLabel,
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('addressDisplay'); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')

              Column({ space: 7 }) {
                this.GroupTitle('首页内容')
                Column() {
                  SettingRow({
                    title: '首页显示最近访问',
                    subtitle: '',
                    isOn: this.showRecent,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('showRecent', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '首页显示书签与历史卡片',
                    subtitle: '',
                    isOn: this.showShortcutCards,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('showShortcutCards', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '首页显示运行日志入口',
                    subtitle: '',
                    isOn: this.showLogCard,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('showLogCard', v); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')

              Column({ space: 7 }) {
                this.GroupTitle('搜索与网页渲染')
                Column() {
                  Column() {
                    Text('默认搜索引擎')
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .width('100%')
                    Text('当前：' + this.searchEngineName)
                      .fontSize(10)
                      .fontColor(AppColors.TEXT_SECONDARY)
                      .width('100%')
                      .margin({ top: 2 })
                    Row({ space: 2 }) {
                      this.EngineChip('必应', 'bing')
                      this.EngineChip('百度', 'baidu')
                      this.EngineChip('Google', 'google')
                      this.EngineChip('搜狗', 'sogou')
                      this.EngineChip('夸克', 'quark')
                    }
                    .width('100%')
                    .padding(3)
                    .backgroundColor('rgba(255,255,255,0.24)')
                    .borderRadius(14)
                    .margin({ top: 8 })
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 10, bottom: 10 })
                  .alignItems(HorizontalAlign.Start)

                  SettingDivider()
                  SettingRow({
                    title: '网页强制深色模式',
                    subtitle: '',
                    isOn: this.darkWeb,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('darkWeb', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '字体大小',
                    subtitle: this.fontFollowSystem ? '跟随系统' : '自定义',
                    showToggle: false,
                    actionText: this.fontZoomText,
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('fontSize'); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')

              Column({ space: 7 }) {
                this.GroupTitle('扩展与脚本')
                Column() {
                  SettingRow({
                    title: '用户脚本',
                    subtitle: (this.userScriptsEnabled ? '已开启 · ' : '已关闭 · ') + this.userScriptCount.toString() + ' 个脚本',
                    showToggle: false,
                    actionText: '管理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('userScripts'); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')

              Column({ space: 7 }) {
                this.GroupTitle('隐私与数据')
                Column() {
                  SettingRow({
                    title: '记录浏览历史',
                    subtitle: '',
                    isOn: this.saveHistory,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('saveHistory', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '网站设定与权限',
                    subtitle: '网站设定 · ' + this.sitePermissionHostCount.toString() + ' 个权限站点',
                    showToggle: false,
                    actionText: '管理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('websitePrivacy'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '广告拦截',
                    subtitle: this.adblockRuleCount.toString() + ' 条规则',
                    showToggle: false,
                    actionText: '管理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('adblock'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '恶意网址拦截',
                    subtitle: '访问规则库中的可疑网址时弹窗提醒',
                    isOn: this.maliciousBlockEnabled,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('maliciousBlockEnabled', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '恶意网址管理',
                    subtitle: '已拦截 ' + this.maliciousBlockedCount.toString() + ' 次 · 白名单 ' + this.maliciousWhitelistCount.toString() + ' 个',
                    showToggle: false,
                    actionText: '管理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('maliciousGuard'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '导入/导出书签',
                    subtitle: '共 ' + this.bookmarkCount.toString() + ' 个',
                    showToggle: false,
                    actionText: '管理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('bookmarkTransfer'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '导入/导出设置',
                    subtitle: '',
                    showToggle: false,
                    actionText: '管理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('settingsTransfer'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '下载管理',
                    subtitle: this.downloadCount.toString() + ' 个任务 · ' + this.downloadModeText,
                    showToggle: false,
                    actionText: '查看',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('downloads'); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')

              Column({ space: 7 }) {
                this.GroupTitle('退出与清理')
                Column() {
                  SettingRow({
                    title: '退出时自动清理',
                    subtitle: '',
                    isOn: this.exitClearEnabled,
                    showToggle: true,
                    onSwitchChange: (v: boolean) => { this.onToggle('exitClearEnabled', v); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '退出清理项目',
                    subtitle: '',
                    showToggle: false,
                    actionText: '已选 ' + this.exitClearSelectedCount.toString() + ' 项',
                    showArrow: true,
                    disabled: !this.exitClearEnabled,
                    onRowClick: () => { this.onOpenSubpage('exitClearItems'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '立即清理数据',
                    subtitle: '',
                    showToggle: false,
                    actionText: '清理',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('clearNow'); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')

              Column({ space: 7 }) {
                this.GroupTitle('调试与关于')
                Column() {
                  SettingRow({
                    title: '运行日志',
                    subtitle: '共 ' + this.logsCount.toString() + ' 条',
                    showToggle: false,
                    actionText: '查看',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('logs'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '开源项目说明',
                    subtitle: '参考项目、过滤规则与许可',
                    showToggle: false,
                    actionText: '查看',
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('openSource'); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '查看使用引导',
                    subtitle: '重新查看首次使用说明',
                    showToggle: false,
                    showArrow: true,
                    onRowClick: () => { this.onOpenOnboarding(); }
                  })
                  SettingDivider()
                  SettingRow({
                    title: '关于 流璃浏览器',
                    subtitle: APP_VERSION_LABEL,
                    showToggle: false,
                    showArrow: true,
                    onRowClick: () => { this.onOpenSubpage('about'); }
                  })
                }
                .width('100%')
                .borderRadius(22)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              }
              .width('100%')
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 96 + this.bottomInset })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
        .onAppear(() => {
          this.restoreInitialScroll();
        })
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down || event.type === TouchType.Move) {
            this.cancelRestore();
          }
        })
        .onScroll((xOffset: number, yOffset: number) => {
          if (!this.restoring) {
            try {
              this.onScrollY(this.scroller.currentOffset().yOffset);
            } catch (e) {
            }
          }
        })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })

      // 悬浮底部搜索栏
      Row({ space: 8 }) {
        SymbolGlyph($r('sys.symbol.magnifyingglass'))
          .fontSize(17)
          .fontColor([AppColors.TEXT_SECONDARY])
        TextInput({ text: this.query, placeholder: '搜索设置项' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
          .fontSize(13)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_SECONDARY)
          .height('100%')
          .padding({ left: 0, right: 0 })
          .backgroundColor(Color.Transparent)
          .layoutWeight(1)
          .onChange((v: string) => {
            this.onQueryChange(v);
          })
        if (this.query.length > 0) {
          Row() {
            Text('×')
              .fontSize(16)
              .fontColor(AppColors.TEXT_SECONDARY)
          }
          .width(40)
          .height(40)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('清空搜索')
          .onClick(() => {
            this.onQueryChange('');
          })
        }
      }
      .height(46)
      .padding({ left: 14, right: 12 })
      .alignItems(VerticalAlign.Center)
      .borderRadius(23)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))
      .shadow({ radius: 26, color: 'rgba(8,16,36,0.22)', offsetX: 0, offsetY: 8 })
      .margin({ left: 16, right: 16, bottom: 12 + this.bottomInset })
      .width('calc(100% - 32vp)')
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 })).animation({ duration: 420, curve: Curve.FastOutSlowIn }))
  }
}

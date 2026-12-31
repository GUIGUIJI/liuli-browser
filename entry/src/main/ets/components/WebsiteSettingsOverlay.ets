import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { SettingDivider, SettingRow } from './SettingRow';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct WebsiteSettingsOverlay {
  @Prop siteOverrideCount: number = 0;
  @Prop fontZoomText: string = '';
  @Prop uaText: string = '';
  @Prop desktopText: string = '';
  @Prop imagesText: string = '';
  @Prop jsText: string = '';
  @Prop cookiesText: string = '';
  @Prop popupsText: string = '';
  @Prop backText: string = '';
  @Prop redirectText: string = '';
  @Prop initialScrollY: number = 0;
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeMuted: string = '';
  onClose: () => void = () => {};
  onOpenAllSites: () => void = () => {};
  onFontSize: () => void = () => {};
  onOpenWebOption: (kind: string) => void = () => {};
  onScrollY: (y: number) => void = () => {};
  private scroller: Scroller = new Scroller();
  @State restoring: boolean = false;
  private restoreTimer: number = -1;
  private restoreToken: number = 0;



  @Builder
  GroupLabel(text: string) {
    Text(text)
      .fontSize(12)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.chromeMuted)
      .width('100%')
      .padding({ left: 8 })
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
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('网站设定')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Row()
            .width(40)
            .height(40)
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Scroll(this.scroller) {
          Column({ space: 12 }) {
            Column() {
              SettingRow({
                title: '所有网站',
                subtitle: '已单独配置 ' + this.siteOverrideCount.toString() + ' 个网站',
                showToggle: false,
                actionText: this.siteOverrideCount.toString(),
                showArrow: true,
                onRowClick: () => {
                  this.onOpenAllSites();
                }
              })
            }
            .width('100%')
            .borderRadius(22)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Column({ space: 7 }) {
              this.GroupLabel('内容')
              Column() {
                SettingRow({
                  title: '字体大小',
                  subtitle: '调整网页文字缩放比例',
                  showToggle: false,
                  actionText: this.fontZoomText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onFontSize();
                  }
                })
                SettingDivider()
                SettingRow({
                  title: '浏览器标识',
                  subtitle: '网页读取到的 User-Agent',
                  showToggle: false,
                  actionText: this.uaText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('ua');
                  }
                })
                SettingDivider()
                SettingRow({
                  title: '电脑模式',
                  subtitle: '以桌面版布局加载网页',
                  showToggle: false,
                  actionText: this.desktopText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('desktop');
                  }
                })
                SettingDivider()
                SettingRow({
                  title: '图片',
                  subtitle: '是否加载网页中的图片',
                  showToggle: false,
                  actionText: this.imagesText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('images');
                  }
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
              this.GroupLabel('高级')
              Column() {
                SettingRow({
                  title: 'JavaScript',
                  subtitle: '允许网页运行脚本',
                  showToggle: false,
                  actionText: this.jsText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('js');
                  }
                })
                SettingDivider()
                SettingRow({
                  title: 'Cookies',
                  subtitle: '允许网站保存和读取登录状态',
                  showToggle: false,
                  actionText: this.cookiesText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('cookies');
                  }
                })
                SettingDivider()
                SettingRow({
                  title: '弹出式窗口',
                  subtitle: '允许网页打开新窗口',
                  showToggle: false,
                  actionText: this.popupsText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('popups');
                  }
                })
                SettingDivider()
                SettingRow({
                  title: '返回不重载',
                  subtitle: '后退或前进时恢复页面状态，不重新加载',
                  showToggle: false,
                  actionText: this.backText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('back');
                  }
                })
                SettingDivider()
                SettingRow({
                  title: '拦截自动重定向',
                  subtitle: '阻止页面在无操作时自动跳转到其他网站',
                  showToggle: false,
                  actionText: this.redirectText,
                  showArrow: true,
                  onRowClick: () => {
                    this.onOpenWebOption('redirect');
                  }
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
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 24 + this.bottomInset })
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
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
  }
}

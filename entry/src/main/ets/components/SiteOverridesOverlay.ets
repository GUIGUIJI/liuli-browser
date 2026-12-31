import { uiMaterial } from '@kit.ArkUI';
import { motion } from '@kit.MultimodalAwarenessKit';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { SiteOverride, siteOverrideSummary } from '../common/SiteRules';
import { EmptyState } from './EmptyState';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct SiteOverridesOverlay {
  @Prop overrides: SiteOverride[] = [];
  @Prop filtered: SiteOverride[] = [];
  @Prop query: string = '';
  @Prop currentHost: string = '';
  @Prop initialScrollY: number = 0;
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  onClose: () => void = () => {};
  onAddCurrent: () => void = () => {};
  onQueryChange: (v: string) => void = () => {};
  onOpen: (host: string) => void = () => {};
  onClearAll: () => void = () => {};
  onScrollY: (y: number) => void = () => {};
  private scroller: Scroller = new Scroller();
  @State restoring: boolean = false;
  private restoreTimer: number = -1;
  private restoreToken: number = 0;
  // 0 居中/未识别，1 左手握持，2 右手握持
  @State handSide: number = 0;
  private holdingCallback: (status: motion.HoldingHandStatus) => void = (status: motion.HoldingHandStatus): void => {
    if (status === motion.HoldingHandStatus.LEFT_HAND_HELD) {
      this.handSide = 1;
    } else if (status === motion.HoldingHandStatus.RIGHT_HAND_HELD) {
      this.handSide = 2;
    } else {
      this.handSide = 0;
    }
  };

  aboutToAppear(): void {
    try {
      if (canIUse('SystemCapability.MultimodalAwareness.Motion')) {
        motion.on('holdingHandChanged', this.holdingCallback);
      }
    } catch (err) {
    }
  }

  aboutToDisappear(): void {
    this.cancelRestore();
    try {
      if (canIUse('SystemCapability.MultimodalAwareness.Motion')) {
        motion.off('holdingHandChanged', this.holdingCallback);
      }
    } catch (err) {
    }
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

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('所有网站')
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
            Stack() {
              TextInput({ text: this.query, placeholder: '搜索网站域名' })
              .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
                .fontSize(13)
                .fontColor(AppColors.TEXT_PRIMARY)
                .placeholderColor(AppColors.TEXT_SECONDARY)
                .height('100%')
                .padding({ left: 0, right: 0 })
                .backgroundColor(Color.Transparent)
                .onChange((v: string) => {
                  this.onQueryChange(v);
                })
            }
            .width('100%')
            .height(40)
            .padding({ left: 12, right: 12 })
            .borderRadius(15)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))

            if (this.overrides.length === 0) {
              EmptyState({
                kind: 'sites',
                title: '还没有网站记录',
                subtitle: '添加后可以单独覆盖字体大小、电脑模式、JavaScript、图片等全局设定。',
                primaryText: this.currentHost.length > 0 ? '添加当前网站' : '',
                chromeText: this.chromeText,
                chromeSoft: this.chromeSoft,
                onPrimary: () => { this.onAddCurrent(); }
              })
            } else if (this.filtered.length === 0) {
              Column({ space: 8 }) {
                Text('未找到匹配的网站')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.chromeText)
                Text('换个关键词试试')
                  .fontSize(11)
                  .fontColor(this.chromeSoft)
              }
              .width('100%')
              .padding({ top: 24, bottom: 16 })
            } else {
              Column() {
                ForEach(this.filtered, (ov: SiteOverride, idx: number) => {
                  if (idx > 0) {
                    Divider()
                      .strokeWidth(0.6)
                      .color('rgba(255,255,255,0.46)')
                      .margin({ left: 14, right: 14 })
                  }
                  Row() {
                    Column() {
                      Text(ov.host)
                        .fontSize(14)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(siteOverrideSummary(ov))
                        .fontSize(10)
                        .fontColor(AppColors.TEXT_SECONDARY)
                        .width('100%')
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 2 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    Text('›')
                      .fontSize(18)
                      .fontColor(AppColors.MUTED)
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 12, bottom: 12 })
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    this.onOpen(ov.host);
                  })
                }, (ov: SiteOverride, idx: number) => ov.host + '_' + idx.toString())
              }
              .width('100%')
              .borderRadius(22)
              .clip(true)
              .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
              .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
            }
            if (this.overrides.length > 0) {
              Text('清空全部站点设置（' + this.overrides.length.toString() + '）')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.WARNING)
                .width('100%')
                .height(46)
                .textAlign(TextAlign.Center)
                .backgroundColor('rgba(255,255,255,0.42)')
                .borderRadius(16)
                .onClick(() => {
                  this.onClearAll();
                })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 12 })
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

        Column({ space: 6 }) {
          Stack() {
            Text('＋')
              .fontSize(26)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
          }
          .width(46)
          .height(46)
          .borderRadius(23)
          .clip(true)
          .border({ width: 0.8, color: 'rgba(255,255,255,0.56)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
          .shadow({ radius: 20, color: 'rgba(10,18,40,0.34)', offsetX: 0, offsetY: 8 })
          .onClick(() => {
            this.onAddCurrent();
          })
          Text('添加当前网站')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
        }
        .width('100%')
        .alignItems(this.handSide === 1 ? HorizontalAlign.Start :
          (this.handSide === 2 ? HorizontalAlign.End : HorizontalAlign.Center))
        .padding({
          left: this.handSide === 1 ? 28 : 0,
          right: this.handSide === 2 ? 28 : 0,
          bottom: 16 + this.bottomInset
        })
        .animation({ duration: 260, curve: Curve.FastOutSlowIn })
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

import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';
import { OptionSheet } from './OptionSheet';

@Component
export struct ToolsOverlay {
  @Prop readingMode: boolean = false;
  @Prop readingStyleLabel: string = '米色 标准';
  @Prop translateTargetLabel: string = '简体中文';
  @Prop translated: boolean = false;
  @Prop uaLabel: string = '默认';
  @State uaSheetOpen: boolean = false;
  @State styleSheetOpen: boolean = false;
  @State langSheetOpen: boolean = false;
  @Prop resourceCount: number = 0;
  @Prop bottomInset: number = 0;
  onClose: () => void = () => {};
  onFind: () => void = () => {};
  onZoomIn: () => void = () => {};
  onZoomOut: () => void = () => {};
  onToggleReading: (on: boolean) => void = () => {};
  onTop: () => void = () => {};
  onTranslate: () => void = () => {};
  onPickReadingStyle: (key: string) => void = () => {};
  onPickTranslateTarget: (key: string) => void = () => {};
  onSaveHtml: () => void = () => {};
  onSaveScreenshot: () => void = () => {};
  onResources: () => void = () => {};
  onPickAd: () => void = () => {};
  onChooseUa: (label: string) => void = () => {};
  private uaOptions: string[] = ['默认', '安卓手机', '安卓平板', 'iPhone', 'iPad', 'Windows Chrome', 'Windows IE11', 'macOS'];
  private readingStyleKeys: string[] = ['paper16', 'paper18', 'paper21', 'white18', 'white21', 'night18', 'night21'];
  private readingStyleOptions: string[] = ['米色 小字', '米色 标准', '米色 大字', '纯白 标准', '纯白 大字', '夜间 标准', '夜间 大字'];
  private translateKeys: string[] = ['zh', 'en', 'ja', 'ko', 'fr', 'de'];
  private translateOptions: string[] = ['简体中文', 'English', '日本語', '한국어', 'Français', 'Deutsch'];

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(14,16,28,0.54)')
      .onClick(() => {
        this.onClose();
      })
      .transition(TransitionEffect.OPACITY.animation({ duration: 200, curve: Curve.EaseOut }))

      Column({ space: 10 }) {
        Row() {
          Text('网页工具')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
          Text('关闭')
            .fontSize(12)
            .fontColor(AppColors.ACCENT)
            .padding({ left: 10, top: 4, bottom: 4 })
            .onClick(() => {
              this.onClose();
            })
        }
        .width('100%')
        .padding({ left: 8, right: 8 })

        Row({ space: 8 }) {
          Column() {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Row()
                  .width(11)
                  .height(11)
                  .border({ width: 1.8, color: AppColors.TEXT_PRIMARY })
                  .borderRadius(6)
                  .position({ x: 3, y: 3 })
                Row()
                  .width(2)
                  .height(6)
                  .backgroundColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(1)
                  .rotate({ angle: -45 })
                  .position({ x: 12, y: 12 })
              }
              .width(22)
              .height(22)
            }
            .width('100%')
            .height(24)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            Text('页内查找')
              .fontSize(11)
              .lineHeight(14)
              .height(14)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 6 })
          }
          .layoutWeight(1)
          .height(68)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor('rgba(255,255,255,0.42)')
          .borderRadius(14)
          .onClick(() => {
            this.onFind();
          })

          Column() {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Row()
                  .width(14)
                  .height(2)
                  .backgroundColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(1)
                Row()
                  .width(2)
                  .height(14)
                  .backgroundColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(1)
              }
              .width(22)
              .height(22)
            }
            .width('100%')
            .height(24)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            Text('放大网页')
              .fontSize(11)
              .lineHeight(14)
              .height(14)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 6 })
          }
          .layoutWeight(1)
          .height(68)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor('rgba(255,255,255,0.42)')
          .borderRadius(14)
          .onClick(() => {
            this.onZoomIn();
          })

          Column() {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Row()
                  .width(14)
                  .height(2)
                  .backgroundColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(1)
              }
              .width(22)
              .height(22)
            }
            .width('100%')
            .height(24)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            Text('缩小网页')
              .fontSize(11)
              .lineHeight(14)
              .height(14)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 6 })
          }
          .layoutWeight(1)
          .height(68)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor('rgba(255,255,255,0.42)')
          .borderRadius(14)
          .onClick(() => {
            this.onZoomOut();
          })
        }
        .width('100%')

        Row({ space: 8 }) {
          Text(this.readingMode ? '退出阅读' : '阅读模式')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.readingMode ? AppColors.WHITE : AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(40)
            .backgroundColor(this.readingMode ? AppColors.ACCENT : 'rgba(255,255,255,0.42)')
            .borderRadius(13)
            .onClick(() => {
              this.onToggleReading(!this.readingMode);
            })
          Text('回到顶部')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(40)
            .backgroundColor('rgba(255,255,255,0.42)')
            .borderRadius(13)
            .onClick(() => {
              this.onTop();
            })
          Text(this.translated ? '还原原文' : '翻译网页')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(40)
            .backgroundColor('rgba(255,255,255,0.42)')
            .borderRadius(13)
            .onClick(() => {
              this.onTranslate();
            })
        }
        .width('100%')

        Row({ space: 8 }) {
          Text('阅读：' + this.readingStyleLabel + ' ›')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(36)
            .backgroundColor('rgba(255,255,255,0.34)')
            .borderRadius(12)
            .onClick(() => {
              this.styleSheetOpen = true;
            })
          Text('译为：' + this.translateTargetLabel + ' ›')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(36)
            .backgroundColor('rgba(255,255,255,0.34)')
            .borderRadius(12)
            .onClick(() => {
              this.langSheetOpen = true;
            })
        }
        .width('100%')

        Row({ space: 8 }) {
          Text('保存网页')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(40)
            .backgroundColor('rgba(255,255,255,0.42)')
            .borderRadius(13)
            .onClick(() => {
              this.onSaveHtml();
            })
          Text('保存网页截图')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(40)
            .backgroundColor('rgba(255,255,255,0.42)')
            .borderRadius(13)
            .onClick(() => {
              this.onSaveScreenshot();
            })
        }
        .width('100%')

        Row() {
          Column() {
            Text('资源嗅探')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
            Text(this.resourceCount > 0 ? '已发现 ' + this.resourceCount.toString() + ' 个候选资源' : '查找视频、音频、流媒体与文档')
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('进入 ›')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.ACCENT)
            .padding({ left: 8, top: 6, bottom: 6 })
        }
        .width('100%')
        .height(58)
        .padding({ left: 14, right: 14, top: 4 })
        .backgroundColor('rgba(255,255,255,0.42)')
        .borderRadius(14)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.onResources();
        })

        Row() {
          Column() {
            Text('标记网页广告')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
            Text('点选页面上的广告元素，直接隐藏并保存规则')
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('开始 ›')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.ACCENT)
            .padding({ left: 8, top: 6, bottom: 6 })
        }
        .width('100%')
        .height(58)
        .padding({ left: 14, right: 14, top: 4 })
        .backgroundColor('rgba(255,255,255,0.42)')
        .borderRadius(14)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.onPickAd();
        })

        Row() {
          Column() {
            Text('浏览器标识')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
            Text('当前：' + this.uaLabel + ' · 切换后自动刷新当前网页')
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('切换 ›')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.ACCENT)
            .padding({ left: 8, top: 6, bottom: 6 })
        }
        .width('100%')
        .height(58)
        .padding({ left: 14, right: 14, top: 4 })
        .backgroundColor('rgba(255,255,255,0.42)')
        .borderRadius(14)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.uaSheetOpen = true;
        })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 14, bottom: 16 + this.bottomInset })
      .borderRadius({ topLeft: 28, topRight: 28, bottomLeft: 0, bottomRight: 0 })
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
      .transition(TransitionEffect.translate({ y: 80 }).combine(TransitionEffect.OPACITY).animation({ duration: 300, curve: Curve.FastOutSlowIn }))

      if (this.uaSheetOpen) {
        OptionSheet({
          title: '浏览器标识',
          options: this.uaOptions,
          current: this.uaLabel,
          bottomInset: this.bottomInset,
          onPick: (label: string) => {
            this.onChooseUa(label);
            this.uaSheetOpen = false;
          },
          onDismiss: () => {
            this.uaSheetOpen = false;
          }
        })
      }
      if (this.styleSheetOpen) {
        OptionSheet({
          title: '阅读模式样式',
          options: this.readingStyleOptions,
          current: this.readingStyleLabel,
          bottomInset: this.bottomInset,
          onPick: (label: string) => {
            const idx: number = this.readingStyleOptions.indexOf(label);
            if (idx >= 0) {
              this.onPickReadingStyle(this.readingStyleKeys[idx]);
            }
            this.styleSheetOpen = false;
          },
          onDismiss: () => {
            this.styleSheetOpen = false;
          }
        })
      }
      if (this.langSheetOpen) {
        OptionSheet({
          title: '翻译网页语言',
          options: this.translateOptions,
          current: this.translateTargetLabel,
          bottomInset: this.bottomInset,
          onPick: (label: string) => {
            const idx: number = this.translateOptions.indexOf(label);
            if (idx >= 0) {
              this.onPickTranslateTarget(this.translateKeys[idx]);
            }
            this.langSheetOpen = false;
          },
          onDismiss: () => {
            this.langSheetOpen = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
  }
}

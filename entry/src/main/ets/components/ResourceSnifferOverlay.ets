import { uiMaterial } from '@kit.ArkUI';
import { motion } from '@kit.MultimodalAwarenessKit';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { SniffedResource, sniffCountByKind } from '../common/ResourceSniffer';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct ResourceSnifferOverlay {
  @Prop resources: SniffedResource[] = [];
  @Prop scanning: boolean = false;
  @Prop hostLabel: string = '';
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  @State activeKind: string = 'all';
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
  onClose: () => void = () => {};
  onRescan: () => void = () => {};
  onCopyDiagnostics: () => void = () => {};
  onClear: () => void = () => {};
  onCopy: (url: string) => void = () => {};
  onOpen: (url: string, ext: string) => void = () => {};
  onDownload: (name: string, url: string) => void = () => {};

  aboutToAppear(): void {
    try {
      if (canIUse('SystemCapability.MultimodalAwareness.Motion')) {
        motion.on('holdingHandChanged', this.holdingCallback);
      }
    } catch (err) {
    }
  }

  aboutToDisappear(): void {
    try {
      if (canIUse('SystemCapability.MultimodalAwareness.Motion')) {
        motion.off('holdingHandChanged', this.holdingCallback);
      }
    } catch (err) {
    }
  }

  private filtered(): SniffedResource[] {
    if (this.activeKind === 'all') {
      return this.resources;
    }
    return this.resources.filter((r: SniffedResource) => r.kind === this.activeKind);
  }

  private chipCount(kind: string): number {
    return sniffCountByKind(this.resources, kind);
  }

  private kindGlyph(kind: string): string {
    if (kind === 'video') {
      return '▶';
    }
    if (kind === 'audio') {
      return '♪';
    }
    if (kind === 'stream') {
      return '≋';
    }
    if (kind === 'doc') {
      return '▤';
    }
    return '◆';
  }

  @Builder
  KindChip(label: string, kind: string) {
    Text(label + (this.chipCount(kind) > 0 ? ' ' + this.chipCount(kind).toString() : ''))
      .fontSize(11)
      .fontWeight(this.activeKind === kind ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.activeKind === kind ? AppColors.TEXT_PRIMARY : this.chromeSoft)
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(30)
      .backgroundColor(this.activeKind === kind ? 'rgba(255,255,255,0.80)' : 'rgba(255,255,255,0.26)')
      .borderRadius(11)
      .onClick(() => {
        this.activeKind = kind;
      })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('资源嗅探')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          if (this.resources.length > 0) {
            Button('清空', { type: ButtonType.Circle, stateEffect: true })
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .buttonStyle(ButtonStyleMode.EMPHASIZED)
              .fontColor($r('sys.color.font_primary'))
              .padding(0)
              .width(40)
              .height(40)
              .systemMaterial(glassButtonMaterial())
              .shadow({ radius: 16, color: 'rgba(8,16,36,0.20)', offsetX: 0, offsetY: 5 })
              .onClick(() => {
                this.onClear();
              })
          } else {
            Row()
              .width(40)
              .height(40)
              .opacity(0)
              .hitTestBehavior(HitTestMode.None)
          }
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Column() {
          Column({ space: 8 }) {
            Row() {
              Column() {
                Text('当前页面')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')
                Text(this.hostLabel.length > 0 ? this.hostLabel : '还没有打开网页')
                  .fontSize(10)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .width('100%')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('复制诊断')
                .fontSize(11)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.ACCENT)
                .padding({ left: 10, right: 4, top: 6, bottom: 6 })
                .onClick(() => {
                  this.onCopyDiagnostics();
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            Text('嗅探视频、音频、流媒体与常见文档；HLS(m3u8) 支持合并下载，mpd 仅保存地址')
              .fontSize(9)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .maxLines(2)
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .borderRadius(18)
          .clip(true)
          .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 10 })

        if (this.resources.length > 0) {
          Row({ space: 6 }) {
            this.KindChip('全部', 'all')
            this.KindChip('视频', 'video')
            this.KindChip('音频', 'audio')
            this.KindChip('流媒体', 'stream')
            this.KindChip('文档', 'doc')
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 8 })
        }

        Stack({ alignContent: Alignment.Bottom }) {
          if (this.filtered().length === 0) {
            Column({ space: 8 }) {
              Text('◉')
                .fontSize(34)
                .fontColor(this.chromeSoft)
              Text(this.resources.length === 0 ? '暂未嗅探到资源' : '该分类下暂无资源')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.chromeText)
              Text('播放网页视频或音频后，点击下方“重新扫描”\n页面脚本请求的资源也会自动记录')
                .fontSize(12)
                .lineHeight(18)
                .fontColor(this.chromeSoft)
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .padding({ left: 24, right: 24, bottom: 96 + this.bottomInset })
          } else {
            Scroll() {
              Column({ space: 8 }) {
              ForEach(this.filtered(), (r: SniffedResource) => {
                Stack() {
                  Column({ space: 8 }) {
                    Row({ space: 10 }) {
                      Text(this.kindGlyph(r.kind))
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.INK_SOFT)
                        .width(34)
                        .height(34)
                        .textAlign(TextAlign.Center)
                        .backgroundColor(AppColors.BLUE_PALE)
                        .borderRadius(10)
                      Column() {
                        Text(r.name)
                          .fontSize(13)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppColors.TEXT_PRIMARY)
                          .width('100%')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text(r.kindLabel + (r.ext.length > 0 ? ' · ' + r.ext.toUpperCase() : '') + ' · ' + r.host)
                          .fontSize(10)
                          .fontColor(AppColors.TEXT_SECONDARY)
                          .width('100%')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 2 })
                        Text(r.url)
                          .fontSize(9)
                          .fontColor('rgba(20,23,31,0.45)')
                          .width('100%')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 2 })
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)

                    Row({ space: 8 }) {
                      Text('复制链接')
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .textAlign(TextAlign.Center)
                        .layoutWeight(1)
                        .height(32)
                        .backgroundColor('rgba(255,255,255,0.50)')
                        .borderRadius(11)
                        .onClick(() => {
                          this.onCopy(r.url);
                        })
                      Text(r.ext === 'm3u8' ? '播放' : '新标签打开')
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .textAlign(TextAlign.Center)
                        .layoutWeight(1)
                        .height(32)
                        .backgroundColor('rgba(255,255,255,0.50)')
                        .borderRadius(11)
                        .onClick(() => {
                          this.onOpen(r.url, r.ext);
                        })
                      if (r.kind !== 'stream' || r.ext === 'm3u8') {
                        Text(r.ext === 'm3u8' ? '合并下载' : '下载')
                          .fontSize(12)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppColors.ACCENT)
                          .textAlign(TextAlign.Center)
                          .layoutWeight(1)
                          .height(32)
                          .backgroundColor('rgba(255,255,255,0.50)')
                          .borderRadius(11)
                          .onClick(() => {
                            this.onDownload(r.name, r.url);
                          })
                      }
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                  }
                  .width('100%')
                  .padding(12)
                }
                .borderRadius(18)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
                .width('100%')
              }, (r: SniffedResource) => r.url)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 2, bottom: 108 + this.bottomInset })
            }
            .width('100%')
            .height('100%')
            .scrollBar(BarState.Off)
            .align(Alignment.Top)
          }

          Column({ space: 4 }) {
            Stack() {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(21)
                .fontWeight(FontWeight.Medium)
                .fontColor([AppColors.INK])
            }
            .width(44)
            .height(44)
            .borderRadius(22)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.56)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
            .shadow({ radius: 20, color: 'rgba(10,18,40,0.34)', offsetX: 0, offsetY: 8 })
            .opacity(this.scanning ? 0.55 : 1)
            .onClick(() => {
              if (!this.scanning) {
                this.onRescan();
              }
            })
            Text(this.scanning ? '扫描中…' : '重新扫描')
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText)
              .height(15)
          }
          .width('100%')
          .alignItems(this.handSide === 1 ? HorizontalAlign.Start :
            (this.handSide === 2 ? HorizontalAlign.End : HorizontalAlign.Center))
          .padding({
            left: this.handSide === 1 ? 28 : 0,
            right: this.handSide === 2 ? 28 : 0,
            bottom: 10 + this.bottomInset
          })
          .animation({ duration: 260, curve: Curve.FastOutSlowIn })
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 })).animation({ duration: 280, curve: Curve.FastOutSlowIn }))
  }
}

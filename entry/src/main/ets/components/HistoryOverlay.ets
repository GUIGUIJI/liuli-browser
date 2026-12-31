import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { HistoryItem } from '../common/BookmarkHistory';
import { cardMaterial } from '../common/UiMaterials';
import { EmptyState } from './EmptyState';
import { GlassBackButton } from './GlassBackButton';
import { GlassHeaderButton } from './GlassHeaderButton';
import { hapticTapDefault } from '../common/Haptics';

@Component
export struct HistoryOverlay {
  @Prop history: HistoryItem[] = [];
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  @State pressedIdx: number = -1;
  @State visibleCount: number = 60;
  onClose: () => void = () => {};
  onClear: () => void = () => {};
  onOpen: (url: string) => void = () => {};
  onRemove: (idx: number) => void = () => {};
  onClearSite: (h: HistoryItem) => void = () => {};

  private visibleHistory(): HistoryItem[] {
    if (this.history.length <= this.visibleCount) {
      return this.history;
    }
    return this.history.slice(0, this.visibleCount);
  }

  @Builder
  DeleteAction(h: HistoryItem, idx: number) {
    Row() {
      Column({ space: 2 }) {
        SymbolGlyph($r('sys.symbol.trash'))
          .fontSize(18)
          .fontColor([Color.White])
        Text('删除')
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width(78)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FF3B30')
    .borderRadius(18)
    .shadow({ radius: 8, color: 'rgba(255,59,48,0.28)', offsetX: 0, offsetY: 2 })
    .onClick(() => {
      this.onRemove(idx);
    })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('历史记录')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          if (this.history.length > 0) {
            GlassHeaderButton({ label: '清空', color: this.chromeText, accessibility: '清空历史记录', onTap: () => { this.onClear(); } })
          } else {
            Row() {
            }
            .width(40)
            .height(40)
            .opacity(0)
            .hitTestBehavior(HitTestMode.None)
          }
        }
        .width('100%')
        .height(56)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 16, right: 16 })

        if (this.history.length === 0) {
          Column() {
            EmptyState({
              kind: 'history',
              title: '暂无浏览记录',
              subtitle: '访问过的网页会自动记录在这里，也可以关闭记录功能。',
              primaryText: '去打开网页',
              chromeText: this.chromeText,
              chromeSoft: this.chromeSoft,
              onPrimary: () => { this.onClose(); }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 8 }) {
            ForEach(this.visibleHistory(), (h: HistoryItem, idx: number) => {
              ListItem() {
                Row({ space: 2 }) {
                  Row({ space: 10 }) {
                    Text(h.title.substring(0, 1))
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(AppColors.INK_SOFT)
                      .width(34)
                      .height(34)
                      .textAlign(TextAlign.Center)
                      .backgroundColor(h.color)
                      .borderRadius(10)
                    Column() {
                      Row() {
                        Text(h.title)
                          .fontSize(13)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppColors.TEXT_PRIMARY)
                          .layoutWeight(1)
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text(h.time)
                          .fontSize(10)
                          .fontColor(AppColors.TEXT_SECONDARY)
                          .margin({ left: 8 })
                      }
                      .width('100%')
                      Text(h.url)
                        .fontSize(10)
                        .fontColor(AppColors.TEXT_SECONDARY)
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 2 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    Text('›')
                      .fontSize(18)
                      .fontColor(AppColors.MUTED)
                      .margin({ right: 2 })
                  }
                  .layoutWeight(1)
                  .height('100%')
                  .padding({ left: 12, right: 10 })
                  .alignItems(VerticalAlign.Center)
                }
                .borderRadius(18)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
                .width('100%')
                .height(60)
                .alignItems(VerticalAlign.Center)
                .scale({ x: this.pressedIdx === idx ? 0.985 : 1, y: this.pressedIdx === idx ? 0.985 : 1 })
                .opacity(this.pressedIdx === idx ? 0.9 : 1)
                .animation({ duration: 120, curve: Curve.EaseOut })
                .onTouch((event: TouchEvent) => {
                  if (event.type === TouchType.Down) {
                    this.pressedIdx = idx;
                  } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                    this.pressedIdx = -1;
                  }
                })
                .onClick(() => {
                  this.onOpen(h.url);
                })
                .gesture(LongPressGesture({ repeat: false, duration: 450 }).onAction(() => {
                  hapticTapDefault(24);
                  this.onClearSite(h);
                }))
              }
              .swipeAction({
                end: {
                  builder: () => {
                    this.DeleteAction(h, idx);
                  },
                  actionAreaDistance: 78,
                  onEnterActionArea: () => {
                    hapticTapDefault(18);
                  },
                  onAction: () => {
                    this.onRemove(idx);
                  }
                }
              })
            }, (h: HistoryItem, idx: number) => h.url + '-' + idx.toString() + '-' + h.title + '-' + h.time + '-' + h.color)
            if (this.history.length > this.visibleCount) {
              ListItem() {
                Text('加载更多（剩余 ' + (this.history.length - this.visibleCount).toString() + ' 条）')
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.chromeText)
                  .width('100%')
                  .height(40)
                  .textAlign(TextAlign.Center)
                  .onClick(() => {
                    this.visibleCount = this.visibleCount + 60;
                  })
              }
            }
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16 })
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .contentEndOffset(24 + this.bottomInset)
        }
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

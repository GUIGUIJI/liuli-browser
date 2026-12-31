import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial } from '../common/UiMaterials';
import { hostOf } from '../common/BrowserUtils';
import { FavItem, HistoryItem } from '../common/BookmarkHistory';
import { hapticTapDefault } from '../common/Haptics';

@Component
export struct StartPageContent {
  @Prop greeting: string = '';
  @Prop nowClock: string = '';
  @Prop chromeText: string = '';
  @Prop bookmarks: FavItem[] = [];
  @Prop history: HistoryItem[] = [];
  @Prop showRecent: boolean = true;
  @Prop showShortcutCards: boolean = true;
  @Prop showLogCard: boolean = true;
  @Prop logs: string[] = [];
  @Prop downloadSummary: string = '';
  @Prop hidden: boolean = false;
  @Prop compact: boolean = false;
  @Link startScrollY: number;
  @Link startContentHeight: number;
  @Link startViewportHeight: number;
  scroller: Scroller = new Scroller();
  onOpenUrl: (url: string) => void = () => {};
  onOpenBookmarks: () => void = () => {};
  onOpenHistory: () => void = () => {};
  onOpenDownloads: () => void = () => {};
  onOpenLogs: () => void = () => {};
  onEditBookmark: (f: FavItem) => void = () => {};
  onScrollY: (y: number) => void = () => {};

  private favGridHeight(): number {
    const rows: number = Math.max(1, Math.ceil((this.bookmarks.length + 1) / 4));
    const rowH: number = this.compact ? 76 : 88;
    const gap: number = this.compact ? 10 : 14;
    return rows * rowH + (rows - 1) * gap;
  }

  private startCanScroll(): boolean {
    return this.startContentHeight > this.startViewportHeight + 1;
  }

  build() {
    Scroll(this.scroller) {
      Column() {
        Row() {
          Column() {
            Text(this.greeting)
              .fontSize(this.compact ? 24 : 30)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.TEXT_PRIMARY)
            Text(this.nowClock)
              .fontSize(12)
              .fontColor(AppColors.TEXT_TERTIARY)
              .margin({ top: this.compact ? 3 : 6 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ top: 0, bottom: this.compact ? 12 : 18 })
        .padding({ left: 4, right: 4 })

        Text('收藏夹')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.chromeText)
          .width('100%')
          .margin({ bottom: 10, left: 4 })

        Grid() {
          ForEach(this.bookmarks, (f: FavItem) => {
            GridItem() {
              Column({ space: 6 }) {
                Text(f.glyph)
                  .fontSize(22)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.INK_SOFT)
                  .width(58)
                  .height(58)
                  .textAlign(TextAlign.Center)
                  .backgroundColor(f.color)
                  .borderRadius(17)
                  .border({ width: 1, color: 'rgba(255,255,255,0.72)' })
                  .shadow({ radius: 8, color: 'rgba(20,24,50,0.18)', offsetY: 4 })
                Text(f.name)
                  .fontSize(11)
                  .fontColor(this.chromeText)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .onClick(() => {
                this.onOpenUrl(f.url);
              })
              .gesture(LongPressGesture({ repeat: false, duration: 450 }).onAction(() => {
                hapticTapDefault(24);
                this.onEditBookmark(f);
              }))
            }
          }, (f: FavItem) => f.url + '_' + f.name)
          GridItem() {
            Column({ space: 6 }) {
              Text('★')
                .fontSize(22)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.INK_SOFT)
                .width(this.compact ? 48 : 58)
                .height(this.compact ? 48 : 58)
                .textAlign(TextAlign.Center)
                .backgroundColor(AppColors.SWATCH_5)
                .borderRadius(17)
                .border({ width: 1, color: 'rgba(255,255,255,0.72)' })
                .shadow({ radius: 8, color: 'rgba(20,24,50,0.18)', offsetY: 4 })
              Text('书签')
                .fontSize(11)
                .fontColor(this.chromeText)
                .maxLines(1)
            }
            .onClick(() => {
              this.onOpenBookmarks();
            })
          }
        }
        .columnsTemplate('1fr 1fr 1fr 1fr')
        .rowsGap(this.compact ? 10 : 14)
        .columnsGap(this.compact ? 5 : 8)
        .height(this.favGridHeight())
        .width('100%')

        if (this.showRecent) {
          Text('最近访问')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
            .width('100%')
            .margin({ top: 12, bottom: 8, left: 4 })

          Stack() {
            if (this.history.length > 0) {
              Row({ space: 10 }) {
                Column() {
                  Text(this.history[0].title.substring(0, 1))
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .width(34)
                    .height(34)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('rgba(10,132,255,0.16)')
                    .borderRadius(11)
                }
                .width(34)
                .height(34)
                Column() {
                  Text(this.history[0].title)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(hostOf(this.history[0].url) + ' · ' + this.history[0].time)
                    .fontSize(11)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 2 })
                    .maxLines(1)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text('›')
                  .fontSize(18)
                  .fontColor(AppColors.MUTED)
              }
              .width('100%')
              .height('100%')
              .padding({ left: 14, right: 14 })
              .alignItems(VerticalAlign.Center)
            } else {
              Row() {
                Text('还没有浏览记录')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .layoutWeight(1)
                Text('›')
                  .fontSize(18)
                  .fontColor(AppColors.MUTED)
              }
              .width('100%')
              .height('100%')
              .alignItems(VerticalAlign.Center)
              .padding({ left: 14, right: 14 })
            }
          }
          .borderRadius(20)
          .clip(true)
          .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
          .width('100%')
          .height(64)
          .onClick(() => {
            this.onOpenHistory();
          })
        }

        if (this.showShortcutCards) {
          Row({ space: 10 }) {
            Stack() {
              Column() {
                Row() {
                  Text('书签')
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_SECONDARY)
                  Text('›')
                    .fontSize(15)
                    .fontColor(AppColors.MUTED)
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .alignItems(VerticalAlign.Center)
                Text(this.bookmarks.length.toString() + ' 个')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')
                  .margin({ top: 4 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .height('100%')
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.Center)
              .padding({ left: 14, right: 14 })
            }
            .borderRadius(20)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.44)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
            .layoutWeight(1)
            .height(64)
            .onClick(() => {
              this.onOpenBookmarks();
            })

            Stack() {
              Column() {
                Row() {
                  Text('下载')
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_SECONDARY)
                  Text('›')
                    .fontSize(15)
                    .fontColor(AppColors.MUTED)
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .alignItems(VerticalAlign.Center)
                Text(this.downloadSummary)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')
                  .margin({ top: 4 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .height('100%')
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.Center)
              .padding({ left: 14, right: 14 })
            }
            .borderRadius(20)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.44)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
            .layoutWeight(1)
            .height(64)
            .onClick(() => {
              this.onOpenDownloads();
            })
          }
          .width('100%')
          .margin({ top: 8 })
        }

        if (this.showLogCard) {
          Stack() {
            Row({ space: 10 }) {
              Column() {
                Text('运行日志')
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')
                Text(this.logs.length > 0 ? this.logs[this.logs.length - 1] : '暂无日志')
                  .fontSize(9)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .width('100%')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 3 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('›')
                .fontSize(16)
                .fontColor(AppColors.MUTED)
            }
            .width('100%')
            .height('100%')
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
          }
          .borderRadius(18)
          .clip(true)
          .border({ width: 0.8, color: 'rgba(255,255,255,0.44)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
          .width('100%')
          .height(46)
          .margin({ top: 8 })
          .onClick(() => {
            this.onOpenLogs();
          })
        }

        Column() {
        }
        .width('100%')
        .height(this.compact ? 112 : 104)
      }
      .width('100%')
      .padding({ left: this.compact ? 12 : 16, right: this.compact ? 12 : 16, top: this.compact ? 70 : 100 })
      .onAreaChange((oldValue: Area, newValue: Area) => {
        const h: number = Number(newValue.height);
        if (h > 0) {
          this.startContentHeight = h;
          if (this.startViewportHeight > 0 && h <= this.startViewportHeight + 1 && this.startScrollY !== 0) {
            this.scroller.scrollEdge(Edge.Top);
            this.startScrollY = 0;
          }
        }
      })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .scrollable(this.startCanScroll() ? ScrollDirection.Vertical : ScrollDirection.None)
    .edgeEffect(this.startCanScroll() ? EdgeEffect.Spring : EdgeEffect.None)
    .onAreaChange((oldValue: Area, newValue: Area) => {
      const h: number = Number(newValue.height);
      if (h > 0) {
        this.startViewportHeight = h;
        if (this.startContentHeight > 0 && this.startContentHeight <= h + 1 && this.startScrollY !== 0) {
          this.scroller.scrollEdge(Edge.Top);
          this.startScrollY = 0;
        }
      }
    })
    .onDidScroll((xOffset: number, yOffset: number, state: ScrollState) => {
      this.startScrollY = Math.max(0, this.startScrollY + yOffset);
      this.onScrollY(this.startScrollY);
    })
    .align(Alignment.Top)
    .visibility(this.hidden ? Visibility.Hidden : Visibility.Visible)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 14 })).animation({ duration: 260, curve: Curve.FastOutSlowIn }))
  }
}

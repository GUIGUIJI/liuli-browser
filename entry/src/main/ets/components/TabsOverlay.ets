import { uiMaterial } from '@kit.ArkUI';
import { image } from '@kit.ImageKit';
import { AppColors } from '../common/AppColors';
import { TabInfo } from '../common/TabState';
import { cardMaterial, glassMaterial } from '../common/UiMaterials';
import { hostOf } from '../common/BrowserUtils';
import { GlassBackButton } from './GlassBackButton';
import { GlassHeaderButton } from './GlassHeaderButton';
import { hapticTapDefault } from '../common/Haptics';

@Component
export struct TabsOverlay {
  @Prop tabs: TabInfo[] = [];
  @Prop activeTabId: number = 0;
  @Prop query: string = '';
  @Prop viewMode: string = 'grid';
  @Prop snapshotTick: number = 0;
  @Prop menuTabId: number = 0;
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  snapshots: Map<number, image.PixelMap> = new Map<number, image.PixelMap>();
  onClose: () => void = () => {};
  onIncognitoTab: () => void = () => {};
  onNewTab: () => void = () => {};
  onQueryChange: (v: string) => void = () => {};
  onViewModeChange: (mode: string) => void = () => {};
  onSwitch: (id: number) => void = () => {};
  onCloseTab: (id: number) => void = () => {};
  onMove: (id: number, delta: number) => void = () => {};
  onCloseDuplicates: () => void = () => {};
  onCloseAll: () => void = () => {};
  onMenuChange: (id: number) => void = () => {};
  @State swipeTabId: number = 0;
  @State swipeOffset: number = 0;
  @State pressedTabId: number = 0;
  @State pressedAction: string = '';

  private filtered(): TabInfo[] {
    const q: string = this.query.trim().toLowerCase();
    if (q.length === 0) {
      return this.tabs;
    }
    return this.tabs.filter((t: TabInfo) =>
      t.title.toLowerCase().indexOf(q) >= 0 ||
      t.url.toLowerCase().indexOf(q) >= 0 ||
      (t.url.length > 0 && hostOf(t.url).toLowerCase().indexOf(q) >= 0)
    );
  }

  private duplicateCount(): number {
    const seen: Set<string> = new Set<string>();
    let dup: number = 0;
    for (let i = 0; i < this.tabs.length; i++) {
      const raw: string = this.tabs[i].url.trim().toLowerCase();
      const u: string = raw.length > 0 ? raw : '__blank__';
      if (seen.has(u)) {
        dup++;
      } else {
        seen.add(u);
      }
    }
    return dup;
  }

  private menuTitle(): string {
    for (let i = 0; i < this.tabs.length; i++) {
      if (this.tabs[i].id === this.menuTabId) {
        return this.tabs[i].title;
      }
    }
    return '';
  }

  @Builder
  ViewChip(label: string, mode: string) {
    Text(label)
      .fontSize(11)
      .fontWeight(this.viewMode === mode ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.viewMode === mode ? AppColors.TEXT_PRIMARY : 'rgba(255,255,255,0.86)')
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(28)
      .backgroundColor(this.viewMode === mode ? 'rgba(255,255,255,0.84)' : Color.Transparent)
      .borderRadius(9)
      .onClick(() => {
        this.onViewModeChange(mode);
      })
  }

  @Builder
  PreviewCard(tab: TabInfo) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          if (this.snapshots.get(tab.id) !== undefined) {
            Image(this.snapshots.get(tab.id) as image.PixelMap)
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
          } else {
            Column({ space: 6 }) {
              Text(tab.glyph)
                .fontSize(20)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.INK_SOFT)
                .width(42)
                .height(42)
                .textAlign(TextAlign.Center)
                .backgroundColor('rgba(255,255,255,0.68)')
                .borderRadius(13)
              Text(tab.incognito ? '无痕浏览' : (tab.url.length > 0 ? hostOf(tab.url) : '新标签页'))
                .fontSize(10)
                .fontColor(AppColors.INK_MID)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .padding({ left: 8, right: 8 })
            }
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height(140)
        .backgroundColor(tab.color)

        Column({ space: 3 }) {
          Text(tab.title)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(tab.incognito ? ('无痕 · ' + (tab.url.length > 0 ? hostOf(tab.url) : '新标签页')) :
            (tab.url.length > 0 ? tab.url : '新标签页'))
            .fontSize(9)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .height(48)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(255,255,255,0.42)')
      }
      .width('100%')
      .height('100%')
      .onClick(() => {
        this.onSwitch(tab.id);
      })

      Text('✕')
        .fontSize(11)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width(26)
        .height(26)
        .textAlign(TextAlign.Center)
        .backgroundColor('rgba(255,255,255,0.62)')
        .borderRadius(13)
        .margin({ top: 6, right: 6 })
        .onClick(() => {
          this.onCloseTab(tab.id);
        })
    }
    .width('100%')
    .height(188)
    .borderRadius(22)
    .clip(true)
    .border({
      width: tab.id === this.activeTabId ? 1.4 : 0.8,
      color: tab.id === this.activeTabId ? 'rgba(10,132,255,0.88)' : 'rgba(255,255,255,0.44)'
    })
    .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
    .translate({ x: tab.id === this.swipeTabId ? this.swipeOffset : 0 })
    .scale({ x: this.pressedTabId === tab.id ? 0.97 : 1, y: this.pressedTabId === tab.id ? 0.97 : 1 })
    .opacity(this.pressedTabId === tab.id ? 0.9 : 1)
    .animation({ duration: 130, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedTabId = tab.id;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedTabId = 0;
      }
    })
    .gesture(
      GestureGroup(GestureMode.Exclusive,
        LongPressGesture({ repeat: false })
          .onAction(() => {
            hapticTapDefault(24);
            this.onMenuChange(tab.id);
          }),
        PanGesture({ direction: PanDirection.Horizontal, distance: 12 })
          .onActionStart(() => {
            this.swipeTabId = tab.id;
            this.swipeOffset = 0;
          })
          .onActionUpdate((event: GestureEvent) => {
            this.swipeOffset = event.offsetX < 0 ? event.offsetX : 0;
          })
          .onActionEnd(() => {
            const id: number = this.swipeTabId;
            const shouldClose: boolean = this.swipeOffset < -70;
            this.swipeTabId = 0;
            this.swipeOffset = 0;
            if (shouldClose) {
              this.onCloseTab(id);
            }
          })
          .onActionCancel(() => {
            this.swipeTabId = 0;
            this.swipeOffset = 0;
          })
      )
    )
  }

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => {
            this.onMenuChange(0);
            this.onClose();
          } })
          Text('标签页 ' + this.tabs.length.toString())
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          GlassHeaderButton({ label: '◐', color: this.chromeText, textSize: 17, marginRight: 8, accessibility: '新建无痕标签页', onTap: () => { this.onIncognitoTab(); } })
          GlassHeaderButton({ label: '＋', color: this.chromeText, textSize: 18, accessibility: '新建标签页', onTap: () => { this.onNewTab(); } })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Row() {
          Stack() {
            TextInput({ text: this.query, placeholder: '搜索标签页' })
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
        .borderRadius(15)
        .clip(true)
        .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
        .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))
          .width('100%')
          .height(40)
          .padding({ left: 12, right: 12 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })

        Row() {
          Row({ space: 2 }) {
            this.ViewChip('卡片', 'grid')
            this.ViewChip('列表', 'list')
          }
          .width(92)
          .height(34)
          .padding(3)
          .backgroundColor('rgba(255,255,255,0.18)')
          .borderRadius(12)
          Row()
            .layoutWeight(1)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 8 })

        if (this.filtered().length === 0) {
          Column({ space: 6 }) {
            Text('未找到匹配的标签页')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText)
            Text('换个关键词试试')
              .fontSize(11)
              .fontColor(this.chromeSoft)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .padding({ bottom: this.bottomInset })
        } else if (this.viewMode === 'grid') {
          Grid() {
            ForEach(this.filtered(), (tab: TabInfo) => {
              GridItem() {
                this.PreviewCard(tab)
              }
            }, (tab: TabInfo) => tab.id.toString() + '_' + tab.title + '_' + tab.url + '_' + this.snapshotTick.toString())
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 12, bottom: 92 + this.bottomInset })
          .scrollBar(BarState.Off)
        } else {
          Scroll() {
            Column({ space: 10 }) {
              ForEach(this.filtered(), (tab: TabInfo) => {
                Stack() {
                  Row({ space: 12 }) {
                    Row({ space: 12 }) {
                      Text(tab.glyph)
                        .fontSize(17)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .width(38)
                        .height(38)
                        .textAlign(TextAlign.Center)
                        .backgroundColor(tab.color)
                        .borderRadius(12)
                      Column() {
                        Text(tab.title)
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppColors.TEXT_PRIMARY)
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text(tab.incognito ? ('无痕 · ' + (tab.url.length > 0 ? hostOf(tab.url) : '新标签页')) :
                          (tab.url.length > 0 ? hostOf(tab.url) : '新标签页'))
                          .fontSize(10)
                          .fontColor(AppColors.TEXT_SECONDARY)
                          .margin({ top: 3 })
                          .maxLines(1)
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }
                    .layoutWeight(1)
                    .height('100%')
                    .onClick(() => {
                      this.onSwitch(tab.id);
                    })
                    Text('✕')
                      .fontSize(13)
                      .fontColor(AppColors.TEXT_SECONDARY)
                      .width(32)
                      .height(32)
                      .textAlign(TextAlign.Center)
                      .backgroundColor('rgba(255,255,255,0.36)')
                      .borderRadius(16)
                      .onClick(() => {
                        this.onCloseTab(tab.id);
                      })
                  }
                  .width('100%')
                  .height('100%')
                  .padding({ left: 14, right: 12 })
                  .alignItems(VerticalAlign.Center)
                }
                .borderRadius(20)
                .clip(true)
                .border({
                  width: tab.id === this.activeTabId ? 1.4 : 0.8,
                  color: tab.id === this.activeTabId ? 'rgba(10,132,255,0.85)' : 'rgba(255,255,255,0.42)'
                })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
                .width('100%')
                .height(84)
                .translate({ x: tab.id === this.swipeTabId ? this.swipeOffset : 0 })
                .scale({ x: this.pressedTabId === tab.id ? 0.985 : 1, y: this.pressedTabId === tab.id ? 0.985 : 1 })
                .opacity(this.pressedTabId === tab.id ? 0.9 : 1)
                .animation({ duration: 130, curve: Curve.EaseOut })
                .onTouch((event: TouchEvent) => {
                  if (event.type === TouchType.Down) {
                    this.pressedTabId = tab.id;
                  } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                    this.pressedTabId = 0;
                  }
                })
                .gesture(
                  GestureGroup(GestureMode.Exclusive,
                    LongPressGesture({ repeat: false })
                      .onAction(() => {
                        hapticTapDefault(24);
                        this.onMenuChange(tab.id);
                      }),
                    PanGesture({ direction: PanDirection.Horizontal, distance: 12 })
                      .onActionStart(() => {
                        this.swipeTabId = tab.id;
                        this.swipeOffset = 0;
                      })
                      .onActionUpdate((event: GestureEvent) => {
                        this.swipeOffset = event.offsetX < 0 ? event.offsetX : 0;
                      })
                      .onActionEnd(() => {
                        const id: number = this.swipeTabId;
                        const shouldClose: boolean = this.swipeOffset < -80;
                        this.swipeTabId = 0;
                        this.swipeOffset = 0;
                        if (shouldClose) {
                          this.onCloseTab(id);
                        }
                      })
                      .onActionCancel(() => {
                        this.swipeTabId = 0;
                        this.swipeOffset = 0;
                      })
                  )
                )
              }, (tab: TabInfo) => tab.id.toString() + '_' + tab.title + '_' + tab.url)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 92 + this.bottomInset })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .align(Alignment.Top)
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })

      Column() {
        Blank()
        Row() {
          Text('关闭重复' + (this.duplicateCount() > 0 ? ' (' + this.duplicateCount().toString() + ')' : ''))
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.duplicateCount() > 0 ? AppColors.WHITE : 'rgba(255,255,255,0.48)')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(46)
            .scale({ x: this.pressedAction === 'dup' ? 0.94 : 1, y: this.pressedAction === 'dup' ? 0.94 : 1 })
            .opacity(this.pressedAction === 'dup' ? 0.82 : 1)
            .animation({ duration: 110, curve: Curve.EaseOut })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.pressedAction = 'dup';
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.pressedAction = '';
              }
            })
            .onClick(() => {
              hapticTapDefault(24);
              this.onCloseDuplicates();
            })
          Row()
            .width(0.8)
            .height(22)
            .backgroundColor('rgba(255,255,255,0.42)')
          Text('全部关闭')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(46)
            .scale({ x: this.pressedAction === 'all' ? 0.94 : 1, y: this.pressedAction === 'all' ? 0.94 : 1 })
            .opacity(this.pressedAction === 'all' ? 0.82 : 1)
            .animation({ duration: 110, curve: Curve.EaseOut })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.pressedAction = 'all';
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.pressedAction = '';
              }
            })
            .onClick(() => {
              hapticTapDefault(24);
              this.onCloseAll();
            })
        }
        .width('100%')
        .height(48)
        .alignItems(VerticalAlign.Center)
        .borderRadius(24)
        .clip(true)
        .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
        .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
        .shadow({ radius: 26, color: 'rgba(8,16,36,0.22)', offsetX: 0, offsetY: 8 })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16, bottom: 24 + this.bottomInset })
      .hitTestBehavior(HitTestMode.Transparent)

      if (this.menuTabId !== 0) {
        Column() {
          Blank()
          Stack() {
            Column({ space: 8 }) {
              Text(this.menuTitle())
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.TEXT_PRIMARY)
                .width('100%')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .padding({ left: 6, bottom: 2 })
              Row({ space: 8 }) {
                Text('上移')
                  .fontSize(13)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .textAlign(TextAlign.Center)
                  .layoutWeight(1)
                  .height(40)
                  .backgroundColor('rgba(255,255,255,0.46)')
                  .borderRadius(13)
                  .onClick(() => {
                    const id: number = this.menuTabId;
                    this.onMenuChange(0);
                    this.onMove(id, -1);
                  })
                Text('下移')
                  .fontSize(13)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .textAlign(TextAlign.Center)
                  .layoutWeight(1)
                  .height(40)
                  .backgroundColor('rgba(255,255,255,0.46)')
                  .borderRadius(13)
                  .onClick(() => {
                    const id: number = this.menuTabId;
                    this.onMenuChange(0);
                    this.onMove(id, 1);
                  })
                Text('新建')
                  .fontSize(13)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .textAlign(TextAlign.Center)
                  .layoutWeight(1)
                  .height(40)
                  .backgroundColor('rgba(255,255,255,0.46)')
                  .borderRadius(13)
                  .onClick(() => {
                    this.onMenuChange(0);
                    this.onNewTab();
                  })
              }
              .width('100%')
              Text('关闭标签页')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.RED_BRIGHT)
                .width('100%')
                .height(44)
                .textAlign(TextAlign.Center)
                .backgroundColor('rgba(255,255,255,0.46)')
                .borderRadius(14)
                .onClick(() => {
                  const id: number = this.menuTabId;
                  this.onMenuChange(0);
                  this.onCloseTab(id);
                })
              Text('取消')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.ACCENT)
                .width('100%')
                .height(44)
                .textAlign(TextAlign.Center)
                .backgroundColor('rgba(255,255,255,0.72)')
                .borderRadius(14)
                .onClick(() => {
                  this.onMenuChange(0);
                })
            }
            .width('100%')
            .height('100%')
            .padding(14)
            .justifyContent(FlexAlign.Center)
          }
          .borderRadius(24)
          .clip(true)
          .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
          .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
          .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
          .width('100%')
          .height(292)
          .margin({ bottom: 26 + this.bottomInset })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(14,16,28,0.42)')
        .onClick(() => {
          this.onMenuChange(0);
        })
      }
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 })).animation({ duration: 280, curve: Curve.FastOutSlowIn }))
  }
}

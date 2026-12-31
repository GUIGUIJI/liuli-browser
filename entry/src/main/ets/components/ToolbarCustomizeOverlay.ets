import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassMaterial } from '../common/UiMaterials';
import { GlassBackButton } from './GlassBackButton';
import { hapticTapDefault } from '../common/Haptics';

@Component
export struct ToolbarCustomizeOverlay {
  @Prop visibleItems: string[] = [];
  @Prop toolbarOrder: string[] = [];
  @Prop toolbarHidden: string[] = [];
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  @Prop particleCount: number = 24;
  @Prop particleStrength: number = 90;
  onClose: () => void = () => {};
  onReset: () => void = () => {};
  onMove: (key: string, delta: number) => void = () => {};
  onReorder: (from: number, to: number) => void = () => {};
  onSetHidden: (key: string, hidden: boolean) => void = () => {};
  onParticleCountChange: (v: number) => void = () => {};
  onParticleStrengthChange: (v: number) => void = () => {};
  onHaptic: () => void = () => {};
  private dragStartIndex: number = -1;
  private readonly rowHeight: number = 46;
  @State dragKey: string = '';
  @State dragDy: number = 0;
  @State dragTarget: number = -1;
  @State showFx: boolean = false;
  @State pressedReset: boolean = false;
  @State pressedExpand: boolean = false;
  @State pressedRowKey: string = '';

  private beginDrag(item: string): void {
    const idx: number = this.toolbarOrder.indexOf(item);
    if (idx < 0) {
      return;
    }
    this.dragStartIndex = idx;
    this.dragTarget = idx;
    this.dragKey = item;
    this.dragDy = 0;
    this.onHaptic();
  }

  private updateDrag(dy: number): void {
    if (this.dragKey.length === 0 || this.dragStartIndex < 0) {
      return;
    }
    this.dragDy = dy;
    let target: number = this.dragStartIndex + Math.round(dy / this.rowHeight);
    if (target < 0) {
      target = 0;
    }
    if (target > this.toolbarOrder.length - 1) {
      target = this.toolbarOrder.length - 1;
    }
    if (target !== this.dragTarget) {
      this.dragTarget = target;
      this.onHaptic();
    }
  }

  private endDrag(): void {
    const from: number = this.dragStartIndex;
    const to: number = this.dragTarget;
    this.dragStartIndex = -1;
    this.dragKey = '';
    this.dragDy = 0;
    this.dragTarget = -1;
    if (from >= 0 && to >= 0 && from !== to) {
      this.onHaptic();
      this.onReorder(from, to);
    }
  }

  private rowShift(item: string, idx: number): number {
    if (this.dragKey.length === 0 || item === this.dragKey || this.dragStartIndex < 0 || this.dragTarget < 0) {
      return 0;
    }
    if (this.dragTarget > this.dragStartIndex && idx > this.dragStartIndex && idx <= this.dragTarget) {
      return -this.rowHeight;
    }
    if (this.dragTarget < this.dragStartIndex && idx >= this.dragTarget && idx < this.dragStartIndex) {
      return this.rowHeight;
    }
    return 0;
  }

  private itemLabel(key: string): string {
    if (key === 'back') {
      return '后退';
    }
    if (key === 'forward') {
      return '前进';
    }
    if (key === 'address') {
      return '地址栏';
    }
    if (key === 'share') {
      return '分享';
    }
    if (key === 'bookmark') {
      return '书签';
    }
    if (key === 'tabs') {
      return '标签页';
    }
    if (key === 'history') {
      return '历史记录';
    }
    if (key === 'home') {
      return '主页';
    }
    if (key === 'refresh') {
      return '刷新';
    }
    if (key === 'downloads') {
      return '下载';
    }
    if (key === 'tools') {
      return '网页工具';
    }
    if (key === 'settings') {
      return '设置';
    }
    return '回到顶部';
  }

  private isOff(key: string): boolean {
    return key !== 'address' && this.toolbarHidden.indexOf(key) >= 0;
  }

  @Builder
  SliderIcon(size: number, color: string) {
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
  ItemIcon(item: string) {
    if (item === 'address') {
      Row() {
      }
      .width(22)
      .height(22)
    } else if (item === 'back') {
      SymbolGlyph($r('sys.symbol.chevron_left'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'forward') {
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'share') {
      SymbolGlyph($r('sys.symbol.share'))
        .fontSize(17)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'bookmark') {
      SymbolGlyph($r('sys.symbol.bookmark'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'tabs') {
      SymbolGlyph($r('sys.symbol.square_on_square'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'history') {
      SymbolGlyph($r('sys.symbol.clock'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'home') {
      SymbolGlyph($r('sys.symbol.house'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'refresh') {
      SymbolGlyph($r('sys.symbol.arrow_clockwise'))
        .fontSize(18)
        .fontColor([this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)'])
    } else if (item === 'downloads') {
      Text('↓')
        .fontSize(19)
        .fontColor(this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)')
    } else if (item === 'tools') {
      Text('Aa')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)')
    } else if (item === 'settings') {
      this.SliderIcon(18, this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)')
    } else {
      Text('↑')
        .fontSize(18)
        .fontColor(this.isOff(item) ? 'rgba(23,34,59,0.36)' : 'rgba(23,34,59,0.72)')
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('工具栏设置')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('重置')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.WHITE)
            .width(52)
            .height(40)
            .textAlign(TextAlign.Center)
            .scale({ x: this.pressedReset ? 0.92 : 1, y: this.pressedReset ? 0.92 : 1 })
            .opacity(this.pressedReset ? 0.7 : 1)
            .animation({ duration: 110, curve: Curve.EaseOut })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.pressedReset = true;
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.pressedReset = false;
              }
            })
            .onClick(() => {
              hapticTapDefault(22);
              this.onReset();
            })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Text('长按拖动左侧手柄调整顺序，开关控制显示或隐藏。')
          .fontSize(11)
          .fontColor(this.chromeSoft)
          .lineHeight(16)
          .width('100%')
          .padding({ left: 20, right: 20, bottom: 8 })
          .textAlign(TextAlign.Start)

        List() {
          ForEach(this.toolbarOrder, (item: string, idx: number) => {
            ListItem() {
              Row({ space: 6 }) {
                Text('⋮⋮')
                  .fontSize(15)
                  .fontColor('rgba(23,34,59,0.34)')
                  .width(26)
                  .height(34)
                  .textAlign(TextAlign.Center)
                  .accessibilityText('拖动调整顺序')
                  .gesture(
                    PanGesture({ fingers: 1, direction: PanDirection.Vertical, distance: 1 })
                      .onActionStart(() => {
                        this.beginDrag(item);
                      })
                      .onActionUpdate((event: GestureEvent) => {
                        this.updateDrag(event.offsetY);
                      })
                      .onActionEnd(() => {
                        this.endDrag();
                      })
                      .onActionCancel(() => {
                        this.endDrag();
                      })
                  )
                Row() {
                  this.ItemIcon(item)
                }
                .width(24)
                .height(22)
                .justifyContent(FlexAlign.Center)

                Text(this.itemLabel(item))
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.isOff(item) ? 'rgba(23,34,59,0.46)' : AppColors.TEXT_PRIMARY)
                  .layoutWeight(1)
                if (item === 'address') {
                  Text('固定')
                    .fontSize(11)
                    .fontColor('rgba(23,34,59,0.50)')
                    .padding({ right: 4 })
                } else {
                  Toggle({ type: ToggleType.Switch, isOn: !this.isOff(item) })
                    .selectedColor(AppColors.BLUE_GRAY)
                    .unselectedColor('rgba(120,130,150,0.28)')
                    .onChange((isOn: boolean) => {
                      const shouldHide: boolean = !isOn;
                      if (shouldHide !== this.isOff(item)) {
                        this.onSetHidden(item, shouldHide);
                      }
                    })
                }
              }
              .width('100%')
              .height(46)
              .padding({ left: 8, right: 12 })
              .alignItems(VerticalAlign.Center)
              .backgroundColor(this.dragKey === item ? 'rgba(255,255,255,0.68)' : 'rgba(255,255,255,0.34)')
              .borderRadius({
                topLeft: idx === 0 && this.dragKey !== item ? 22 : 0,
                topRight: idx === 0 && this.dragKey !== item ? 22 : 0,
                bottomLeft: idx === this.toolbarOrder.length - 1 && this.dragKey !== item ? 22 : 0,
                bottomRight: idx === this.toolbarOrder.length - 1 && this.dragKey !== item ? 22 : 0
              })
              .scale({
                x: this.dragKey === item ? 1.015 : (this.pressedRowKey === item ? 0.985 : 1),
                y: this.dragKey === item ? 1.015 : (this.pressedRowKey === item ? 0.985 : 1)
              })
              .opacity(this.dragKey === item ? 1 : (this.pressedRowKey === item ? 0.9 : 1))
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  this.pressedRowKey = item;
                } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                  if (this.pressedRowKey === item) {
                    this.pressedRowKey = '';
                  }
                }
              })
              .shadow(this.dragKey === item ?
                { radius: 20, color: 'rgba(8,16,36,0.22)', offsetX: 0, offsetY: 8 } :
                { radius: 0, color: 'rgba(8,16,36,0.0)', offsetX: 0, offsetY: 0 })
              .zIndex(this.dragKey === item ? 20 : 1)
              .translate({
                y: this.dragKey === item ? this.dragDy : this.rowShift(item, idx)
              })
              .animation({
                duration: this.dragKey === item ? 0 : 260,
                curve: Curve.FastOutSlowIn
              })
            }
          }, (item: string, idx: number) => item + '_' + idx.toString())

          ListItem() {
            Column() {
              // 加载动效折叠卡片
              Column() {
                Row() {
                  Text('加载动效')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .layoutWeight(1)
                  Text('粒子 ' + this.particleCount.toString() + ' 个 · ' + this.particleStrength.toString() + '%')
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_SECONDARY)
                }
                .width('100%')
                .height(48)
                .padding({ left: 14, right: 14 })
                .scale({ x: this.pressedExpand ? 0.985 : 1, y: this.pressedExpand ? 0.985 : 1 })
                .opacity(this.pressedExpand ? 0.86 : 1)
                .animation({ duration: 110, curve: Curve.EaseOut })
                .onTouch((event: TouchEvent) => {
                  if (event.type === TouchType.Down) {
                    this.pressedExpand = true;
                  } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                    this.pressedExpand = false;
                  }
                })
                .onClick(() => {
                  hapticTapDefault(20);
                  this.showFx = !this.showFx;
                })
                if (this.showFx) {
                  Divider()
                    .strokeWidth(0.6)
                    .color('rgba(255,255,255,0.46)')
                    .margin({ left: 14, right: 14 })
                  Column() {
                    Row() {
                      Text('粒子数量')
                        .fontSize(13)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .layoutWeight(1)
                      Text(this.particleCount.toString() + ' 个')
                        .fontSize(12)
                        .fontColor(AppColors.TEXT_SECONDARY)
                    }
                    .width('100%')
                    Slider({
                      value: this.particleCount,
                      min: 8,
                      max: 60,
                      step: 1,
                      style: SliderStyle.OutSet
                    })
                      .width('100%')
                      .selectedColor(AppColors.ACCENT)
                      .trackColor('rgba(20,23,31,0.16)')
                      .blockColor(AppColors.WHITE)
                      .onChange((value: number, mode: SliderChangeMode) => {
                        if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                          this.onParticleCountChange(Math.round(value));
                        }
                      })
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 8, bottom: 4 })
                  .alignItems(HorizontalAlign.Start)

                  Divider()
                    .strokeWidth(0.6)
                    .color('rgba(255,255,255,0.46)')
                    .margin({ left: 14, right: 14 })

                  Column() {
                    Row() {
                      Text('粒子强度')
                        .fontSize(13)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .layoutWeight(1)
                      Text(this.particleStrength.toString() + '%')
                        .fontSize(12)
                        .fontColor(AppColors.TEXT_SECONDARY)
                    }
                    .width('100%')
                    Slider({
                      value: this.particleStrength,
                      min: 20,
                      max: 220,
                      step: 5,
                      style: SliderStyle.OutSet
                    })
                      .width('100%')
                      .selectedColor(AppColors.ACCENT)
                      .trackColor('rgba(20,23,31,0.16)')
                      .blockColor(AppColors.WHITE)
                      .onChange((value: number, mode: SliderChangeMode) => {
                        if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                          this.onParticleStrengthChange(Math.round(value));
                        }
                      })
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                  .alignItems(HorizontalAlign.Start)
                }
              }
              .width('100%')
              .borderRadius(22)
              .clip(true)
              .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
              .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
              .margin({ top: 12 })
            }
            .width('100%')
            .padding({ bottom: 100 })
          }
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .sticky(StickyStyle.None)
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })

      // 悬浮预览工具栏
      Column() {
        Stack() {
          Row() {
            ForEach(this.visibleItems, (item: string) => {
              if (item === 'address') {
                Row() {
                  Text('地址栏')
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.INK)
                }
                .layoutWeight(1.4)
                .height(42)
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
              } else {
                Row() {
                  this.ItemIcon(item)
                }
                .layoutWeight(1)
                .height(42)
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
              }
            }, (item: string) => 'preview_' + item)
          }
          .width('100%')
          .height('100%')
          .padding({ left: 8, right: 6 })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .height(58)
        .borderRadius(29)
        .clip(true)
        .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
        .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))
        .shadow({ radius: 26, color: 'rgba(8,16,36,0.22)', offsetX: 0, offsetY: 8 })
        .hitTestBehavior(HitTestMode.None)
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 12 })
      .hitTestBehavior(HitTestMode.None)
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 })).animation({ duration: 420, curve: Curve.FastOutSlowIn }))
  }
}

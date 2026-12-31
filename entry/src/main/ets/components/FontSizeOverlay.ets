import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';

@Component
export struct FontSizeOverlay {
  @Prop fontFollowSystem: boolean = false;
  @Prop zoomValue: number = 100;
  @Prop exceptions: string[] = [];
  @Prop exceptionInput: string = '';
  @Prop showExceptionInput: boolean = false;
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeMuted: string = '';
  onClose: () => void = () => {};
  onToggleFollow: (on: boolean) => void = () => {};
  onZoomChange: (value: number, save: boolean) => void = () => {};
  onToggleExceptionInput: () => void = () => {};
  onExceptionInputChange: (v: string) => void = () => {};
  onAddException: () => void = () => {};
  onRemoveException: (host: string) => void = () => {};

  private zoom(): number {
    return Math.round(this.zoomValue);
  }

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
          Text('字体大小')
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

        Scroll() {
          Column({ space: 18 }) {
            Column() {
              Row() {
                Text('跟随系统字体大小')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: this.fontFollowSystem })
                  .selectedColor(AppColors.BLUE_GRAY)
                  .unselectedColor('rgba(120,130,150,0.28)')
                  .onChange((isOn: boolean) => {
                    this.onToggleFollow(isOn);
                  })
              }
              .width('100%')
              .height(54)
              .padding({ left: 16, right: 16 })

              Divider()
                .strokeWidth(0.6)
                .color('rgba(20,23,31,0.12)')
                .margin({ left: 16, right: 16 })

              Column() {
                Text('字体大小')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')

                Row({ space: 12 }) {
                  Text(this.zoom().toString() + '%')
                    .fontSize(15)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .width(46)
                  Slider({
                    value: this.fontFollowSystem ? this.zoom() : this.zoomValue,
                    min: 85,
                    max: 200,
                    step: 1,
                    style: SliderStyle.OutSet
                  })
                    .layoutWeight(1)
                    .selectedColor(AppColors.ACCENT)
                    .trackColor('rgba(20,23,31,0.16)')
                    .blockColor(AppColors.WHITE)
                    .enabled(!this.fontFollowSystem)
                    .onChange((value: number, mode: SliderChangeMode) => {
                      if (this.fontFollowSystem) {
                        return;
                      }
                      const v: number = Math.round(value);
                      if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                        this.onZoomChange(v, true);
                      } else {
                        this.onZoomChange(v, false);
                      }
                    })
                }
                .width('100%')
                .margin({ top: 8 })

                Column() {
                  Text('心随飞鸟过寒沙，两岸沿江曲又斜。')
                    .fontSize(Math.round(15 * this.zoom() / 100))
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .width('100%')
                }
                .width('100%')
                .padding(14)
                .borderRadius(12)
                .backgroundColor('rgba(20,23,31,0.05)')
                .margin({ top: 10 })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 12, bottom: 16 })
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .borderRadius(22)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Column({ space: 8 }) {
              Text('例外')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.chromeMuted)
                .width('100%')
                .padding({ left: 8 })

              Column() {
                Row() {
                  Text('添加例外网站')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .layoutWeight(1)
                  Text(this.showExceptionInput ? '收起' : '+')
                    .fontSize(18)
                    .fontColor(AppColors.TEXT_SECONDARY)
                }
                .width('100%')
                .height(52)
                .padding({ left: 16, right: 16 })
                .onClick(() => {
                  this.onToggleExceptionInput();
                })

                if (this.showExceptionInput) {
                  Divider()
                    .strokeWidth(0.6)
                    .color('rgba(20,23,31,0.12)')
                    .margin({ left: 16, right: 16 })
                  Row({ space: 8 }) {
                    TextInput({ text: this.exceptionInput, placeholder: 'example.com' })
                    .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
                      .fontSize(14)
                      .layoutWeight(1)
                      .height(40)
                      .backgroundColor('rgba(20,23,31,0.06)')
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .onChange((v: string) => {
                        this.onExceptionInputChange(v);
                      })
                    Text('添加')
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(AppColors.WHITE)
                      .backgroundColor(AppColors.ACCENT)
                      .padding({ left: 14, right: 14, top: 9, bottom: 9 })
                      .borderRadius(10)
                      .onClick(() => {
                        this.onAddException();
                      })
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, bottom: 14 })
                }

                ForEach(this.exceptions, (h: string) => {
                  Divider()
                    .strokeWidth(0.6)
                    .color('rgba(20,23,31,0.12)')
                    .margin({ left: 16, right: 16 })
                  Row() {
                    Column() {
                      Text(h)
                        .fontSize(14)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text('不应用字体缩放')
                        .fontSize(10)
                        .fontColor(AppColors.TEXT_SECONDARY)
                        .margin({ top: 2 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    Text('删除')
                      .fontSize(12)
                      .fontColor(AppColors.WARNING)
                      .padding({ left: 10, top: 10, bottom: 10 })
                      .onClick(() => {
                        this.onRemoveException(h);
                      })
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                }, (h: string) => h)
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
          .alignItems(HorizontalAlign.Center)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 36 })).animation({ duration: 420, curve: Curve.FastOutSlowIn }))
  }
}

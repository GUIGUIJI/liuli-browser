import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassButtonMaterial } from '../common/UiMaterials';
import { hapticTapDefault } from '../common/Haptics';

@Component
export struct GlassHeaderButton {
  @Prop label: string = '';
  @Prop useSymbol: boolean = false;
  @Prop symbol: Resource = $r('sys.symbol.arrow_clockwise');
  @Prop color: string = AppColors.TEXT_PRIMARY;
  @Prop symbolSize: number = 18;
  @Prop textSize: number = 11;
  @Prop marginRight: number = 0;
  @Prop accessibility: string = '';
  onTap: () => void = () => {};
  @State pressed: boolean = false;

  build() {
    Stack() {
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
        if (this.useSymbol) {
          SymbolGlyph(this.symbol)
            .fontSize(this.symbolSize)
            .fontWeight(FontWeight.Medium)
            .fontColor([this.color])
        } else {
          Text(this.label)
            .fontSize(this.textSize)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.color)
        }
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor('rgba(255,255,255,0.42)')
      .border({ width: 0.8, color: 'rgba(20,32,60,0.16)' })
      .systemMaterial(glassButtonMaterial())
      .shadow({ radius: 8, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: 2 })
    }
    .width(40)
    .height(40)
    .borderRadius(20)
    .margin({ right: this.marginRight })
    .responseRegion({ x: '-5%', y: '-5%', width: '110%', height: '110%' })
    .shadow({ radius: 22, color: 'rgba(8,16,36,0.16)', offsetX: 0, offsetY: 8 })
    .scale({ x: this.pressed ? 0.95 : 1, y: this.pressed ? 0.95 : 1 })
    .opacity(this.pressed ? 0.86 : 1)
    .accessibilityText(this.accessibility.length > 0 ? this.accessibility : (this.useSymbol ? '按钮' : this.label))
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false;
      }
    })
    .onClick(() => {
      hapticTapDefault(22);
      this.onTap();
    })
  }
}

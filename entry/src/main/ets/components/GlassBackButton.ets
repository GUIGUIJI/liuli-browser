import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassButtonMaterial } from '../common/UiMaterials';
import { hapticTapDefault } from '../common/Haptics';

@Component
export struct GlassBackButton {
  @Prop color: string = AppColors.TEXT_PRIMARY;
  onBack: () => void = () => {};

  build() {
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
            .fontColor([this.color])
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
      .accessibilityText('返回')
      .onClick(() => {
        hapticTapDefault(20);
        this.onBack();
      })
    }
    .width(40)
    .height(40)
    .borderRadius(20)
    .responseRegion({ x: '-5%', y: '-5%', width: '110%', height: '110%' })
    .shadow({ radius: 22, color: 'rgba(8,16,36,0.16)', offsetX: 0, offsetY: 8 })
  }
}

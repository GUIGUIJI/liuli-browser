import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';

@Component
export struct OptionSheet {
  @Prop title: string = '';
  @Prop options: string[] = [];
  @Prop current: string = '';
  @Prop bottomInset: number = 0;
  onPick: (label: string) => void = () => {};
  onDismiss: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(14,16,28,0.48)')
      .onClick(() => {
        this.onDismiss();
      })
      .transition(TransitionEffect.OPACITY.animation({ duration: 200, curve: Curve.EaseOut }))

      Column({ space: 0 }) {
        Text(this.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .padding({ left: 6, top: 4, bottom: 8 })
        ForEach(this.options, (label: string, idx: number) => {
          if (idx > 0) {
            Divider()
              .strokeWidth(0.6)
              .color('rgba(20,23,31,0.12)')
              .margin({ left: 6, right: 6 })
          }
          Row() {
            Text(label)
              .fontSize(14)
              .fontColor(AppColors.TEXT_PRIMARY)
              .layoutWeight(1)
            if (this.current === label) {
              Text('✓')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.ACCENT)
            }
          }
          .width('100%')
          .height(48)
          .padding({ left: 6, right: 6 })
          .onClick(() => {
            this.onPick(label);
          })
        }, (label: string, idx: number) => label + '_' + idx.toString())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 18 + this.bottomInset })
      .borderRadius({ topLeft: 28, topRight: 28, bottomLeft: 0, bottomRight: 0 })
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
      .transition(TransitionEffect.translate({ y: 80 }).combine(TransitionEffect.OPACITY).animation({ duration: 300, curve: Curve.FastOutSlowIn }))
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
  }
}

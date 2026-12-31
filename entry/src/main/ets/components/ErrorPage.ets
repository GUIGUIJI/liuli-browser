import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';

@Component
export struct ErrorPage {
  @Prop message: string = '';
  @Prop hidden: boolean = false;
  onRetry: () => void = () => {};

  build() {
    Column() {
      Stack() {
        Column({ space: 10 }) {
          Text('!')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.WHITE)
            .width(52)
            .height(52)
            .textAlign(TextAlign.Center)
            .backgroundColor(AppColors.ACCENT)
            .borderRadius(26)
          Text('网页加载失败')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .margin({ top: 4 })
          Text(this.message)
            .fontSize(12)
            .fontColor(AppColors.TEXT_SECONDARY)
            .textAlign(TextAlign.Center)
            .maxLines(4)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text('重试')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.WHITE)
            .textAlign(TextAlign.Center)
            .width(132)
            .height(42)
            .backgroundColor(AppColors.ACCENT)
            .borderRadius(14)
            .margin({ top: 8 })
            .onClick(() => {
              this.onRetry();
            })
        }
        .width('100%')
        .height('100%')
        .padding(22)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
      .borderRadius(26)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .width('84%')
      .height(286)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('rgba(18,20,34,0.30)')
    .visibility(this.hidden ? Visibility.Hidden : Visibility.Visible)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 12 })).animation({ duration: 240, curve: Curve.FastOutSlowIn }))
  }
}

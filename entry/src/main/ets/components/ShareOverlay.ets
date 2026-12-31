import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';

@Component
export struct ShareOverlay {
  @Prop bottomInset: number = 0;
  onCopyLink: () => void = () => {};
  onAddBookmark: () => void = () => {};
  onCancel: () => void = () => {};

  build() {
    Column() {
      Blank()
      Stack() {
        Column({ space: 8 }) {
          Text('分享')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .padding({ left: 6, bottom: 6 })
          Row({ space: 10 }) {
            Text('复制链接')
              .fontSize(13)
              .fontColor(AppColors.TEXT_PRIMARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(46)
              .backgroundColor('rgba(255,255,255,0.46)')
              .borderRadius(14)
              .onClick(() => {
                this.onCopyLink();
              })
            Text('添加书签')
              .fontSize(13)
              .fontColor(AppColors.TEXT_PRIMARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(46)
              .backgroundColor('rgba(255,255,255,0.46)')
              .borderRadius(14)
              .onClick(() => {
                this.onAddBookmark();
              })
          }
          .width('100%')
          Text('取消')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.ACCENT)
            .width('100%')
            .height(48)
            .textAlign(TextAlign.Center)
            .backgroundColor('rgba(255,255,255,0.72)')
            .borderRadius(16)
            .onClick(() => {
              this.onCancel();
            })
        }
        .width('100%')
        .height('100%')
        .padding(14)
      }
      .borderRadius(28)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
      .width('100%')
      .height(184)
      .margin({ bottom: 26 + this.bottomInset })
      .transition(TransitionEffect.translate({ y: 60 }).combine(TransitionEffect.OPACITY).animation({ duration: 300, curve: Curve.FastOutSlowIn }))
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14 })
    .backgroundColor('rgba(14,16,28,0.54)')
    .transition(TransitionEffect.OPACITY.animation({ duration: 220, curve: Curve.EaseOut }))
  }
}

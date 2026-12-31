import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';

@Component
export struct BookmarkEditOverlay {
  @Prop oldUrl: string = '';
  @Prop bookmarkName: string = '';
  @Prop bookmarkUrl: string = '';
  @Prop keyboardHeight: number = 0;
  @Prop bottomInset: number = 0;
  onNameChange: (v: string) => void = () => {};
  onUrlChange: (v: string) => void = () => {};
  onOpen: () => void = () => {};
  onMoveUp: () => void = () => {};
  onMoveDown: () => void = () => {};
  onDelete: () => void = () => {};
  onCancel: () => void = () => {};
  onSave: () => void = () => {};
  onDismissKeyboard: () => void = () => {};

  build() {
    Stack() {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(14,16,28,0.54)')
      .onClick(() => {
        this.onDismissKeyboard();
      })
      Column() {
        Column() {
        }
        .width('100%')
        .layoutWeight(1)
        .onClick(() => {
          this.onDismissKeyboard();
        })
        Stack() {
        Column({ space: 10 }) {
          Text(this.oldUrl.length > 0 ? '编辑书签' : '新建书签')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
          TextInput({ text: this.bookmarkName, placeholder: '书签名称' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
            .fontSize(14)
            .height(42)
            .backgroundColor('rgba(255,255,255,0.72)')
            .borderRadius(14)
            .onChange((v: string) => {
              this.onNameChange(v);
            })
          TextInput({ text: this.bookmarkUrl, placeholder: '网址' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
            .fontSize(13)
            .height(42)
            .backgroundColor('rgba(255,255,255,0.72)')
            .borderRadius(14)
            .onChange((v: string) => {
              this.onUrlChange(v);
            })
          Row({ space: 8 }) {
            if (this.oldUrl.length > 0) {
              Text('打开')
                .fontSize(12)
                .fontColor(AppColors.ACCENT)
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .height(36)
                .backgroundColor('rgba(255,255,255,0.46)')
                .borderRadius(12)
                .onClick(() => {
                  this.onOpen();
                })
            }
            Text('上移')
              .fontSize(12)
              .fontColor(AppColors.TEXT_PRIMARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(36)
              .backgroundColor('rgba(255,255,255,0.46)')
              .borderRadius(12)
              .onClick(() => {
                this.onMoveUp();
              })
            Text('下移')
              .fontSize(12)
              .fontColor(AppColors.TEXT_PRIMARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(36)
              .backgroundColor('rgba(255,255,255,0.46)')
              .borderRadius(12)
              .onClick(() => {
                this.onMoveDown();
              })
            Text('删除')
              .fontSize(12)
              .fontColor(AppColors.RED_BRIGHT)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(36)
              .backgroundColor('rgba(255,255,255,0.46)')
              .borderRadius(12)
              .onClick(() => {
                this.onDelete();
              })
          }
          .width('100%')
          Row({ space: 10 }) {
            Text('取消')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(42)
              .backgroundColor('rgba(255,255,255,0.50)')
              .borderRadius(14)
              .onClick(() => {
                this.onCancel();
              })
            Text('保存')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WHITE)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(42)
              .backgroundColor(AppColors.ACCENT)
              .borderRadius(14)
              .onClick(() => {
                this.onSave();
              })
          }
          .width('100%')
        }
        .width('100%')
        .height('100%')
        .padding(14)
        .justifyContent(FlexAlign.Center)
      }
      .borderRadius(26)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
      .width('100%')
      .height(292)
        .margin({ bottom: this.keyboardHeight > 0 ? this.keyboardHeight + 12 : 26 + this.bottomInset })
        .animation({ duration: 220, curve: Curve.EaseOut })
        .transition(TransitionEffect.translate({ y: 60 }).combine(TransitionEffect.OPACITY).animation({ duration: 300, curve: Curve.FastOutSlowIn }))
      }
      .width('100%')
      .height('100%')
      .padding({ left: 14, right: 14 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 220, curve: Curve.EaseOut }))
  }
}

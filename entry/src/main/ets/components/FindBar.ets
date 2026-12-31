import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';

@Component
export struct FindBar {
  @Prop query: string = '';
  @Prop status: string = '';
  onQueryChange: (v: string) => void = () => {};
  onStep: (delta: number) => void = () => {};
  onClose: () => void = () => {};

  build() {
    Row({ space: 6 }) {
      TextInput({ text: this.query, placeholder: '在页面中查找' })
      .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
        .id('findBarInput')
        .fontSize(13)
        .fontColor(AppColors.TEXT_PRIMARY)
        .placeholderColor(AppColors.MUTED)
        .backgroundColor(Color.Transparent)
        .layoutWeight(1)
        .height(38)
        .padding({ left: 4, right: 4 })
        .onChange((v: string) => {
          this.onQueryChange(v);
        })
      if (this.status.length > 0) {
        Text(this.status)
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .maxLines(1)
      }
      Text('↑')
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width(30)
        .height(34)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.onStep(-1);
        })
      Text('↓')
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width(30)
        .height(34)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.onStep(1);
        })
      Text('✕')
        .fontSize(13)
        .fontColor(AppColors.TEXT_SECONDARY)
        .width(30)
        .height(34)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.onClose();
        })
    }
    .width('100%')
    .height(48)
    .padding({ left: 12, right: 6 })
    .borderRadius(24)
    .clip(true)
    .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
    .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
    .shadow({ radius: 26, color: 'rgba(8,16,36,0.22)', offsetX: 0, offsetY: 8 })
  }
}

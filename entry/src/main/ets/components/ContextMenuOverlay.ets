import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial } from '../common/UiMaterials';
import { hostOf } from '../common/BrowserUtils';

@Component
export struct ContextMenuOverlay {
  @Prop kind: string = '';
  @Prop link: string = '';
  @Prop image: string = '';
  @Prop text: string = '';
  @Prop bottomInset: number = 0;
  onClose: () => void = () => {};
  onOpenLink: (url: string, activate: boolean) => void = () => {};
  onCopyLink: (url: string) => void = () => {};
  onSaveImage: () => void = () => {};
  onCopyImage: (url: string) => void = () => {};
  onCopyText: (text: string) => void = () => {};

  @Builder
  ActionRow(label: string, hint: string, onTap: () => void) {
    Row() {
      Column() {
        Text(label)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        if (hint.length > 0) {
          Text(hint)
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 2 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(54)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      onTap();
    })
  }

  @Builder
  RowDivider() {
    Divider()
      .strokeWidth(0.6)
      .color('rgba(255,255,255,0.46)')
      .margin({ left: 14, right: 14 })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(14,16,28,0.54)')
      .onClick(() => {
        this.onClose();
      })
      .transition(TransitionEffect.OPACITY.animation({ duration: 200, curve: Curve.EaseOut }))

      Column({ space: 10 }) {
        Column() {
          Row() {
            Text(this.kind === 'link' ? '链接' : (this.kind === 'image' ? '图片' : '选中的文字'))
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_SECONDARY)
              .layoutWeight(1)
            Text('关闭')
              .fontSize(12)
              .fontColor(AppColors.ACCENT)
              .padding({ left: 12, top: 4, bottom: 4 })
              .onClick(() => {
                this.onClose();
              })
          }
          .width('100%')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })

          if (this.kind === 'link') {
            Text(this.link)
              .fontSize(11)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 8, right: 8, bottom: 6 })
          } else if (this.kind === 'image') {
            Text(this.image)
              .fontSize(11)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 8, right: 8, bottom: 6 })
          } else {
            Text(this.text)
              .fontSize(12)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 8, right: 8, bottom: 6 })
          }

          if (this.kind === 'link') {
            this.ActionRow('在新标签页打开', hostOf(this.link), () => {
              this.onOpenLink(this.link, true);
            })
            this.RowDivider()
            this.ActionRow('在后台标签页打开', '保持当前页面不变', () => {
              this.onOpenLink(this.link, false);
            })
            this.RowDivider()
            this.ActionRow('复制链接', this.link, () => {
              this.onCopyLink(this.link);
            })
          } else if (this.kind === 'image') {
            this.ActionRow('在新标签页打开图片', hostOf(this.image), () => {
              this.onOpenLink(this.image, true);
            })
            this.RowDivider()
            this.ActionRow('保存图片', '保存到应用文件目录', () => {
              this.onSaveImage();
            })
            this.RowDivider()
            this.ActionRow('复制图片地址', this.image, () => {
              this.onCopyImage(this.image);
            })
          } else {
            this.ActionRow('复制文字', '', () => {
              this.onCopyText(this.text);
            })
          }
        }
        .width('100%')
        .padding(10)
        .borderRadius(26)
        .clip(true)
        .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
        .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THICK))
        .shadow({ radius: 28, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: 9 })
      }
      .width('100%')
      .padding({ left: 14, right: 14 })
      .transition(TransitionEffect.translate({ y: 80 }).combine(TransitionEffect.OPACITY).animation({ duration: 300, curve: Curve.FastOutSlowIn }))
      .margin({ bottom: 22 + this.bottomInset })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
  }
}

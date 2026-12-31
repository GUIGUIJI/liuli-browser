import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial } from '../common/UiMaterials';
import { APP_VERSION_LABEL } from '../common/AppMeta';

interface AppIconChoice {
  key: string;
  name: string;
  res: Resource;
}

@Component
export struct AboutSettingsPage {
  @Prop appIconStyle: string = 'flow_ring';
  onSetAppIcon: (style: string) => void = () => {};

  private iconChoices(): AppIconChoice[] {
    return [
      { key: 'flow_ring', name: '流光环', res: $r('app.media.icon') },
      { key: 'glass_l', name: '玻璃 L', res: $r('app.media.alt_icon_glass_l') },
      { key: 'prism_window', name: '折光窗口', res: $r('app.media.alt_icon_prism_window') },
      { key: 'flow_lens', name: '流波镜', res: $r('app.media.alt_icon_flow_lens') },
      { key: 'glass_orb', name: '玻璃棱镜', res: $r('app.media.alt_icon_glass_orb') }
    ];
  }

  private currentIconRes(): Resource {
    if (this.appIconStyle === 'glass_l') {
      return $r('app.media.alt_icon_glass_l');
    }
    if (this.appIconStyle === 'prism_window') {
      return $r('app.media.alt_icon_prism_window');
    }
    if (this.appIconStyle === 'flow_lens') {
      return $r('app.media.alt_icon_flow_lens');
    }
    if (this.appIconStyle === 'glass_orb') {
      return $r('app.media.alt_icon_glass_orb');
    }
    return $r('app.media.icon');
  }

  build() {
    Column({ space: 12 }) {
      Column() {
        Image(this.currentIconRes())
          .width(96)
          .height(96)
          .borderRadius(22)
          .objectFit(ImageFit.Cover)
          .shadow({ radius: 22, color: 'rgba(24,16,20,0.22)', offsetX: 0, offsetY: 9 })
        Text('流璃浏览器')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 12 })
        Text('Liuli Browser')
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 2 })
        Text(APP_VERSION_LABEL)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_SECONDARY)
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .backgroundColor('rgba(255,255,255,0.50)')
          .border({ width: 0.7, color: 'rgba(255,255,255,0.72)' })
          .borderRadius(11)
          .margin({ top: 8 })
        Text('把光装进浏览器')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.INK_MID)
          .margin({ top: 10 })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 18 })
      .borderRadius(24)
      .border({ width: 0.9, color: 'rgba(20,32,60,0.12)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
      .shadow({ radius: 28, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: 9 })

      Column() {
        Text('应用图标')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .padding({ left: 5, bottom: 8 })

        Row({ space: 2 }) {
          ForEach(this.iconChoices(), (item: AppIconChoice) => {
            Column({ space: 5 }) {
              Image(item.res)
                .width(46)
                .height(46)
                .borderRadius(11)
                .objectFit(ImageFit.Cover)
                .scale({
                  x: this.appIconStyle === item.key ? 1.06 : 1,
                  y: this.appIconStyle === item.key ? 1.06 : 1
                })
                .translate({ y: this.appIconStyle === item.key ? -3 : 0 })
                .shadow({
                  radius: this.appIconStyle === item.key ? 16 : 9,
                  color: this.appIconStyle === item.key ? 'rgba(30,22,24,0.26)' : 'rgba(30,22,24,0.16)',
                  offsetX: 0,
                  offsetY: this.appIconStyle === item.key ? 8 : 4
                })
              Text(item.name)
                .fontSize(10)
                .fontWeight(this.appIconStyle === item.key ? FontWeight.Bold : FontWeight.Regular)
                .fontColor(this.appIconStyle === item.key ? AppColors.INK : AppColors.TEXT_SECONDARY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Row() {
              }
                .width(14)
                .height(3)
                .borderRadius(2)
                .backgroundColor(AppColors.INK)
                .opacity(this.appIconStyle === item.key ? 1 : 0)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .padding({ top: 4, bottom: 2 })
            .onClick(() => {
              this.onSetAppIcon(item.key);
            })
          }, (item: AppIconChoice) => item.key)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      }
      .width('100%')
      .padding({ left: 10, right: 10, top: 14, bottom: 12 })
      .borderRadius(24)
      .border({ width: 0.9, color: 'rgba(20,32,60,0.12)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
      .shadow({ radius: 28, color: 'rgba(8,16,36,0.24)', offsetX: 0, offsetY: 9 })
    }
    .width('100%')
  }
}

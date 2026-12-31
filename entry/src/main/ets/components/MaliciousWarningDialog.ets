import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';

@Component
export struct MaliciousWarningDialog {
  @Prop host: string = '';
  @Prop url: string = '';
  @Prop reason: string = '';
  onBack: () => void = () => {};
  onContinue: () => void = () => {};
  onWhitelist: () => void = () => {};

  build() {
    Stack() {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(8,12,24,0.46)')
      .backdropBlur(24)
      .hitTestBehavior(HitTestMode.Block)

      Column({ space: 14 }) {
        Text('⚠️')
          .fontSize(36)
        Text('该网址可能不安全')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
        Text(this.host)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.Center)
        Text(this.reason)
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .textAlign(TextAlign.Center)
        Text('该网址命中恶意网址规则，可能诱导输入账号密码或下载风险文件。如非你主动确认的目标，建议返回。')
          .fontSize(12)
          .lineHeight(19)
          .fontColor(AppColors.TEXT_SECONDARY)
          .textAlign(TextAlign.Center)
        Row({ space: 10 }) {
          Button('返回安全页面', { type: ButtonType.Capsule, stateEffect: true })
            .layoutWeight(1)
            .height(44)
            .fontSize(14)
            .fontColor(AppColors.TEXT_PRIMARY)
            .backgroundColor('rgba(20,23,31,0.08)')
            .onClick(() => { this.onBack(); })
          Button('仍要访问', { type: ButtonType.Capsule, stateEffect: true })
            .layoutWeight(1)
            .height(44)
            .fontSize(14)
            .fontColor(AppColors.WHITE)
            .backgroundColor('rgba(210,64,64,0.90)')
            .onClick(() => { this.onContinue(); })
        }
        .width('100%')
        .margin({ top: 4 })
        Text('加入白名单并访问')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .padding({ top: 4, bottom: 2 })
          .onClick(() => { this.onWhitelist(); })
      }
      .width('86%')
      .padding({ left: 20, right: 20, top: 24, bottom: 20 })
      .borderRadius(28)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.55)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .zIndex(10000)
  }
}

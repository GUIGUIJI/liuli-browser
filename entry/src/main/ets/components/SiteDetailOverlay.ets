import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { GlassBackButton } from './GlassBackButton';

interface SiteOptionRowParams {
  title: string;
  subtitle: string;
  actionText: string;
  kind: string;
}

@Component
export struct SiteDetailOverlay {
  @Prop host: string = '';
  @Prop fontText: string = '';
  @Prop uaText: string = '';
  @Prop desktopText: string = '';
  @Prop jsText: string = '';
  @Prop cookiesText: string = '';
  @Prop popupsText: string = '';
  @Prop backText: string = '';
  @Prop imagesText: string = '';
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  onClose: () => void = () => {};
  onPick: (kind: string) => void = () => {};
  onReset: () => void = () => {};

  // 按引用接收整行参数，@Prop 文本变化时才能实时刷新；按值传参的 @Builder 不会更新
  @Builder
  OptionRow(params: SiteOptionRowParams) {
    Row() {
      Column() {
        Text(params.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(params.subtitle)
          .fontSize(10)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 2 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Row({ space: 4 }) {
        Text(params.actionText)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.LINK)
        Text('›')
          .fontSize(17)
          .fontColor('rgba(52,94,133,0.62)')
      }
      .margin({ left: 10 })
    }
    .width('100%')
    .constraintSize({ minHeight: 54 })
    .padding({ left: 14, right: 14, top: 9, bottom: 9 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onPick(params.kind);
    })
  }

  @Builder
  DividerLine() {
    Divider()
      .strokeWidth(0.6)
      .color('rgba(255,255,255,0.46)')
      .margin({ left: 14, right: 14 })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('网站设定')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Row()
            .width(40)
            .height(40)
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Scroll() {
          Column({ space: 12 }) {
            Column() {
              Text(this.host)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
                .width('100%')
              Text('仅对当前网站覆盖全局设置')
                .fontSize(10)
                .fontColor(AppColors.TEXT_SECONDARY)
                .width('100%')
                .margin({ top: 3 })
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 12, bottom: 12 })
            .borderRadius(22)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Column() {
              this.OptionRow({ title: '字体大小', subtitle: '覆盖全局字体缩放', actionText: this.fontText, kind: 'font' })
              this.DividerLine()
              this.OptionRow({ title: '浏览器标识', subtitle: '覆盖全局 User-Agent', actionText: this.uaText, kind: 'ua' })
              this.DividerLine()
              this.OptionRow({ title: '电脑模式', subtitle: '覆盖全局电脑模式', actionText: this.desktopText, kind: 'desktop' })
              this.DividerLine()
              this.OptionRow({ title: 'JavaScript', subtitle: '覆盖全局脚本开关', actionText: this.jsText, kind: 'js' })
              this.DividerLine()
              this.OptionRow({ title: 'Cookies', subtitle: '覆盖全局站点数据开关', actionText: this.cookiesText, kind: 'cookies' })
              this.DividerLine()
              this.OptionRow({ title: '弹出式窗口', subtitle: '覆盖全局新窗口开关', actionText: this.popupsText, kind: 'popups' })
              this.DividerLine()
              this.OptionRow({ title: '返回不重载', subtitle: '覆盖全局页面恢复开关', actionText: this.backText, kind: 'back' })
              this.DividerLine()
              this.OptionRow({ title: '图片', subtitle: '覆盖全局图片加载开关', actionText: this.imagesText, kind: 'images' })
            }
            .width('100%')
            .borderRadius(22)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.48)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Text('恢复默认设置')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WARNING)
              .width('100%')
              .height(50)
              .textAlign(TextAlign.Center)
              .backgroundColor('rgba(255,255,255,0.42)')
              .borderRadius(18)
              .onClick(() => {
                this.onReset();
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 24 + this.bottomInset })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
  }
}

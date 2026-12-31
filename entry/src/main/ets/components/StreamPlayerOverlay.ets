import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { uiMaterial } from '@kit.ArkUI';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct StreamPlayerOverlay {
  @Prop url: string = '';
  @Prop title: string = '';
  @Prop host: string = '';
  @Prop bottomInset: number = 0;
  @State failed: boolean = false;
  @State prepared: boolean = false;
  private controller: VideoController = new VideoController();
  onClose: () => void = () => {};
  onDownload: () => void = () => {};

  aboutToAppear(): void {
    this.failed = false;
    this.prepared = false;
  }

  build() {
    Column() {
      Row() {
        GlassBackButton({ color: AppColors.WHITE, onBack: () => {
          this.controller.pause();
          this.onClose();
        } })
        Column() {
          Text('流媒体播放')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.WHITE)
            .maxLines(1)
          if (this.host.length > 0) {
            Text(this.host)
              .fontSize(10)
              .fontColor('rgba(255,255,255,0.62)')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 2 })
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 8, right: 8 })
        Text('合并下载')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.WHITE)
          .height(36)
          .padding({ left: 12, right: 12 })
          .textAlign(TextAlign.Center)
          .backgroundColor('rgba(255,255,255,0.16)')
          .borderRadius(18)
          .onClick(() => {
            this.onDownload();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Stack() {
        if (!this.failed) {
          Video({ src: this.url, controller: this.controller })
            .width('100%')
            .height('100%')
            .autoPlay(true)
            .controls(true)
            .loop(false)
            .objectFit(ImageFit.Contain)
            .backgroundColor(Color.Black)
            .onPrepared(() => {
              this.prepared = true;
            })
            .onError(() => {
              this.failed = true;
            })
        } else {
          Column({ space: 10 }) {
            Text('无法直接播放这个流媒体')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WHITE)
            Text('链接可能已过期、需要登录或使用了不支持的加密方式。\n可以返回资源嗅探页重新扫描，或直接点右上角“合并下载”。')
              .fontSize(12)
              .fontColor('rgba(255,255,255,0.68)')
              .textAlign(TextAlign.Center)
              .lineHeight(19)
            Text('重试播放')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WHITE)
              .height(34)
              .padding({ left: 18, right: 18 })
              .textAlign(TextAlign.Center)
              .backgroundColor('rgba(255,255,255,0.16)')
              .borderRadius(17)
              .margin({ top: 6 })
              .onClick(() => {
                this.failed = false;
                this.prepared = false;
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .padding({ left: 24, right: 24 })
        }
        if (!this.failed && !this.prepared) {
          Text('正在加载视频…')
            .fontSize(12)
            .fontColor('rgba(255,255,255,0.72)')
        }
      }
      .width('100%')
      .layoutWeight(1)
      .margin({ top: 14, bottom: 12 })
      .backgroundColor(Color.Black)
      .borderRadius(18)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.20)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))

      Text(this.title.length > 0 ? this.title : 'HLS 流媒体')
        .fontSize(11)
        .fontColor('rgba(255,255,255,0.56)')
        .width('100%')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, top: 54, bottom: 24 + this.bottomInset })
    .backgroundColor('#0B0D12')
  }
}

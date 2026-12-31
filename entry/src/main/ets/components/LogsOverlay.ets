import { AppColors } from '../common/AppColors';
import { glassButtonMaterial } from '../common/UiMaterials';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct LogsOverlay {
  @Prop logs: string[] = [];
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  onClose: () => void = () => {};
  onCopy: () => void = () => {};
  onExport: () => void = () => {};

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('运行日志')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          if (this.logs.length > 0) {
            Button('复制', { type: ButtonType.Circle, stateEffect: true })
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .buttonStyle(ButtonStyleMode.EMPHASIZED)
              .fontColor($r('sys.color.font_primary'))
              .padding(0)
              .width(40)
              .height(40)
              .systemMaterial(glassButtonMaterial())
              .shadow({ radius: 16, color: 'rgba(8,16,36,0.20)', offsetX: 0, offsetY: 5 })
              .onClick(() => {
                this.onCopy();
              })
          } else {
            Row()
              .width(40)
              .height(40)
              .opacity(0)
              .hitTestBehavior(HitTestMode.None)
          }
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        if (this.logs.length === 0) {
          Column({ space: 8 }) {
            Text('暂无日志')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText)
            Text('应用运行信息会记录在这里')
              .fontSize(12)
              .fontColor(this.chromeSoft)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          Scroll() {
            Column({ space: 6 }) {
              ForEach(this.logs, (line: string, idx: number) => {
                Text(line)
                  .fontSize(11)
                  .fontColor(this.chromeSoft)
                  .lineHeight(17)
                  .width('100%')
                  .copyOption(CopyOptions.LocalDevice)
              }, (line: string, idx: number) => idx.toString() + '_' + line)
            }
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 12 })
            .alignItems(HorizontalAlign.Start)
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .align(Alignment.Top)

          Row({ space: 8 }) {
            Text('复制全部')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(40)
              .backgroundColor('rgba(255,255,255,0.42)')
              .borderRadius(13)
              .onClick(() => {
                this.onCopy();
              })
            Text('导出 TXT')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(40)
              .backgroundColor('rgba(255,255,255,0.42)')
              .borderRadius(13)
              .onClick(() => {
                this.onExport();
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 24 + this.bottomInset })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 })).animation({ duration: 280, curve: Curve.FastOutSlowIn }))
  }
}

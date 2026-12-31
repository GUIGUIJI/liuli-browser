import { AppColors } from '../common/AppColors';

@Component
export struct SettingsSegmentBar {
  @Prop labels: string[] = [];
  @Prop selected: number = 0;
  onSelect: (idx: number) => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Start }) {
      Row()
        .width(((100 / this.labels.length).toString()) + '%')
        .height(30)
        .backgroundColor('rgba(255,255,255,0.88)')
        .borderRadius(11)
        .position({ x: (this.selected * (100 / this.labels.length)).toString() + '%', y: 0 })
        .animation({ duration: 420, curve: Curve.FastOutSlowIn })
      Row() {
        ForEach(this.labels, (label: string, idx: number) => {
          Text(label)
            .fontSize(11)
            .fontWeight(this.selected === idx ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.selected === idx ? AppColors.TEXT_PRIMARY : 'rgba(20,23,31,0.62)')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(30)
            .onClick(() => {
              this.onSelect(idx);
            })
        }, (label: string, idx: number) => label + '_' + idx.toString())
      }
      .width('100%')
      .height(30)
    }
    .width('100%')
    .height(30)
  }
}

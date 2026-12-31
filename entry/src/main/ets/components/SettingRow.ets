import { AppColors } from '../common/AppColors';

@Component
export struct SettingDivider {
  build() {
    Divider()
      .strokeWidth(0.6)
      .color('rgba(255,255,255,0.46)')
      .margin({ left: 14, right: 14 })
  }
}

@Component
export struct SettingRow {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop isOn: boolean = false;
  @Prop disabled: boolean = false;
  @Prop showToggle: boolean = true;
  @Prop actionText: string = '';
  @Prop actionColor: string = '';
  @Prop showArrow: boolean = false;
  onSwitchChange: (v: boolean) => void = () => {};
  onRowClick: () => void = () => {};

  build() {
    Row() {
      Row() {
        Column() {
          Text(this.title)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.subtitle)
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
            .margin({ top: 2 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.showToggle) {
          Toggle({ type: ToggleType.Switch, isOn: this.isOn })
            .selectedColor(AppColors.BLUE_GRAY)
            .unselectedColor('rgba(120,130,150,0.28)')
            .enabled(!this.disabled)
            .margin({ left: 10 })
            .onChange((v: boolean) => {
              this.onSwitchChange(v);
            })
        } else if (this.actionText.length > 0 || this.showArrow) {
          Row({ space: 4 }) {
            if (this.actionText.length > 0 && this.actionText !== '管理' && this.actionText !== '查看') {
              Text(this.actionText)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.disabled ? 'rgba(90,97,108,0.45)' :
                  (this.actionColor.length > 0 ? this.actionColor : AppColors.LINK))
            }
            if (this.showArrow) {
              Text('›')
                .fontSize(24)
                .fontWeight(FontWeight.Regular)
                .fontColor(this.disabled ? 'rgba(90,97,108,0.40)' : 'rgba(52,94,133,0.72)')
                .margin({ top: -2 })
            }
          }
          .margin({ left: 10 })
          .justifyContent(FlexAlign.End)
          .alignItems(VerticalAlign.Center)
        }
      }
      .width('100%')
      .constraintSize({ minHeight: 54 })
      .padding({ left: 14, right: 14, top: 9, bottom: 9 })
      .alignItems(VerticalAlign.Center)
      .opacity(this.disabled && !this.showToggle ? 0.5 : 1)
    }
    .width('100%')
    .onClick(() => {
      if (!this.showToggle && !this.disabled) {
        this.onRowClick();
      }
    })
  }
}

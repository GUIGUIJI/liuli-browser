import { AppColors } from '../common/AppColors';
import { MaliciousBlockRecord } from '../common/MaliciousUrlGuard';

@Component
export struct MaliciousGuardPage {
  @Prop blockedCount: number = 0;
  @Prop whitelist: string[] = [];
  @Prop records: MaliciousBlockRecord[] = [];
  @Prop inputValue: string = '';
  onInputChange: (v: string) => void = () => {};
  onAddWhitelist: () => void = () => {};
  onRemoveWhitelist: (host: string) => void = () => {};
  onClearRecords: () => void = () => {};

  build() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 3 }) {
          Text('累计拦截')
            .fontSize(11)
            .fontColor(AppColors.TEXT_SECONDARY)
          Text(this.blockedCount.toString() + ' 次')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('白名单 ' + this.whitelist.length.toString() + ' 个')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })

      Column({ space: 8 }) {
        Text('白名单')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Row({ space: 8 }) {
          TextInput({ text: this.inputValue, placeholder: '输入域名，例如 example.com' })
            .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
            .fontSize(12)
            .height(38)
            .backgroundColor('rgba(20,23,31,0.06)')
            .fontColor(AppColors.TEXT_PRIMARY)
            .borderRadius(10)
            .layoutWeight(1)
            .onChange((v: string) => { this.onInputChange(v); })
          Button('添加', { type: ButtonType.Capsule, stateEffect: true })
            .height(38)
            .fontSize(12)
            .fontColor(AppColors.WHITE)
            .backgroundColor(AppColors.BLUE_GRAY)
            .onClick(() => { this.onAddWhitelist(); })
        }
        .width('100%')
        if (this.whitelist.length === 0) {
          Text('暂无白名单，命中规则后可在弹窗中一键加入')
            .fontSize(11)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
        } else {
          ForEach(this.whitelist, (host: string) => {
            Row() {
              Text(host)
                .fontSize(12)
                .fontColor(AppColors.TEXT_PRIMARY)
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text('移除')
                .fontSize(12)
                .fontColor('rgba(210,64,64,0.90)')
                .padding({ left: 10, top: 4, bottom: 4 })
                .onClick(() => { this.onRemoveWhitelist(host); })
            }
            .width('100%')
            .height(34)
            .border({ width: { bottom: 0.5 }, color: 'rgba(20,23,31,0.08)' })
          }, (host: string) => host)
        }
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .alignItems(HorizontalAlign.Start)

      Column({ space: 8 }) {
        Row() {
          Text('最近拦截')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
          if (this.records.length > 0) {
            Text('清空')
              .fontSize(12)
              .fontColor('rgba(210,64,64,0.90)')
              .onClick(() => { this.onClearRecords(); })
          }
        }
        .width('100%')
        if (this.records.length === 0) {
          Text('暂无拦截记录')
            .fontSize(11)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
        } else {
          ForEach(this.records, (r: MaliciousBlockRecord, idx: number) => {
            Row({ space: 8 }) {
              Column({ space: 2 }) {
                Text(r.host)
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
                Text(r.reason + ' · ' + r.time)
                  .fontSize(10)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .maxLines(1)
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .height(44)
            .border({ width: { bottom: 0.5 }, color: 'rgba(20,23,31,0.08)' })
          }, (r: MaliciousBlockRecord, idx: number) => r.time + '_' + r.host + '_' + idx.toString())
        }
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
  }
}

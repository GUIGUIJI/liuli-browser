import { AppColors } from '../common/AppColors';

@Component
export struct RefreshHeaderView {
  build() {
    Row({ space: 8 }) {
      LoadingProgress()
        .width(20)
        .height(20)
        .color(AppColors.ACCENT)
      Text('松开刷新')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.TEXT_SECONDARY)
    }
    .height(36)
    .justifyContent(FlexAlign.Center)
  }
}

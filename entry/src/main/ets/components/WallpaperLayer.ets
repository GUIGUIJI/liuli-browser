import { AppColors } from '../common/AppColors';

@Component
export struct WallpaperLayer {
  @Prop wallpaperMode: string = 'gradient';
  @Prop wallpaperPath: string = '';

  build() {
    Stack() {
      if (this.wallpaperMode === 'custom' && this.wallpaperPath.length > 0) {
        Image('file://' + this.wallpaperPath)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
        Column() {
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(12,16,28,0.18)')
      } else if (this.wallpaperMode === 'gray') {
        Column() {
        }
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 155,
          colors: [
            [AppColors.NEUTRAL_2, 0.0],
            [AppColors.NEUTRAL_3, 0.35],
            [AppColors.NEUTRAL_4, 0.65],
            [AppColors.NEUTRAL_5, 1.0]
          ]
        })
      } else {
        Column() {
        }
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 155,
          colors: [
            ['rgba(255,183,200,0.95)', 0.0],
            ['rgba(242,121,134,0.92)', 0.26],
            ['rgba(240,194,123,0.92)', 0.46],
            ['rgba(111,180,230,0.94)', 0.70],
            ['rgba(63,98,184,0.96)', 0.88],
            ['rgba(39,51,107,0.98)', 1.0]
          ]
        })
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .hitTestBehavior(HitTestMode.None)
  }
}

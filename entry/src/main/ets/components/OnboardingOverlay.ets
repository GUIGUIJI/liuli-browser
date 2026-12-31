import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';

@Component
export struct OnboardingOverlay {
  @Prop bottomInset: number = 0;
  @State current: number = 0;
  onDone: () => void = () => {};
  onSkip: () => void = () => {};
  private swiperController: SwiperController = new SwiperController();
  private pages: string[][] = [
    ['欢迎使用流璃浏览器', '一款采用鸿蒙沉浸玻璃质感、回归浏览本身的轻量浏览器。\n真实 ArkWeb 内核，支持多标签、书签、历史、下载与网页工具。'],
    ['顶部与底栏会自动收起', '打开网页后，顶部三个圆按钮和底栏在无操作后自动隐藏。\n向上轻滑屏幕即可恢复；底栏按钮、自动隐藏时长与地址栏显示内容都可以在设置中调整。'],
    ['隐私与站点控制', '无痕标签不记录历史与书签；每个网站可单独设置权限、字体、浏览器标识与广告拦截。\n支持用户脚本、资源嗅探与退出时自动清理数据。'],
    ['手势与快捷操作', '地址栏左右滑动可前进或后退，双击地址栏回到页面顶部。\n网页顶部下拉可刷新；工具栏设置里按住左侧手柄上下拖动，即可实时调整按钮顺序。']
  ];

  build() {
    Stack() {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(10,16,30,0.46)')
      .backdropBlur(30)
      .hitTestBehavior(HitTestMode.Block)

      Column() {
        Row() {
          Text('首次使用引导')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('rgba(255,255,255,0.82)')
          Blank()
          Button('跳过', { type: ButtonType.Capsule, stateEffect: true })
            .fontSize(13)
            .fontColor(AppColors.WHITE)
            .backgroundColor('rgba(255,255,255,0.18)')
            .height(34)
            .padding({ left: 16, right: 16 })
            .onClick(() => {
              this.onSkip();
            })
        }
        .width('100%')

        Swiper(this.swiperController) {
          ForEach(this.pages, (page: string[], idx: number) => {
            Column({ space: 16 }) {
              Text((idx + 1).toString())
                .fontSize(78)
                .fontWeight(FontWeight.Bold)
                .fontColor('rgba(255,255,255,0.16)')
              Text(page[0])
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.WHITE)
                .textAlign(TextAlign.Center)
              Text(page[1])
                .fontSize(14)
                .lineHeight(23)
                .fontColor('rgba(255,255,255,0.84)')
                .textAlign(TextAlign.Center)
                .padding({ left: 12, right: 12 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .padding({ left: 22, right: 22 })
          }, (page: string[], idx: number) => idx.toString())
        }
        .width('100%')
        .layoutWeight(1)
        .indicator(false)
        .loop(false)
        .onChange((index: number) => {
          this.current = index;
        })

        Row({ space: 8 }) {
          ForEach(this.pages, (page: string[], idx: number) => {
            Row()
              .width(this.current === idx ? 22 : 7)
              .height(7)
              .borderRadius(4)
              .backgroundColor(this.current === idx ? AppColors.WHITE : 'rgba(255,255,255,0.34)')
              .animation({ duration: 220, curve: Curve.EaseOut })
          }, (page: string[], idx: number) => idx.toString())
        }
        .margin({ top: 6, bottom: 20 })

        Button(this.current === this.pages.length - 1 ? '开始使用' : '下一步', { type: ButtonType.Capsule, stateEffect: true })
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .backgroundColor('rgba(255,255,255,0.88)')
          .onClick(() => {
            if (this.current === this.pages.length - 1) {
              this.onDone();
            } else {
              this.swiperController.showNext();
            }
          })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 20, right: 20, top: 58, bottom: 26 + this.bottomInset })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .zIndex(9999)
  }
}

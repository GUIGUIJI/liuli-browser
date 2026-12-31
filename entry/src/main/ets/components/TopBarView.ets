import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial } from '../common/UiMaterials';

@Component
export struct TopBarView {
  @Prop headerDark: boolean = false;
  @Prop collapsed: boolean = false;
  @Prop isStartPage: boolean = false;
  @Prop incognitoMode: boolean = false;
  onMenu: () => void = () => {};
  onTools: () => void = () => {};
  onRefresh: () => void = () => {};
  onToggleIncognito: () => void = () => {};

  build() {
    Row() {
      Stack() {
        Stack() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            SymbolGlyph($r('sys.symbol.dot_grid_2x2'))
              .fontSize(20)
              .fontColor([this.headerDark ? AppColors.WHITE : AppColors.INK])
          }
          .padding(0)
          .width(40)
          .height(40)
          .backgroundColor('rgba(255,255,255,0.22)')
          .border({ width: 0.8, color: 'rgba(20,32,60,0.16)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
          .hitTestBehavior(HitTestMode.Block)
          .accessibilityText('菜单')
          .onClick(() => {
            this.onMenu();
          })
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .shadow({ radius: 8, color: 'rgba(8,16,36,0.28)', offsetX: 0, offsetY: 2 })
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .responseRegion({ x: '-5%', y: '-5%', width: '110%', height: '110%' })
      .shadow({ radius: 22, color: 'rgba(8,16,36,0.14)', offsetX: 0, offsetY: 6 })

      Stack() {
        Stack() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Text('Aa')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.headerDark ? AppColors.WHITE : AppColors.INK)
          }
          .padding(0)
          .width(40)
          .height(40)
          .backgroundColor('rgba(255,255,255,0.22)')
          .border({ width: 0.8, color: 'rgba(20,32,60,0.16)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
          .hitTestBehavior(HitTestMode.Block)
          .accessibilityText('网页工具')
          .onClick(() => {
            this.onTools();
          })
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .shadow({ radius: 8, color: 'rgba(8,16,36,0.28)', offsetX: 0, offsetY: 2 })
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .responseRegion({ x: '-5%', y: '-5%', width: '110%', height: '110%' })
      .shadow({ radius: 22, color: 'rgba(8,16,36,0.14)', offsetX: 0, offsetY: 6 })

      Stack() {
        Stack() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            if (this.isStartPage) {
              if (this.incognitoMode) {
                Stack({ alignContent: Alignment.TopStart }) {
                  Row()
                    .width(6.8)
                    .height(5.2)
                    .borderRadius({ topLeft: 3.4, topRight: 3.4 })
                    .backgroundColor(this.headerDark ? AppColors.WHITE : AppColors.INK)
                    .position({ x: 6.6, y: 1.4 })
                  Row()
                    .width(15.4)
                    .height(2.0)
                    .borderRadius(1.0)
                    .backgroundColor(this.headerDark ? AppColors.WHITE : AppColors.INK)
                    .position({ x: 2.3, y: 6.2 })
                  Row()
                    .width(6.2)
                    .height(5.2)
                    .borderRadius(2.6)
                    .border({ width: 1.6, color: this.headerDark ? AppColors.WHITE : AppColors.INK })
                    .position({ x: 2.4, y: 10.2 })
                  Row()
                    .width(6.2)
                    .height(5.2)
                    .borderRadius(2.6)
                    .border({ width: 1.6, color: this.headerDark ? AppColors.WHITE : AppColors.INK })
                    .position({ x: 11.4, y: 10.2 })
                  Row()
                    .width(2.6)
                    .height(1.6)
                    .borderRadius(0.8)
                    .backgroundColor(this.headerDark ? AppColors.WHITE : AppColors.INK)
                    .position({ x: 8.7, y: 12.0 })
                }
                .width(20)
                .height(20)
              } else {
                Text('◐')
                  .fontSize(19)
                  .fontColor(this.headerDark ? AppColors.WHITE : AppColors.INK)
              }
            } else {
              SymbolGlyph($r('sys.symbol.arrow_clockwise'))
                .fontSize(20)
                .fontColor([this.headerDark ? AppColors.WHITE : AppColors.INK])
            }
          }
          .padding(0)
          .width(40)
          .height(40)
          .backgroundColor(this.isStartPage && this.incognitoMode ? 'rgba(255,255,255,0.58)' : 'rgba(255,255,255,0.22)')
          .border({
            width: this.isStartPage && this.incognitoMode ? 1.2 : 0.8,
            color: this.isStartPage && this.incognitoMode ? 'rgba(24,24,32,0.38)' : 'rgba(20,32,60,0.16)'
          })
          .systemMaterial(cardMaterial(this.isStartPage && this.incognitoMode ? uiMaterial.ImmersiveStyle.REGULAR : uiMaterial.ImmersiveStyle.THIN))
          .hitTestBehavior(HitTestMode.Block)
          .accessibilityText(this.isStartPage ? (this.incognitoMode ? '退出无痕模式' : '进入无痕模式') : '刷新页面')
          .onClick(() => {
            if (this.isStartPage) {
              this.onToggleIncognito();
            } else {
              this.onRefresh();
            }
          })
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .shadow({ radius: 8, color: 'rgba(8,16,36,0.28)', offsetX: 0, offsetY: 2 })
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .responseRegion({ x: '-5%', y: '-5%', width: '110%', height: '110%' })
      .shadow({ radius: 22, color: 'rgba(8,16,36,0.14)', offsetX: 0, offsetY: 6 })
    }
    .width('100%')
    .height(40)
    .padding({ left: 2, right: 2 })
    .justifyContent(FlexAlign.SpaceBetween)
    // 整栏只负责布局，不参与命中测试；仅三个圆形按钮及其 110% 响应区拦截触摸
    .hitTestBehavior(HitTestMode.None)
    .enabled(!this.collapsed)
  }
}

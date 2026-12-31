import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { FavItem } from '../common/BookmarkHistory';
import { cardMaterial } from '../common/UiMaterials';
import { EmptyState } from './EmptyState';
import { GlassBackButton } from './GlassBackButton';
import { GlassHeaderButton } from './GlassHeaderButton';

@Component
export struct BookmarksOverlay {
  @Prop bookmarks: FavItem[] = [];
  @Prop query: string = '';
  @Prop canCollectCurrent: boolean = false;
  @Prop canRefresh: boolean = false;
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  @State pressedKey: string = '';
  onClose: () => void = () => {};
  onRefresh: () => void = () => {};
  onQueryChange: (v: string) => void = () => {};
  onAddCurrent: () => void = () => {};
  onSort: () => void = () => {};
  onNewBookmark: () => void = () => {};
  onOpen: (url: string) => void = () => {};
  onEdit: (f: FavItem) => void = () => {};

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('书签')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          GlassHeaderButton({
            useSymbol: true,
            symbol: $r('sys.symbol.arrow_clockwise'),
            color: this.chromeText,
            accessibility: '刷新书签',
            onTap: () => {
              if (this.canRefresh) {
                this.onRefresh();
              }
            }
          })
        }
        .width('100%')
        .height(56)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 16, right: 16 })

        Row() {
          Stack() {
            TextInput({ text: this.query, placeholder: '搜索书签' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
            .fontSize(13)
            .fontColor(AppColors.TEXT_PRIMARY)
            .placeholderColor(AppColors.TEXT_SECONDARY)
            .height('100%')
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .onChange((v: string) => {
              this.onQueryChange(v);
            })
        }
        .borderRadius(15)
        .clip(true)
        .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
        .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))
          .width('100%')
          .height(40)
          .padding({ left: 12, right: 12 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })

        Row() {
          Text('共 ' + this.bookmarks.length.toString() + ' 个书签')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
            .layoutWeight(1)
          if (this.canCollectCurrent) {
            Text('★ 收藏当前页')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText)
              .height(28)
              .padding({ left: 8, right: 8 })
              .textAlign(TextAlign.Center)
              .backgroundColor('rgba(255,255,255,0.22)')
              .borderRadius(10)
              .margin({ right: 6 })
              .onClick(() => {
                this.onAddCurrent();
              })
          }
          Text('A-Z 排序')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
            .height(28)
            .padding({ left: 10, right: 10 })
            .textAlign(TextAlign.Center)
            .backgroundColor('rgba(255,255,255,0.22)')
            .borderRadius(10)
            .margin({ right: 6 })
            .onClick(() => {
              this.onSort();
            })
          Text('＋ 新建书签')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.chromeText)
            .height(28)
            .padding({ left: 10, right: 10 })
            .textAlign(TextAlign.Center)
            .backgroundColor('rgba(255,255,255,0.22)')
            .borderRadius(10)
            .onClick(() => {
              this.onNewBookmark();
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ left: 16, right: 16 })
        .margin({ top: 16, bottom: 8 })

        Scroll() {
          Column({ space: 8 }) {
            if (this.bookmarks.length === 0) {
              if (this.query.trim().length > 0) {
                Text('没有匹配的书签')
                  .fontSize(13)
                  .fontColor(this.chromeSoft)
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .margin({ top: 28 })
              } else {
                EmptyState({
                  kind: 'bookmark',
                  title: '还没有书签',
                  subtitle: '遇到喜欢的网页时，点击菜单里的书签即可收藏到这里。',
                  primaryText: this.canCollectCurrent ? '添加当前页面' : '',
                  secondaryText: '新建书签',
                  chromeText: this.chromeText,
                  chromeSoft: this.chromeSoft,
                  onPrimary: () => { this.onAddCurrent(); },
                  onSecondary: () => { this.onNewBookmark(); }
                })
              }
            }
            ForEach(this.bookmarks, (f: FavItem) => {
              Stack() {
                Row({ space: 8 }) {
                  Row({ space: 10 }) {
                    Text(f.glyph)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(AppColors.INK_SOFT)
                      .width(34)
                      .height(34)
                      .textAlign(TextAlign.Center)
                      .backgroundColor(f.color)
                      .borderRadius(10)
                    Column() {
                      Text(f.name)
                        .fontSize(13)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .width('100%')
                      Text(f.url)
                        .fontSize(10)
                        .fontColor(AppColors.TEXT_SECONDARY)
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 2 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                  }
                  .layoutWeight(1)
                  .height('100%')
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    this.onOpen(f.url);
                  })
                  Text('✎')
                    .fontSize(13)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .width(32)
                    .height(32)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('rgba(255,255,255,0.36)')
                    .borderRadius(16)
                    .onClick(() => {
                      this.onEdit(f);
                    })
                }
                .width('100%')
                .height('100%')
                .padding({ left: 12, right: 10 })
                .alignItems(VerticalAlign.Center)
              }
              .borderRadius(18)
              .clip(true)
              .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
              .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
              .width('100%')
              .height(60)
              .scale({ x: this.pressedKey === (f.url + '|' + f.name) ? 0.985 : 1, y: this.pressedKey === (f.url + '|' + f.name) ? 0.985 : 1 })
              .opacity(this.pressedKey === (f.url + '|' + f.name) ? 0.9 : 1)
              .animation({ duration: 120, curve: Curve.EaseOut })
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  this.pressedKey = f.url + '|' + f.name;
                } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                  this.pressedKey = '';
                }
              })
            }, (f: FavItem) => f.url + '|' + f.name + '|' + f.glyph + '|' + f.color)
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
        .padding({ bottom: 24 + this.bottomInset })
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

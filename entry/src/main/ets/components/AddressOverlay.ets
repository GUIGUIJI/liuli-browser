import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { glassMaterial } from '../common/UiMaterials';
import { HistoryItem } from '../common/BookmarkHistory';
import { hostOf } from '../common/BrowserUtils';

@Component
export struct AddressOverlay {
  @Prop draftUrl: string = '';
  @Prop searchSuggestions: string[] = [];
  @Prop historySuggestions: HistoryItem[] = [];
  @Prop panelHeight: number = 172;
  @Prop keyboardHeight: number = 0;
  @Prop bottomInset: number = 0;
  @Prop directSearchQuery: string = '';
  onInputChange: (v: string) => void = () => {};
  onSubmit: () => void = () => {};
  onClear: () => void = () => {};
  onPickSuggestion: (sug: string) => void = () => {};
  onPickHistory: (url: string) => void = () => {};
  onCancel: () => void = () => {};
  onDismissKeyboard: () => void = () => {};
  onRemoveHistory: (h: HistoryItem) => void = () => {};
  onClearHistory: () => void = () => {};
  onDirectSearch: () => void = () => {};

  build() {
    Stack() {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(14,16,28,0.52)')
      .onClick(() => {
        this.onDismissKeyboard();
      })
      Column() {
        Column() {
        }
        .width('100%')
        .layoutWeight(1)
        .onClick(() => {
          this.onDismissKeyboard();
        })
        Stack() {
        Column({ space: 10 }) {
          Text('搜索或输入网址')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
          Row({ space: 6 }) {
            TextInput({ text: this.draftUrl, placeholder: '输入网址或搜索关键词' })
            .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
              .id('addressBarInput')
              .fontSize(14)
              .height(44)
              .layoutWeight(1)
              .padding({ left: 12, right: 4 })
              .backgroundColor(Color.Transparent)
              .enterKeyType(EnterKeyType.Search)
              .onChange((v: string) => {
                this.onInputChange(v);
              })
              .onSubmit((enterKey: EnterKeyType) => {
                this.onSubmit();
              })
            if (this.draftUrl.length > 0) {
              Text('✕')
                .fontSize(12)
                .fontColor(AppColors.TEXT_SECONDARY)
                .width(28)
                .height(28)
                .textAlign(TextAlign.Center)
                .backgroundColor('rgba(20,23,31,0.08)')
                .borderRadius(14)
                .onClick(() => {
                  this.onClear();
                })
            }
          }
          .width('100%')
          .height(44)
          .padding({ left: 2, right: 8 })
          .backgroundColor('rgba(255,255,255,0.72)')
          .borderRadius(14)
          .alignItems(VerticalAlign.Center)
          if (this.searchSuggestions.length > 0) {
            Column({ space: 4 }) {
              Text('搜索建议')
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.TEXT_SECONDARY)
                .width('100%')
                .padding({ left: 8 })
              ForEach(this.searchSuggestions, (sug: string) => {
                Row({ space: 6 }) {
                  Text('搜')
                    .fontSize(10)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.LINK)
                    .width(18)
                    .height(18)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('rgba(10,132,255,0.12)')
                    .borderRadius(9)
                  Text(sug)
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .width('100%')
                .height(34)
                .padding({ left: 8, right: 8 })
                .backgroundColor('rgba(255,255,255,0.36)')
                .borderRadius(10)
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.onPickSuggestion(sug);
                })
              }, (sug: string, idx: number) => sug + '_' + idx.toString())
            }
            .width('100%')
          }
          if (this.historySuggestions.length > 0) {
            Column({ space: 4 }) {
              Row() {
                Text('最近访问')
                  .fontSize(10)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_SECONDARY)
                Blank()
                Text('清空')
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.ACCENT)
                  .height(26)
                  .padding({ left: 8, right: 4 })
                  .onClick(() => {
                    this.onClearHistory();
                  })
              }
              .width('100%')
              .height(26)
              .alignItems(VerticalAlign.Center)
              .padding({ left: 8 })
              ForEach(this.historySuggestions, (h: HistoryItem) => {
                Row({ space: 6 }) {
                  SymbolGlyph($r('sys.symbol.arrow_clockwise'))
                    .fontSize(13)
                    .fontColor([AppColors.TEXT_SECONDARY])
                  Column({ space: 2 }) {
                    Text(h.title.length > 0 ? h.title : h.url)
                      .fontSize(12)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .width('100%')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(hostOf(h.url) + (h.time.length > 0 ? ' · ' + h.time : ''))
                      .fontSize(9)
                      .fontColor(AppColors.TEXT_SECONDARY)
                      .width('100%')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text('✕')
                    .fontSize(11)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .width(30)
                    .height(30)
                    .textAlign(TextAlign.Center)
                    .borderRadius(15)
                    .onClick(() => {
                      this.onRemoveHistory(h);
                    })
                }
                .width('100%')
                .height(44)
                .padding({ left: 8, right: 4 })
                .backgroundColor('rgba(255,255,255,0.36)')
                .borderRadius(10)
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.onPickHistory(h.url);
                })
              }, (h: HistoryItem) => h.url + '_' + h.title + '_' + h.time)
            }
            .width('100%')
          }
          if (this.directSearchQuery.length > 0) {
            Row({ space: 8 }) {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(16)
                .fontColor([AppColors.ACCENT])
              Text() {
                Span('搜索「')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                Span(this.directSearchQuery)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ACCENT)
                Span('」')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
              }
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .height(44)
            .padding({ left: 10, right: 10 })
            .backgroundColor('rgba(255,255,255,0.54)')
            .borderRadius(12)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.60)' })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.onDirectSearch();
            })
          }
          Row({ space: 10 }) {
            Text('取消')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(44)
              .backgroundColor('rgba(255,255,255,0.50)')
              .borderRadius(14)
              .onClick(() => {
                this.onCancel();
              })
            Text('前往')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WHITE)
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(44)
              .backgroundColor(AppColors.ACCENT)
              .borderRadius(14)
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  this.onSubmit();
                }
              })
          }
          .width('100%')
        }
        .width('100%')
        .height('100%')
        .padding(14)
        .justifyContent(FlexAlign.Center)
      }
      .borderRadius(24)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.50)' })
      .systemMaterial(glassMaterial(uiMaterial.ImmersiveStyle.THICK))
      .shadow({ radius: 30, color: 'rgba(8,16,36,0.26)', offsetX: 0, offsetY: 10 })
      .width('100%')
      .height(this.panelHeight)
        .margin({ bottom: this.keyboardHeight > 0 ? this.keyboardHeight + 12 : 96 + this.bottomInset })
        .animation({ duration: 220, curve: Curve.EaseOut })
        .transition(TransitionEffect.translate({ y: 60 }).combine(TransitionEffect.OPACITY).animation({ duration: 300, curve: Curve.FastOutSlowIn }))
      }
      .width('100%')
      .height('100%')
      .padding({ left: 14, right: 14 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 220, curve: Curve.EaseOut }))
  }
}

import { AppColors } from '../common/AppColors';

@Component
export struct EmptyState {
  @Prop kind: string = '';
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop primaryText: string = '';
  @Prop secondaryText: string = '';
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  onPrimary: () => void = () => {};
  onSecondary: () => void = () => {};

  @Builder
  ArtIcon() {
    if (this.kind === 'bookmark') {
      SymbolGlyph($r('sys.symbol.bookmark'))
        .fontSize(32)
        .fontColor(['rgba(63,111,184,0.82)'])
    } else if (this.kind === 'history') {
      SymbolGlyph($r('sys.symbol.clock'))
        .fontSize(32)
        .fontColor(['rgba(63,111,184,0.82)'])
    } else if (this.kind === 'sites') {
      SymbolGlyph($r('sys.symbol.dot_grid_2x2'))
        .fontSize(30)
        .fontColor(['rgba(63,111,184,0.82)'])
    } else if (this.kind === 'downloads') {
      Text('↓')
        .fontSize(34)
        .fontWeight(FontWeight.Medium)
        .fontColor('rgba(63,111,184,0.82)')
    } else {
      SymbolGlyph($r('sys.symbol.square_on_square'))
        .fontSize(30)
        .fontColor(['rgba(63,111,184,0.82)'])
    }
  }

  build() {
    Column({ space: 6 }) {
      Stack({ alignContent: Alignment.Center }) {
        this.ArtIcon()
      }
      .width(72)
      .height(72)
      .borderRadius(24)
      .backgroundColor('rgba(255,255,255,0.36)')
      .border({ width: 0.8, color: 'rgba(255,255,255,0.55)' })
      .shadow({ radius: 18, color: 'rgba(8,16,36,0.08)', offsetX: 0, offsetY: 6 })
      .margin({ bottom: 8 })

      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.chromeText.length > 0 ? this.chromeText : AppColors.TEXT_PRIMARY)
        .textAlign(TextAlign.Center)
      Text(this.subtitle)
        .fontSize(12)
        .lineHeight(19)
        .fontColor(this.chromeSoft.length > 0 ? this.chromeSoft : AppColors.TEXT_SECONDARY)
        .textAlign(TextAlign.Center)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .padding({ left: 12, right: 12 })

      if (this.primaryText.length > 0 || this.secondaryText.length > 0) {
        Row({ space: 10 }) {
          if (this.primaryText.length > 0) {
            Button(this.primaryText, { type: ButtonType.Capsule, stateEffect: true })
              .height(44)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WHITE)
              .backgroundColor(AppColors.LINK)
              .padding({ left: 18, right: 18 })
              .onClick(() => {
                this.onPrimary();
              })
          }
          if (this.secondaryText.length > 0) {
            Button(this.secondaryText, { type: ButtonType.Capsule, stateEffect: true })
              .height(44)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText.length > 0 ? this.chromeText : AppColors.TEXT_PRIMARY)
              .backgroundColor('rgba(255,255,255,0.46)')
              .padding({ left: 18, right: 18 })
              .onClick(() => {
                this.onSecondary();
              })
          }
        }
        .margin({ top: 10 })
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 34, bottom: 28 })
    .alignItems(HorizontalAlign.Center)
  }
}

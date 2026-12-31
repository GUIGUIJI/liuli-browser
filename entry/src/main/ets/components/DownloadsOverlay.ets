import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial } from '../common/UiMaterials';
import { DownloadItem, filterDownloads } from '../common/DownloadUtils';
import { EmptyState } from './EmptyState';
import { GlassBackButton } from './GlassBackButton';
import { GlassHeaderButton } from './GlassHeaderButton';

@Component
export struct DownloadsOverlay {
  @Prop downloads: DownloadItem[] = [];
  @Prop filter: string = 'all';
  @Prop saveMode: string = 'ask';
  @Prop saveSummary: string = '';
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  @State pressedId: string = '';
  @State visibleCount: number = 50;
  onClose: () => void = () => {};
  onClearFinished: () => void = () => {};
  onModeAsk: () => void = () => {};
  onChooseFolder: () => void = () => {};
  onModeApp: () => void = () => {};
  onFilterChange: (kind: string) => void = () => {};
  onPause: (id: string) => void = () => {};
  onResume: (id: string) => void = () => {};
  onCancel: (id: string) => void = () => {};
  onOpenFile: (d: DownloadItem) => void = () => {};
  onRetry: (d: DownloadItem) => void = () => {};
  onRemove: (id: string) => void = () => {};
  onDeleteFile: (d: DownloadItem) => void = () => {};

  private filtered(): DownloadItem[] {
    return filterDownloads(this.downloads, this.filter);
  }

  private visibleDownloads(): DownloadItem[] {
    const list: DownloadItem[] = this.filtered();
    if (list.length <= this.visibleCount) {
      return list;
    }
    return list.slice(0, this.visibleCount);
  }

  private filterCount(kind: string): number {
    if (kind === 'downloading') {
      return this.downloads.filter((d: DownloadItem) => d.status === 'downloading' || d.status === 'paused').length;
    }
    if (kind === 'done') {
      return this.downloads.filter((d: DownloadItem) => d.status === 'done').length;
    }
    if (kind === 'failed') {
      return this.downloads.filter((d: DownloadItem) => d.status === 'failed' || d.status === 'canceled').length;
    }
    return this.downloads.length;
  }

  private statusText(d: DownloadItem): string {
    if (d.status === 'done') {
      return '已完成';
    }
    if (d.status === 'paused') {
      return '已暂停';
    }
    if (d.status === 'failed') {
      return d.error.length > 0 ? d.error : '下载失败';
    }
    if (d.status === 'canceled') {
      return '已取消';
    }
    return d.speed === '' ? '准备中 ' + d.percent.toString() + '%' : d.speed + ' · ' + d.percent.toString() + '%';
  }

  @Builder
  FilterChip(label: string, kind: string) {
    Text(label + (this.filterCount(kind) > 0 ? ' ' + this.filterCount(kind).toString() : ''))
      .fontSize(11)
      .fontWeight(this.filter === kind ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(AppColors.TEXT_PRIMARY)
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(30)
      .backgroundColor(this.filter === kind ? 'rgba(255,255,255,0.80)' : 'rgba(255,255,255,0.26)')
      .borderRadius(11)
      .onClick(() => {
        this.onFilterChange(kind);
      })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('下载')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          if (this.downloads.length > 0) {
            GlassHeaderButton({ label: '清除', color: this.chromeText, accessibility: '清除已完成下载', onTap: () => { this.onClearFinished(); } })
          } else {
            Row()
              .width(40)
              .height(40)
              .opacity(0)
              .hitTestBehavior(HitTestMode.None)
          }
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Column() {
          Column() {
            Text('下载保存位置')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .width('100%')
            Text(this.saveSummary)
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
              .width('100%')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 2 })
            Row({ space: 2 }) {
              Text('每次询问')
                .fontSize(11)
                .fontWeight(this.saveMode === 'ask' ? FontWeight.Medium : FontWeight.Regular)
                .fontColor(this.saveMode === 'ask' ? AppColors.TEXT_PRIMARY : 'rgba(20,23,31,0.62)')
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .height(30)
                .backgroundColor(this.saveMode === 'ask' ? 'rgba(255,255,255,0.82)' : 'rgba(255,255,255,0.0)')
                .borderRadius(11)
                .onClick(() => {
                  this.onModeAsk();
                })
              Text('自选文件夹')
                .fontSize(11)
                .fontWeight(this.saveMode === 'folder' ? FontWeight.Medium : FontWeight.Regular)
                .fontColor(this.saveMode === 'folder' ? AppColors.TEXT_PRIMARY : 'rgba(20,23,31,0.62)')
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .height(30)
                .backgroundColor(this.saveMode === 'folder' ? 'rgba(255,255,255,0.82)' : 'rgba(255,255,255,0.0)')
                .borderRadius(11)
                .onClick(() => {
                  this.onChooseFolder();
                })
              Text('浏览器目录')
                .fontSize(11)
                .fontWeight(this.saveMode === 'app' ? FontWeight.Medium : FontWeight.Regular)
                .fontColor(this.saveMode === 'app' ? AppColors.TEXT_PRIMARY : 'rgba(20,23,31,0.62)')
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .height(30)
                .backgroundColor(this.saveMode === 'app' ? 'rgba(255,255,255,0.82)' : 'rgba(255,255,255,0.0)')
                .borderRadius(11)
                .onClick(() => {
                  this.onModeApp();
                })
            }
            .width('100%')
            .padding(3)
            .backgroundColor('rgba(255,255,255,0.24)')
            .borderRadius(14)
            .margin({ top: 8 })
            if (this.saveMode === 'folder') {
              Text('只授权一次，之后自动保存到这里；点“自选文件夹”可更换，可在系统文件管理里查看')
                .fontSize(9)
                .fontColor(AppColors.TEXT_SECONDARY)
                .width('100%')
                .maxLines(2)
                .margin({ top: 6 })
            }
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .borderRadius(18)
          .clip(true)
          .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
          .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 10 })

        if (this.downloads.length > 0) {
          Row({ space: 6 }) {
            this.FilterChip('全部', 'all')
            this.FilterChip('下载中', 'downloading')
            this.FilterChip('已完成', 'done')
            this.FilterChip('失败', 'failed')
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 8 })
        }

        if (this.downloads.length === 0) {
          Column() {
            EmptyState({
              kind: 'downloads',
              title: '还没有下载任务',
              subtitle: '在网页中点击下载链接后，任务会出现在这里。',
              primaryText: '选择保存文件夹',
              chromeText: this.chromeText,
              chromeSoft: this.chromeSoft,
              onPrimary: () => { this.onChooseFolder(); }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column({ space: 8 }) {
              if (this.filtered().length === 0) {
                Text('该分类下暂无下载任务')
                  .fontSize(13)
                  .fontColor(this.chromeSoft)
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .margin({ top: 30 })
              }
              ForEach(this.visibleDownloads(), (d: DownloadItem) => {
                Stack() {
                  Column({ space: 8 }) {
                    Row({ space: 10 }) {
                      Text('↓')
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.INK_SOFT)
                        .width(34)
                        .height(34)
                        .textAlign(TextAlign.Center)
                        .backgroundColor(AppColors.BLUE_PALE)
                        .borderRadius(10)
                      Column() {
                        Text(d.name)
                          .fontSize(13)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppColors.TEXT_PRIMARY)
                          .width('100%')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text(this.statusText(d))
                          .fontSize(10)
                          .fontColor(d.status === 'failed' ? AppColors.DANGER : AppColors.TEXT_SECONDARY)
                          .width('100%')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 2 })
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)

                    if (d.status === 'downloading' || d.status === 'paused') {
                      Stack({ alignContent: Alignment.Start }) {
                        Row() {
                        }
                        .width('100%')
                        .height(4)
                        .backgroundColor('rgba(255,255,255,0.40)')
                        .borderRadius(2)
                        Row() {
                        }
                        .width(d.percent.toString() + '%')
                        .height(4)
                        .backgroundColor(AppColors.ACCENT)
                        .borderRadius(2)
                      }
                      .width('100%')
                      .height(4)

                      Row({ space: 8 }) {
                        Text(d.status === 'paused' ? '继续' : '暂停')
                          .fontSize(12)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppColors.TEXT_PRIMARY)
                          .textAlign(TextAlign.Center)
                          .layoutWeight(1)
                          .height(32)
                          .backgroundColor('rgba(255,255,255,0.50)')
                          .borderRadius(11)
                          .onClick(() => {
                            if (d.status === 'paused') {
                              this.onResume(d.id);
                            } else {
                              this.onPause(d.id);
                            }
                          })
                        Text('取消')
                          .fontSize(12)
                          .fontColor(AppColors.DANGER)
                          .textAlign(TextAlign.Center)
                          .layoutWeight(1)
                          .height(32)
                          .backgroundColor('rgba(255,255,255,0.50)')
                          .borderRadius(11)
                          .onClick(() => {
                            this.onCancel(d.id);
                          })
                      }
                      .width('100%')
                    } else {
                      Row({ space: 8 }) {
                        if (d.status === 'done' && d.path.length > 0) {
                          Text('打开文件')
                            .fontSize(12)
                            .fontWeight(FontWeight.Medium)
                            .fontColor(AppColors.ACCENT)
                            .textAlign(TextAlign.Center)
                            .layoutWeight(1)
                            .height(32)
                            .backgroundColor('rgba(255,255,255,0.50)')
                            .borderRadius(11)
                            .onClick(() => {
                              this.onOpenFile(d);
                            })
                        }
                        if (d.status === 'failed' || d.status === 'canceled') {
                          Text('重试')
                            .fontSize(12)
                            .fontWeight(FontWeight.Medium)
                            .fontColor(AppColors.ACCENT)
                            .textAlign(TextAlign.Center)
                            .layoutWeight(1)
                            .height(32)
                            .backgroundColor('rgba(255,255,255,0.50)')
                            .borderRadius(11)
                            .onClick(() => {
                              this.onRetry(d);
                            })
                        }
                        if (d.status === 'done' && d.path.length > 0) {
                          Text('删除文件')
                            .fontSize(12)
                            .fontColor(AppColors.DANGER)
                            .textAlign(TextAlign.Center)
                            .width(64)
                            .height(32)
                            .backgroundColor('rgba(255,255,255,0.50)')
                            .borderRadius(11)
                            .onClick(() => {
                              this.onDeleteFile(d);
                            })
                        }
                        Text('删记录')
                          .fontSize(12)
                          .fontColor(AppColors.DANGER)
                          .textAlign(TextAlign.Center)
                          .width(56)
                          .height(32)
                          .backgroundColor('rgba(255,255,255,0.50)')
                          .borderRadius(11)
                          .onClick(() => {
                            this.onRemove(d.id);
                          })
                      }
                      .width('100%')
                      .alignItems(VerticalAlign.Center)
                    }
                  }
                  .width('100%')
                  .padding(12)
                }
                .borderRadius(18)
                .clip(true)
                .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
                .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
                .width('100%')
                .scale({ x: this.pressedId === d.id ? 0.985 : 1, y: this.pressedId === d.id ? 0.985 : 1 })
                .opacity(this.pressedId === d.id ? 0.9 : 1)
                .animation({ duration: 120, curve: Curve.EaseOut })
                .onTouch((event: TouchEvent) => {
                  if (event.type === TouchType.Down) {
                    this.pressedId = d.id;
                  } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                    this.pressedId = '';
                  }
                })
              }, (d: DownloadItem) => d.id + '_' + d.status + '_' + d.percent.toString())
              if (this.filtered().length > this.visibleCount) {
                Text('加载更多（剩余 ' + (this.filtered().length - this.visibleCount).toString() + ' 条）')
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.chromeText)
                  .width('100%')
                  .height(40)
                  .textAlign(TextAlign.Center)
                  .onClick(() => {
                    this.visibleCount = this.visibleCount + 50;
                  })
              }
            }
            .width('100%')
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .align(Alignment.Top)
          .padding({ left: 16, right: 16, bottom: 24 + this.bottomInset })
        }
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

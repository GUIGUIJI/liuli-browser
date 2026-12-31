import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { SitePermissionRule, filterSitePermissions, permissionLabel } from '../common/SitePermissions';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct SitePermissionsOverlay {
  @Prop permissions: SitePermissionRule[] = [];
  @Prop query: string = '';
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  onClose: () => void = () => {};
  onClearAll: () => void = () => {};
  onQueryChange: (v: string) => void = () => {};
  onToggle: (host: string, resource: string, decision: string) => void = () => {};
  onRemove: (host: string, resource: string) => void = () => {};

  private filtered(): SitePermissionRule[] {
    return filterSitePermissions(this.permissions, this.query);
  }

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('网站权限')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          if (this.permissions.length > 0) {
            Text('清空')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText)
              .width(52)
              .height(40)
              .textAlign(TextAlign.Center)
              .onClick(() => {
                this.onClearAll();
              })
          } else {
            Row()
              .width(52)
              .height(40)
          }
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        if (this.permissions.length === 0) {
          Column({ space: 8 }) {
            Text('暂无已记住的网站权限')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.chromeText)
            Text('网站请求摄像头、麦克风、定位等权限时会先弹窗询问')
              .fontSize(12)
              .fontColor(this.chromeSoft)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .padding({ left: 28, right: 28 })
        } else {
          Column({ space: 10 }) {
            Stack() {
              TextInput({ text: this.query, placeholder: '搜索网站域名或权限类型' })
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
            .width('100%')
            .height(40)
            .padding({ left: 12, right: 12 })
            .borderRadius(15)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.ULTRA_THIN))
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4 })

          if (this.filtered().length === 0) {
            Column({ space: 6 }) {
              Text('未找到匹配的权限记录')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.chromeText)
              Text('换个关键词试试')
                .fontSize(11)
                .fontColor(this.chromeSoft)
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else {
            Scroll() {
              Column({ space: 8 }) {
                ForEach(this.filtered(), (rule: SitePermissionRule) => {
                  Row({ space: 8 }) {
                    Column({ space: 2 }) {
                      Text(rule.host)
                        .fontSize(14)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.TEXT_PRIMARY)
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(permissionLabel(rule.resource))
                        .fontSize(10)
                        .fontColor(AppColors.TEXT_SECONDARY)
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    Text(rule.decision === 'allow' ? '允许' : '拒绝')
                      .fontSize(12)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(rule.decision === 'allow' ? AppColors.LINK : AppColors.BROWN)
                      .width(46)
                      .height(30)
                      .textAlign(TextAlign.Center)
                      .backgroundColor('rgba(255,255,255,0.52)')
                      .borderRadius(10)
                      .onClick(() => {
                        this.onToggle(rule.host, rule.resource, rule.decision === 'allow' ? 'deny' : 'allow');
                      })
                    Text('删除')
                      .fontSize(12)
                      .fontColor(AppColors.BROWN_WARM)
                      .width(42)
                      .height(30)
                      .textAlign(TextAlign.Center)
                      .backgroundColor('rgba(255,255,255,0.52)')
                      .borderRadius(10)
                      .onClick(() => {
                        this.onRemove(rule.host, rule.resource);
                      })
                  }
                  .width('100%')
                  .padding(12)
                  .alignItems(VerticalAlign.Center)
                  .borderRadius(18)
                  .clip(true)
                  .border({ width: 0.8, color: 'rgba(255,255,255,0.42)' })
                  .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.THIN))
                }, (rule: SitePermissionRule) => rule.host + '|' + rule.resource + '|' + rule.decision)
              }
              .width('100%')
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .align(Alignment.Top)
            .padding({ left: 16, right: 16, top: 10, bottom: 24 + this.bottomInset })
          }
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
  }
}

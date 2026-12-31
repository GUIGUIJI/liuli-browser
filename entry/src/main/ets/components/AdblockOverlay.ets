import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { AdblockSub, CustomAdRule, ADBLOCK_SUBS } from '../common/AdblockEngine';
import { GlassBackButton } from './GlassBackButton';

@Component
export struct AdblockOverlay {
  @Prop enabled: boolean = false;
  @Prop autoLabel: string = '';
  @Prop updatedAt: string = '';
  @Prop subs: AdblockSub[] = [];
  @Prop showSubForm: boolean = false;
  @Prop subTitleInput: string = '';
  @Prop subUrlInput: string = '';
  @Prop updating: boolean = false;
  @Prop subStatus: string = '';
  @Prop ruleInput: string = '';
  @Prop customRules: CustomAdRule[] = [];
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  onClose: () => void = () => {};
  onToggle: () => void = () => {};
  onSetAuto: (label: string) => void = () => {};
  onToggleSubForm: () => void = () => {};
  onSubTitleChange: (v: string) => void = () => {};
  onSubUrlChange: (v: string) => void = () => {};
  onAddSub: () => void = () => {};
  onRemoveSub: (url: string) => void = () => {};
  onRefreshRules: () => void = () => {};
  onRuleInputChange: (v: string) => void = () => {};
  onAddRule: () => void = () => {};
  onToggleRule: (idx: number) => void = () => {};
  onRemoveRule: (idx: number) => void = () => {};

  build() {
    Stack() {
      Column() {
        Row() {
          GlassBackButton({ color: this.chromeText, onBack: () => { this.onClose(); } })
          Text('广告拦截')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.chromeText)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Row()
            .width(40)
            .height(40)
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        Scroll() {
          Column({ space: 12 }) {
            Row() {
              Column({ space: 3 }) {
                Text('启用广告拦截')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                Text(this.enabled ? '已开启 · 打开网页时自动隐藏和拦截广告' : '已关闭 · 打开后才会处理广告')
                  .fontSize(10)
                  .fontColor(AppColors.TEXT_SECONDARY)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text(this.enabled ? '已开启' : '已关闭')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.enabled ? AppColors.LINK : AppColors.TEXT_SECONDARY)
                .height(30)
                .padding({ left: 12, right: 12 })
                .backgroundColor('rgba(255,255,255,0.60)')
                .borderRadius(12)
                .onClick(() => {
                  this.onToggle();
                })
            }
            .width('100%')
            .padding(14)
            .alignItems(VerticalAlign.Center)
            .borderRadius(20)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Column({ space: 8 }) {
              Text('自动更新')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.TEXT_PRIMARY)
                .width('100%')
              Row({ space: 6 }) {
                ForEach(['关闭', '每天', '每三天', '每周', '每月'], (label: string) => {
                  Text(label)
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.autoLabel === label ? AppColors.WHITE : AppColors.LINK)
                    .backgroundColor(this.autoLabel === label ? AppColors.ACCENT : 'rgba(255,255,255,0.54)')
                    .textAlign(TextAlign.Center)
                    .layoutWeight(1)
                    .height(32)
                    .borderRadius(10)
                    .onClick(() => {
                      this.onSetAuto(label);
                    })
                }, (label: string) => label)
              }
              .width('100%')
              Text(this.updatedAt.length > 0 ? ('上次更新：' + this.updatedAt) : '尚未更新规则')
                .fontSize(10)
                .fontColor(AppColors.TEXT_SECONDARY)
                .width('100%')
            }
            .width('100%')
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .borderRadius(20)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Column({ space: 2 }) {
              Row() {
                Text('规则订阅')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .layoutWeight(1)
                Text(this.showSubForm ? '收起' : '+ 添加订阅')
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.LINK)
                  .padding({ left: 8, top: 4, bottom: 4 })
                  .onClick(() => {
                    this.onToggleSubForm();
                  })
              }
              .width('100%')
              .margin({ bottom: 4 })
              ForEach(ADBLOCK_SUBS, (sub: AdblockSub) => {
                Row() {
                  Text(sub.name)
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .layoutWeight(1)
                  Text('内置')
                    .fontSize(10)
                    .fontColor(AppColors.TEXT_SECONDARY)
                }
                .width('100%')
                .padding({ top: 8, bottom: 8 })
              }, (sub: AdblockSub) => sub.url)
              ForEach(this.subs, (sub: AdblockSub) => {
                Row() {
                  Column({ space: 2 }) {
                    Text(sub.name)
                      .fontSize(12)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(sub.url)
                      .fontSize(9)
                      .fontColor(AppColors.TEXT_SECONDARY)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text('删除')
                    .fontSize(11)
                    .fontColor(AppColors.WARNING)
                    .padding({ left: 8, top: 6, bottom: 6 })
                    .onClick(() => {
                      this.onRemoveSub(sub.url);
                    })
                }
                .width('100%')
                .padding({ top: 6, bottom: 6 })
              }, (sub: AdblockSub) => sub.url)
              if (this.showSubForm) {
                Divider()
                  .strokeWidth(0.6)
                  .color('rgba(20,23,31,0.12)')
                  .margin({ top: 4, bottom: 8 })
                TextInput({ text: this.subTitleInput, placeholder: '订阅标题' })
                .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
                  .fontSize(13)
                  .height(38)
                  .backgroundColor('rgba(20,23,31,0.06)')
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(10)
                  .onChange((v: string) => {
                    this.onSubTitleChange(v);
                  })
                TextInput({ text: this.subUrlInput, placeholder: '规则订阅地址（https://...）' })
                .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
                  .fontSize(12)
                  .height(38)
                  .backgroundColor('rgba(20,23,31,0.06)')
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(10)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.onSubUrlChange(v);
                  })
                Row({ space: 8 }) {
                  Text('保存订阅')
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.WHITE)
                    .backgroundColor(AppColors.ACCENT)
                    .textAlign(TextAlign.Center)
                    .layoutWeight(1)
                    .height(34)
                    .borderRadius(10)
                    .onClick(() => {
                      this.onAddSub();
                    })
                }
                .width('100%')
                .margin({ top: 8, bottom: 4 })
              }
              Row() {
                Text(this.updating ? '正在拉取全部订阅规则…' : ('共 ' + (ADBLOCK_SUBS.length + this.subs.length).toString() + ' 个订阅'))
                  .fontSize(10)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .layoutWeight(1)
                Text(this.updating ? '更新中…' : '更新规则')
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.updating ? 'rgba(52,94,133,0.45)' : AppColors.LINK)
                  .height(30)
                  .padding({ left: 12, right: 12 })
                  .backgroundColor('rgba(255,255,255,0.54)')
                  .borderRadius(10)
                  .onClick(() => {
                    if (!this.updating) {
                      this.onRefreshRules();
                    }
                  })
              }
              .width('100%')
              .padding({ top: 8, bottom: 2 })
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .borderRadius(20)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Column({ space: 2 }) {
              Text('自定义规则')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.TEXT_PRIMARY)
                .width('100%')
                .margin({ bottom: 4 })
              Row({ space: 8 }) {
                TextInput({ text: this.ruleInput, placeholder: '域名 / 选择器 / ||example.com##.ad' })
                .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
                  .fontSize(12)
                  .layoutWeight(1)
                  .height(38)
                  .backgroundColor('rgba(20,23,31,0.06)')
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .borderRadius(10)
                  .onChange((v: string) => {
                    this.onRuleInputChange(v);
                  })
                Text('添加')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.WHITE)
                  .backgroundColor(AppColors.ACCENT)
                  .textAlign(TextAlign.Center)
                  .width(56)
                  .height(38)
                  .borderRadius(10)
                  .onClick(() => {
                    this.onAddRule();
                  })
              }
              .width('100%')
              if (this.customRules.length === 0) {
                Text('暂无自定义规则，可添加屏蔽域名（ads.example.com）或隐藏选择器（.ad-box）；也可在网页工具 → 标记网页广告 中点选元素自动生成')
                  .fontSize(10)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .width('100%')
                  .padding({ top: 8, bottom: 4 })
              }
              ForEach(this.customRules, (cr: CustomAdRule, idx: number) => {
                Divider()
                  .strokeWidth(0.6)
                  .color('rgba(20,23,31,0.12)')
                  .margin({ top: 6, bottom: 2 })
                Row() {
                  Column({ space: 2 }) {
                    Text(cr.rule)
                      .fontSize(12)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(cr.enabled ? '已启用' : '已关闭')
                      .fontSize(10)
                      .fontColor(cr.enabled ? AppColors.LINK : AppColors.TEXT_SECONDARY)
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text(cr.enabled ? '关闭' : '启用')
                    .fontSize(11)
                    .fontColor(AppColors.LINK)
                    .padding({ left: 8, top: 8, bottom: 8 })
                    .onClick(() => {
                      this.onToggleRule(idx);
                    })
                  Text('删除')
                    .fontSize(11)
                    .fontColor(AppColors.WARNING)
                    .padding({ left: 8, top: 8, bottom: 8 })
                    .onClick(() => {
                      this.onRemoveRule(idx);
                    })
                }
                .width('100%')
                .padding({ top: 4, bottom: 4 })
              }, (cr: CustomAdRule, idx: number) => cr.rule + '_' + idx.toString() + '_' + (cr.enabled ? '1' : '0'))
            }
            .width('100%')
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .borderRadius(20)
            .clip(true)
            .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
            .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

            Text(this.subStatus.length > 0 ? this.subStatus :
              '订阅来源：内置 EasyList 等 5 个订阅 + 自定义订阅；自定义规则仅保存在本机。')
              .fontSize(10)
              .fontColor(this.chromeSoft)
              .width('100%')
              .padding({ left: 6, right: 6 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 24 + this.bottomInset })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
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

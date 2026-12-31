import { uiMaterial } from '@kit.ArkUI';
import { AppColors } from '../common/AppColors';
import { cardMaterial, glassButtonMaterial } from '../common/UiMaterials';
import { UserScript, BuiltinUserScript, BUILTIN_USER_SCRIPTS, builtinUserScriptId, userScriptMatchSummary, USER_SCRIPT_RUN_START, USER_SCRIPT_RUN_END } from '../common/UserScript';

@Component
export struct UserScriptsOverlay {
  @Prop enabledKind: boolean = true;
  @State showBuiltin: boolean = false;
  @State showHelp: boolean = false;
  @Prop scripts: UserScript[] = [];
  @Prop editorOpen: boolean = false;
  @Prop editId: string = '';
  @Prop nameInput: string = '';
  @Prop matchesInput: string = '';
  @Prop excludesInput: string = '';
  @Prop runAtInput: string = USER_SCRIPT_RUN_END;
  @Prop codeInput: string = '';
  @Prop bottomInset: number = 0;
  @Prop chromeText: string = '';
  @Prop chromeSoft: string = '';
  onClose: () => void = () => {};
  onToggleEnabled: () => void = () => {};
  onImport: () => void = () => {};
  onNewScript: () => void = () => {};
  onAddBuiltin: (key: string) => void = () => {};
  onEditScript: (id: string) => void = () => {};
  onDeleteScript: (id: string) => void = () => {};
  onToggleScript: (id: string, enabled: boolean) => void = () => {};
  onEditorBack: () => void = () => {};
  onNameChange: (v: string) => void = () => {};
  onMatchesChange: (v: string) => void = () => {};
  onExcludesChange: (v: string) => void = () => {};
  onRunAtChange: (v: string) => void = () => {};
  onCodeChange: (v: string) => void = () => {};
  onSaveScript: () => void = () => {};

  private enabledCount(): number {
    let n: number = 0;
    for (let i = 0; i < this.scripts.length; i++) {
      if (this.scripts[i].enabled) {
        n++;
      }
    }
    return n;
  }

  private runAtLabel(v: string): string {
    return v === USER_SCRIPT_RUN_START ? 'document-start' : 'document-end';
  }

  private builtinInstalledVersion(key: string): string {
    const id: string = builtinUserScriptId(key);
    for (let i = 0; i < this.scripts.length; i++) {
      if (this.scripts[i].id === id) {
        return this.scripts[i].version;
      }
    }
    return '';
  }

  private isBuiltinAdded(key: string): boolean {
    return this.builtinInstalledVersion(key).length > 0;
  }

  private builtinAddedCount(): number {
    let n: number = 0;
    for (let i = 0; i < BUILTIN_USER_SCRIPTS.length; i++) {
      if (this.isBuiltinAdded(BUILTIN_USER_SCRIPTS[i].key)) {
        n++;
      }
    }
    return n;
  }

  private builtinNeedsUpdate(b: BuiltinUserScript): boolean {
    const installed: string = this.builtinInstalledVersion(b.key);
    return installed.length > 0 && installed !== b.version;
  }

  private builtinActionLabel(b: BuiltinUserScript): string {
    if (this.builtinNeedsUpdate(b)) {
      return '更新';
    }
    return this.isBuiltinAdded(b.key) ? '已添加' : '添加';
  }

  @Builder
  Header() {
    Row() {
      Button(this.editorOpen ? '‹' : '✕', { type: ButtonType.Circle, stateEffect: true })
        .fontSize(this.editorOpen ? 22 : 15)
        .fontWeight(FontWeight.Medium)
        .buttonStyle(ButtonStyleMode.EMPHASIZED)
        .fontColor($r('sys.color.font_primary'))
        .padding(0)
        .width(40)
        .height(40)
        .systemMaterial(glassButtonMaterial())
        .shadow({ radius: 16, color: 'rgba(8,16,36,0.20)', offsetX: 0, offsetY: 5 })
        .onClick(() => {
          if (this.editorOpen) {
            this.onEditorBack();
          } else {
            this.onClose();
          }
        })
      Text(this.editorOpen ? (this.editId.length > 0 ? '编辑脚本' : '新建脚本') : '用户脚本')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.chromeText)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      if (this.editorOpen) {
        Text('保存')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.WHITE)
          .backgroundColor(AppColors.ACCENT)
          .textAlign(TextAlign.Center)
          .width(52)
          .height(32)
          .borderRadius(12)
          .onClick(() => {
            this.onSaveScript();
          })
      } else {
        Row()
          .width(40)
          .height(40)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  ListView() {
    Column({ space: 12 }) {
      // 总览：开关 + 导入/新建 + 统计整合为一张卡片
      Column({ space: 10 }) {
        Row() {
          Column({ space: 3 }) {
            Text('启用用户脚本')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
            Text(this.enabledKind ? '已开启 · 打开网页时按匹配规则自动注入脚本' : '已关闭 · 脚本不会注入任何网页')
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.enabledKind })
            .selectedColor(AppColors.BLUE_GRAY)
            .unselectedColor('rgba(120,130,150,0.28)')
            .onChange((v: boolean) => {
              if (v !== this.enabledKind) {
                this.onToggleEnabled();
              }
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row({ space: 10 }) {
          Text('导入 .user.js')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.WHITE)
            .backgroundColor(AppColors.ACCENT)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(36)
            .borderRadius(12)
            .onClick(() => {
              this.onImport();
            })
          Text('新建脚本')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.LINK)
            .backgroundColor('rgba(255,255,255,0.54)')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(36)
            .borderRadius(12)
            .onClick(() => {
              this.onNewScript();
            })
        }
        .width('100%')

        Text('共 ' + this.scripts.length.toString() + ' 个脚本 · 已启用 ' + this.enabledCount().toString() +
          ' 个 · 已添加内置 ' + this.builtinAddedCount().toString() + '/' + BUILTIN_USER_SCRIPTS.length.toString() +
          ' · 修改后刷新网页生效')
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

      // 已安装脚本优先展示
      Column({ space: 2 }) {
        Row() {
          Text('已安装脚本')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
          Text(this.scripts.length.toString() + ' 个')
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
        }
        .width('100%')
        .margin({ bottom: 4 })
        if (this.scripts.length === 0) {
          Column({ space: 6 }) {
            Text('暂无脚本')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
            Text('点击上方“导入 .user.js”选择油猴脚本，或“新建脚本”手动填写匹配规则与代码；也可以在下方内置脚本中一键添加。')
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
              .textAlign(TextAlign.Center)
              .lineHeight(15)
          }
          .width('100%')
          .padding({ top: 14, bottom: 14, left: 8, right: 8 })
        }
        ForEach(this.scripts, (item: UserScript) => {
          Column({ space: 0 }) {
            Divider()
              .strokeWidth(0.6)
              .color('rgba(20,23,31,0.12)')
              .margin({ top: 4, bottom: 4 })
            Row({ space: 8 }) {
              Column({ space: 3 }) {
                Row({ space: 6 }) {
                  Text(item.name)
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                  Text('v' + item.version)
                    .fontSize(9)
                    .fontColor(AppColors.TEXT_SECONDARY)
                }
                .width('100%')
                if (item.description.length > 0) {
                  Text(item.description)
                    .fontSize(10)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                }
                Text(userScriptMatchSummary(item))
                  .fontSize(9)
                  .fontColor(AppColors.LINK)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
                Text((item.enabled ? '已启用' : '已关闭') + ' · ' + this.runAtLabel(item.runAt))
                  .fontSize(9)
                  .fontColor(item.enabled ? AppColors.LINK : AppColors.TEXT_SECONDARY)
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .onClick(() => {
                this.onEditScript(item.id);
              })
              Toggle({ type: ToggleType.Switch, isOn: item.enabled })
                .selectedColor(AppColors.BLUE_GRAY)
                .unselectedColor('rgba(120,130,150,0.28)')
                .onChange((v: boolean) => {
                  if (v !== item.enabled) {
                    this.onToggleScript(item.id, v);
                  }
                })
              Text('删除')
                .fontSize(11)
                .fontColor(AppColors.WARNING)
                .padding({ left: 6, top: 8, bottom: 8 })
                .onClick(() => {
                  this.onDeleteScript(item.id);
                })
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
        }, (item: UserScript) => item.id)
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
      .borderRadius(20)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

      // 内置脚本：默认收起，点击展开
      Column({ space: 2 }) {
        Row() {
          Column({ space: 3 }) {
            Text('内置脚本')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
            Text('已添加 ' + this.builtinAddedCount().toString() + '/' + BUILTIN_USER_SCRIPTS.length.toString() +
              ' · 常用功能一键添加或更新')
              .fontSize(10)
              .fontColor(AppColors.TEXT_SECONDARY)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text(this.showBuiltin ? '↑' : '↓')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.LINK)
            .padding({ left: 12, top: 4, bottom: 4 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.showBuiltin = !this.showBuiltin;
        })
        if (this.showBuiltin) {
          ForEach(BUILTIN_USER_SCRIPTS, (b: BuiltinUserScript) => {
            Column({ space: 0 }) {
              Divider()
                .strokeWidth(0.6)
                .color('rgba(20,23,31,0.12)')
                .margin({ top: 4, bottom: 4 })
              Row({ space: 8 }) {
                Column({ space: 2 }) {
                  Text(b.name)
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                  Text(b.description)
                    .fontSize(10)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                  Text(b.matches[0] + (b.matches.length > 1 ? (' 等 ' + b.matches.length.toString() + ' 条') : ''))
                    .fontSize(9)
                    .fontColor(AppColors.LINK)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text(this.builtinActionLabel(b))
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.isBuiltinAdded(b.key) && !this.builtinNeedsUpdate(b) ? AppColors.TEXT_SECONDARY : AppColors.LINK)
                  .backgroundColor('rgba(255,255,255,0.54)')
                  .textAlign(TextAlign.Center)
                  .width(56)
                  .height(30)
                  .borderRadius(10)
                  .onClick(() => {
                    this.onAddBuiltin(b.key);
                  })
              }
              .width('100%')
              .padding({ top: 8, bottom: 8 })
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
          }, (b: BuiltinUserScript) => b.key)
        }
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
      .borderRadius(20)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

      // 使用说明：默认收起
      Column({ space: 6 }) {
        Row() {
          Text('使用说明与安全提示')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
          Text(this.showHelp ? '↑' : '↓')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.LINK)
            .padding({ left: 10, top: 4, bottom: 4 })
        }
        .width('100%')
        .onClick(() => {
          this.showHelp = !this.showHelp;
        })
        if (this.showHelp) {
          Text('• 导入标准 .user.js 文件时自动读取 @name、@namespace、@version、@description、@match、@include、@exclude、@run-at 元数据。')
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .lineHeight(15)
            .width('100%')
          Text('• 匹配规则使用 * 通配符，例如 https://*.example.com/* 或 *://*/*；任一行命中且未命中排除规则时执行脚本。')
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .lineHeight(15)
            .width('100%')
          Text('• 运行时机：document-start 在页面脚本前执行，适合修改页面环境；document-end 在 DOM 完成后执行，适合修改页面内容。')
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .lineHeight(15)
            .width('100%')
          Text('• 提供的基础 GM API：GM_getValue、GM_setValue、GM_deleteValue、GM_listValues、GM_addStyle、GM_log、GM_openInTab、GM_notification、GM_info。')
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .lineHeight(15)
            .width('100%')
          Text('• 脚本在独立函数作用域中运行，单个脚本出错不会影响页面；修改、启用或删除脚本后重新加载网页即可生效。')
            .fontSize(10)
            .fontColor(AppColors.TEXT_SECONDARY)
            .lineHeight(15)
            .width('100%')
          Text('• 安全提示：脚本可以读取和修改当前网页内容，请只安装来源可信的脚本；浏览器不会联网更新脚本。')
            .fontSize(10)
            .fontColor(AppColors.WARNING)
            .lineHeight(15)
            .width('100%')
        }
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
      .borderRadius(20)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))
    }
    .width('100%')
  }

  @Builder
  EditorView() {
    Column({ space: 12 }) {
      Column({ space: 8 }) {
        Text('基本信息')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text('脚本名称')
          .fontSize(10)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
        TextInput({ text: this.nameInput, placeholder: '例如：B站网页增强' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
          .fontSize(13)
          .height(38)
          .backgroundColor('rgba(20,23,31,0.06)')
          .fontColor(AppColors.TEXT_PRIMARY)
          .borderRadius(10)
          .onChange((v: string) => {
            this.onNameChange(v);
          })
        Text('匹配网址（每行一个，支持 * 通配符）')
          .fontSize(10)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 2 })
        TextArea({ text: this.matchesInput, placeholder: 'https://*.bilibili.com/*\nhttps://m.bilibili.com/*' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
          .fontSize(12)
          .height(76)
          .backgroundColor('rgba(20,23,31,0.06)')
          .fontColor(AppColors.TEXT_PRIMARY)
          .borderRadius(10)
          .onChange((v: string) => {
            this.onMatchesChange(v);
          })
        Text('排除网址（可选，每行一个）')
          .fontSize(10)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 2 })
        TextArea({ text: this.excludesInput, placeholder: 'https://passport.bilibili.com/*' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
          .fontSize(12)
          .height(56)
          .backgroundColor('rgba(20,23,31,0.06)')
          .fontColor(AppColors.TEXT_PRIMARY)
          .borderRadius(10)
          .onChange((v: string) => {
            this.onExcludesChange(v);
          })
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
      .borderRadius(20)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

      Column({ space: 8 }) {
        Text('运行时机')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Row({ space: 8 }) {
          Text('document-start')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.runAtInput === USER_SCRIPT_RUN_START ? AppColors.WHITE : AppColors.LINK)
            .backgroundColor(this.runAtInput === USER_SCRIPT_RUN_START ? AppColors.ACCENT : 'rgba(255,255,255,0.54)')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(34)
            .borderRadius(10)
            .onClick(() => {
              this.onRunAtChange(USER_SCRIPT_RUN_START);
            })
          Text('document-end')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.runAtInput === USER_SCRIPT_RUN_END ? AppColors.WHITE : AppColors.LINK)
            .backgroundColor(this.runAtInput === USER_SCRIPT_RUN_END ? AppColors.ACCENT : 'rgba(255,255,255,0.54)')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(34)
            .borderRadius(10)
            .onClick(() => {
              this.onRunAtChange(USER_SCRIPT_RUN_END);
            })
        }
        .width('100%')
        Text(this.runAtInput === USER_SCRIPT_RUN_START ?
          '页面脚本执行前注入，可修改 window、原型链等环境；此时 DOM 可能尚未就绪。' :
          'DOM 解析完成后注入，可直接操作页面元素与样式。')
          .fontSize(10)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(15)
          .width('100%')
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
      .borderRadius(20)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

      Column({ space: 8 }) {
        Row() {
          Text('脚本代码')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
          Text('保存后生效')
            .fontSize(9)
            .fontColor(AppColors.TEXT_SECONDARY)
        }
        .width('100%')
        TextArea({
          text: this.codeInput,
          placeholder: '// 在这里写入 JavaScript 代码\n// 可用 GM_getValue / GM_setValue / GM_addStyle / GM_log 等接口'
        })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
          .fontSize(12)
          .height(260)
          .backgroundColor('rgba(20,23,31,0.06)')
          .fontColor(AppColors.TEXT_PRIMARY)
          .borderRadius(10)
          .onChange((v: string) => {
            this.onCodeChange(v);
          })
        Text('无需填写 ==UserScript== 元数据头，页面顶部字段会自动生成；若粘贴整段油猴脚本元数据会作为普通注释忽略。')
          .fontSize(10)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(15)
          .width('100%')
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
      .borderRadius(20)
      .clip(true)
      .border({ width: 0.8, color: 'rgba(255,255,255,0.46)' })
      .systemMaterial(cardMaterial(uiMaterial.ImmersiveStyle.REGULAR))

      Row({ space: 10 }) {
        Text('取消')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.LINK)
          .backgroundColor('rgba(255,255,255,0.54)')
          .textAlign(TextAlign.Center)
          .layoutWeight(1)
          .height(40)
          .borderRadius(12)
          .onClick(() => {
            this.onEditorBack();
          })
        Text('保存脚本')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.WHITE)
          .backgroundColor(AppColors.ACCENT)
          .textAlign(TextAlign.Center)
          .layoutWeight(1)
          .height(40)
          .borderRadius(12)
          .onClick(() => {
            this.onSaveScript();
          })
      }
      .width('100%')

      if (this.editId.length > 0) {
        Text('删除此脚本')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.WARNING)
          .backgroundColor('rgba(255,255,255,0.54)')
          .textAlign(TextAlign.Center)
          .width('100%')
          .height(38)
          .borderRadius(12)
          .onClick(() => {
            this.onDeleteScript(this.editId);
          })
      }
    }
    .width('100%')
  }

  build() {
    Stack() {
      Column() {
        this.Header()
        Scroll() {
          if (this.editorOpen) {
            this.EditorView()
          } else {
            this.ListView()
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 24 + this.bottomInset })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 54 })
    }
    .width('100%')
    .height('100%')
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 }))
      .animation({ duration: 280, curve: Curve.FastOutSlowIn }))
  }
}

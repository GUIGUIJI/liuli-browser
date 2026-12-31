import { AppColors } from '../common/AppColors';
import { SettingDivider, SettingRow } from './SettingRow';

@Component
export struct WebsitePrivacySettingsPage {
  @Prop sitePermissionHostCount: number = 0;
  onOpenWebSettings: () => void = () => {};
  onOpenSitePermissions: () => void = () => {};

  build() {
    Column() {
      SettingRow({
        title: '网站设定',
        subtitle: '字体、电脑模式、UA 等',
        showToggle: false,
        actionText: '管理',
        showArrow: true,
        onRowClick: () => { this.onOpenWebSettings(); }
      })
      SettingDivider()
      SettingRow({
        title: '网站权限',
        subtitle: '已记住 ' + this.sitePermissionHostCount.toString() + ' 个网站',
        showToggle: false,
        actionText: '管理',
        showArrow: true,
        onRowClick: () => { this.onOpenSitePermissions(); }
      })
    }
    .width('100%')
  }
}

@Component
export struct BookmarkTransferSettingsPage {
  @Prop bookmarkCount: number = 0;
  onExportBookmarks: () => void = () => {};
  onImportBookmarks: () => void = () => {};

  build() {
    Column() {
      SettingRow({
        title: '导出书签',
        subtitle: '共 ' + this.bookmarkCount.toString() + ' 个',
        showToggle: false,
        actionText: '导出',
        disabled: this.bookmarkCount <= 0,
        onRowClick: () => { this.onExportBookmarks(); }
      })
      SettingDivider()
      SettingRow({
        title: '导入书签',
        subtitle: '合并到现有书签',
        showToggle: false,
        actionText: '导入',
        onRowClick: () => { this.onImportBookmarks(); }
      })
    }
    .width('100%')
  }
}

@Component
export struct SettingsTransferPage {
  onExportSettingsBackup: () => void = () => {};
  onImportSettingsBackup: () => void = () => {};

  build() {
    Column() {
      SettingRow({
        title: '导出设置备份',
        subtitle: '备份全部设置',
        showToggle: false,
        actionText: '导出',
        onRowClick: () => { this.onExportSettingsBackup(); }
      })
      SettingDivider()
      SettingRow({
        title: '导入设置备份',
        subtitle: '恢复全部设置',
        showToggle: false,
        actionText: '导入',
        onRowClick: () => { this.onImportSettingsBackup(); }
      })
    }
    .width('100%')
  }
}

@Component
export struct ExitClearItemsSettingsPage {
  @Prop tabCount: number = 0;
  @Prop historyCount: number = 0;
  @Prop downloadCount: number = 0;
  @Prop exitClearCache: boolean = false;
  @Prop exitClearCookies: boolean = false;
  @Prop exitClearHistory: boolean = false;
  @Prop exitClearDownloads: boolean = false;
  onExitClearChange: (key: string, v: boolean) => void = () => {};

  build() {
    Column() {
      SettingRow({
        title: '缓存',
        subtitle: this.tabCount.toString() + ' 个标签页',
        isOn: this.exitClearCache,
        showToggle: true,
        onSwitchChange: (v: boolean) => { this.onExitClearChange('cache', v); }
      })
      SettingDivider()
      SettingRow({
        title: 'Cookies',
        subtitle: '网站登录状态',
        isOn: this.exitClearCookies,
        showToggle: true,
        onSwitchChange: (v: boolean) => { this.onExitClearChange('cookies', v); }
      })
      SettingDivider()
      SettingRow({
        title: '浏览历史',
        subtitle: '共 ' + this.historyCount.toString() + ' 条',
        isOn: this.exitClearHistory,
        showToggle: true,
        onSwitchChange: (v: boolean) => { this.onExitClearChange('history', v); }
      })
      SettingDivider()
      SettingRow({
        title: '下载记录',
        subtitle: '共 ' + this.downloadCount.toString() + ' 个任务',
        isOn: this.exitClearDownloads,
        showToggle: true,
        onSwitchChange: (v: boolean) => { this.onExitClearChange('downloads', v); }
      })
    }
    .width('100%')
  }
}

@Component
export struct ClearNowSettingsPage {
  @Prop tabCount: number = 0;
  @Prop historyCount: number = 0;
  @Prop clearedDownloadCount: number = 0;
  onConfirmClear: (kind: string) => void = () => {};

  build() {
    Column() {
      SettingRow({
        title: '清理网页缓存',
        subtitle: this.tabCount.toString() + ' 个标签页',
        showToggle: false,
        actionText: '清理',
        onRowClick: () => { this.onConfirmClear('cache'); }
      })
      SettingDivider()
      SettingRow({
        title: '清理 Cookies',
        subtitle: '网站登录状态',
        showToggle: false,
        actionText: '清理',
        onRowClick: () => { this.onConfirmClear('cookies'); }
      })
      SettingDivider()
      SettingRow({
        title: '清理浏览历史',
        subtitle: '共 ' + this.historyCount.toString() + ' 条',
        showToggle: false,
        actionText: '清理',
        disabled: this.historyCount <= 0,
        onRowClick: () => { this.onConfirmClear('history'); }
      })
      SettingDivider()
      SettingRow({
        title: '清理下载记录',
        subtitle: '可清理 ' + this.clearedDownloadCount.toString() + ' 条',
        showToggle: false,
        actionText: '清理',
        disabled: this.clearedDownloadCount <= 0,
        onRowClick: () => { this.onConfirmClear('downloads'); }
      })
    }
    .width('100%')
  }
}

@Component
export struct OpenSourceSettingsPage {
  build() {
    Column({ space: 14 }) {
      Column({ space: 5 }) {
        Text('参考项目')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text('冲浪喵 LinysBrowser_NEXT（作者 awa_Liny）')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.INK_MUTED)
          .width('100%')
        Text('仓库地址：https://github.com/awaLiny2333/LinysBrowser_NEXT')
          .fontSize(11)
          .fontColor(AppColors.PURPLE_LINK)
          .lineHeight(17)
          .width('100%')
          .copyOption(CopyOptions.LocalDevice)
        Text('Gitee 镜像：https://gitee.com/awa_Liny/LinysBrowser_NEXT')
          .fontSize(11)
          .fontColor(AppColors.PURPLE_LINK)
          .lineHeight(17)
          .width('100%')
          .copyOption(CopyOptions.LocalDevice)
        Text('采用 MIT License。流璃浏览器参考该项目进行 ArkTS 界面与 ArkWeb 浏览器能力实现，界面与功能已独立重构。')
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(17)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      Divider()
        .strokeWidth(0.6)
        .color('rgba(20,23,31,0.10)')
      Column({ space: 4 }) {
        Text('广告过滤规则')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text('内置订阅：EasyList China、EasyList、EasyPrivacy、Anti-Adblock Filters、CJX Annoyance。')
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(17)
          .width('100%')
        Text('规则由对应开源社区维护，版权归原作者所有，请遵循各自的许可协议。应用仅通过订阅地址在线获取规则并保存在本机用于广告拦截，未修改或再分发规则源码。')
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(17)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      Divider()
        .strokeWidth(0.6)
        .color('rgba(20,23,31,0.10)')
      Column({ space: 4 }) {
        Text('系统组件')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text('界面与网页渲染使用 HarmonyOS 提供的 ArkUI 与 ArkWeb 系统组件；图标使用系统内置 Symbol 符号；未内置第三方图标库或广告过滤库。')
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(17)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      Divider()
        .strokeWidth(0.6)
        .color('rgba(20,23,31,0.10)')
      Column({ space: 4 }) {
        Text('第三方代码库')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text('当前版本未引入第三方运行时依赖库，应用代码由流璃浏览器项目自行实现。')
          .fontSize(11)
          .fontColor(AppColors.TEXT_SECONDARY)
          .lineHeight(17)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 14, bottom: 14 })
    .alignItems(HorizontalAlign.Start)
  }
}

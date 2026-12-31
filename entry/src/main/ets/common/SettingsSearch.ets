export interface SettingSearchEntry {
  title: string;
  subtitle: string;
  keywords: string;
  kind: string;
  target: string;
  stateOn: boolean;
}

export interface SettingsSearchState {
  wallpaperMode: string;
  wallpaperLabel: string;
  autoCollapse: boolean;
  autoHideEnabled: boolean;
  visibleToolbarCount: number;
  startupModeLabel: string;
  addressBarDisplayLabel: string;
  tabAutoCloseLabel: string;
  showRecent: boolean;
  showShortcutCards: boolean;
  showLogCard: boolean;
  saveHistory: boolean;
  fontFollowSystem: boolean;
  darkWeb: boolean;
  desktopMode: boolean;
  javaScriptEnabled: boolean;
  imagesAllowed: boolean;
  cookiesEnabled: boolean;
  popupEnabled: boolean;
  backNoReload: boolean;
  sitePermissionHostCount: number;
  adblockRuleCount: number;
  adblockEnabled: boolean;
  maliciousBlockEnabled: boolean;
  blockAutoRedirect: boolean;
  userScriptCount: number;
  userScriptsEnabled: boolean;
  bookmarkCount: number;
  downloadCount: number;
  downloadModeText: string;
  exitClearEnabled: boolean;
  exitClearSelectedCount: number;
  logCount: number;
  particleCount: number;
  particleStrength: number;
  hapticEnabled: boolean;
  appIconStyleLabel: string;
}

export function buildSettingSearchEntries(s: SettingsSearchState): SettingSearchEntry[] {
  const arr: SettingSearchEntry[] = [];
  arr.push({ title: '壁纸 · 渐变色', subtitle: s.wallpaperMode === 'gradient' ? '当前使用' : '使用内置粉橙蓝渐变', keywords: '壁纸 背景 渐变 默认', kind: 'action', target: 'wallpaperGradient', stateOn: false });
  arr.push({ title: '壁纸 · 灰白', subtitle: s.wallpaperMode === 'gray' ? '当前使用' : '使用默认灰白底', keywords: '壁纸 背景 灰白 白色 浅色', kind: 'action', target: 'wallpaperGray', stateOn: false });
  arr.push({ title: '壁纸 · 自定义图片', subtitle: s.wallpaperMode === 'custom' ? ('当前：' + s.wallpaperLabel) : '从相册选择图片作为背景', keywords: '壁纸 背景 自定义 图片 相册 照片', kind: 'action', target: 'wallpaperCustom', stateOn: false });
  arr.push({ title: '工具栏自动收起', subtitle: s.autoCollapse ? '已开启' : '已关闭', keywords: '工具栏 收起 隐藏 自动', kind: 'toggle', target: 'autoCollapse', stateOn: s.autoCollapse });
  arr.push({ title: '无操作自动隐藏', subtitle: s.autoHideEnabled ? '已开启' : '已关闭', keywords: '自动隐藏 无操作 顶栏 底栏', kind: 'toggle', target: 'autoHideEnabled', stateOn: s.autoHideEnabled });
  arr.push({ title: '触感反馈', subtitle: s.hapticEnabled ? '已开启' : '已关闭', keywords: '触感 反馈 震动 振动 触觉 haptic', kind: 'toggle', target: 'hapticEnabled', stateOn: s.hapticEnabled });
  arr.push({ title: '工具栏设置', subtitle: s.visibleToolbarCount.toString() + ' 个按钮 · 粒子 ' + s.particleCount.toString() + ' 个 / ' + s.particleStrength.toString() + '%', keywords: '工具栏 设置 按钮 自定义 顺序 主页 刷新 下载 粒子 数量 强度 加载 动效 进度光 底栏', kind: 'action', target: 'toolbarCustomize', stateOn: false });
  arr.push({ title: '粒子数量', subtitle: s.particleCount.toString() + ' 个 · 范围 8–60', keywords: '粒子 数量 粒子数 底栏 加载 动效 进度光 工具栏设置', kind: 'action', target: 'toolbarCustomize', stateOn: false });
  arr.push({ title: '粒子强度', subtitle: s.particleStrength.toString() + '% · 范围 20%–220%', keywords: '粒子 强度 亮度 底栏 加载 动效 进度光 工具栏设置', kind: 'action', target: 'toolbarCustomize', stateOn: false });
  arr.push({ title: '启动时打开', subtitle: s.startupModeLabel, keywords: '启动 打开 恢复 标签 网址', kind: 'overlay', target: 'startup', stateOn: false });
  arr.push({ title: '自动关闭旧标签页', subtitle: s.tabAutoCloseLabel, keywords: '标签页 自动关闭 旧标签 清理 销毁 3天 5天 7天 不访问', kind: 'overlay', target: 'tabAutoClose', stateOn: false });
  arr.push({ title: '地址栏显示内容', subtitle: s.addressBarDisplayLabel, keywords: '地址栏 标题 地址 域名 显示', kind: 'overlay', target: 'addressDisplay', stateOn: false });
  arr.push({ title: '首页显示最近访问', subtitle: s.showRecent ? '已开启' : '已关闭', keywords: '首页 最近访问 历史 首页内容', kind: 'toggle', target: 'showRecent', stateOn: s.showRecent });
  arr.push({ title: '首页显示书签与历史卡片', subtitle: s.showShortcutCards ? '已开启' : '已关闭', keywords: '首页 书签 历史 卡片 首页内容', kind: 'toggle', target: 'showShortcutCards', stateOn: s.showShortcutCards });
  arr.push({ title: '首页显示运行日志入口', subtitle: s.showLogCard ? '已开启' : '已关闭', keywords: '首页 运行日志 入口 卡片 首页内容', kind: 'toggle', target: 'showLogCard', stateOn: s.showLogCard });
  arr.push({ title: '记录浏览历史', subtitle: s.saveHistory ? '已开启' : '已关闭', keywords: '记录 浏览历史 历史 隐私', kind: 'toggle', target: 'saveHistory', stateOn: s.saveHistory });
  arr.push({ title: '字体大小', subtitle: '调整网页文字缩放与例外网站', keywords: '字体 大小 缩放 阅读 例外 站点 网站 自定义', kind: 'overlay', target: 'fontSize', stateOn: false });
  arr.push({ title: '跟随系统字体大小', subtitle: s.fontFollowSystem ? '已开启' : '已关闭', keywords: '字体 跟随系统 大小 缩放 阅读', kind: 'toggle', target: 'fontFollowSystem', stateOn: s.fontFollowSystem });
  arr.push({ title: '网页强制深色模式', subtitle: s.darkWeb ? '已开启' : '已关闭', keywords: '深色 夜间 暗色 主题', kind: 'toggle', target: 'darkWeb', stateOn: s.darkWeb });
  arr.push({ title: '电脑模式', subtitle: s.desktopMode ? '已开启' : '已关闭', keywords: '电脑 桌面 版网站 desktop', kind: 'toggle', target: 'desktopMode', stateOn: s.desktopMode });
  arr.push({ title: 'JavaScript', subtitle: s.javaScriptEnabled ? '已开启' : '已关闭', keywords: 'javascript js 脚本', kind: 'toggle', target: 'javaScriptEnabled', stateOn: s.javaScriptEnabled });
  arr.push({ title: '图片加载', subtitle: s.imagesAllowed ? '允许' : '禁止', keywords: '图片 加载 省流量', kind: 'toggle', target: 'imagesAllowed', stateOn: s.imagesAllowed });
  arr.push({ title: 'Cookies', subtitle: s.cookiesEnabled ? '允许' : '禁止', keywords: 'cookie 登录 站点数据', kind: 'toggle', target: 'cookiesEnabled', stateOn: s.cookiesEnabled });
  arr.push({ title: '弹出式窗口', subtitle: s.popupEnabled ? '允许' : '禁止', keywords: '弹出 窗口 弹窗', kind: 'toggle', target: 'popupEnabled', stateOn: s.popupEnabled });
  arr.push({ title: '返回不重载', subtitle: s.backNoReload ? '已开启' : '已关闭', keywords: '返回 重载 后退 缓存', kind: 'toggle', target: 'backNoReload', stateOn: s.backNoReload });
  arr.push({ title: '网站设定与权限', subtitle: '网站设定 · ' + s.sitePermissionHostCount.toString() + ' 个权限站点', keywords: '网站 网页 设定 权限 ua 摄像头 麦克风 定位', kind: 'overlay', target: 'websitePrivacy', stateOn: false });
  arr.push({ title: '所有网站独立设置', subtitle: '按站点覆盖全局设置', keywords: '网站 站点 独立 覆盖 设置', kind: 'overlay', target: 'siteOverrides', stateOn: false });
  arr.push({ title: '广告拦截', subtitle: s.adblockRuleCount.toString() + ' 条规则', keywords: '广告 拦截 过滤 订阅 规则', kind: 'overlay', target: 'adblock', stateOn: false });
  arr.push({ title: '广告拦截开关', subtitle: s.adblockEnabled ? '已开启' : '已关闭', keywords: '广告 拦截 开关', kind: 'toggle', target: 'adblockEnabled', stateOn: s.adblockEnabled });
  arr.push({ title: '拦截自动重定向', subtitle: s.blockAutoRedirect ? '已开启' : '已关闭', keywords: '重定向 自动跳转 跳转 拦截 防劫持 自动 redirect', kind: 'overlay', target: 'webSettings', stateOn: false });
  arr.push({ title: '广告规则自动更新', subtitle: '关闭 / 每天 / 每三天 / 每周 / 每月', keywords: '广告 拦截 规则 自动更新 订阅 周期 定时', kind: 'overlay', target: 'adblock', stateOn: false });
  arr.push({ title: '用户脚本', subtitle: (s.userScriptsEnabled ? '已开启 · ' : '已关闭 · ') + '共 ' + s.userScriptCount.toString() + ' 个', keywords: '用户脚本 脚本 油猴 userscript tampermonkey 注入 扩展 gm api 匹配', kind: 'overlay', target: 'userScripts', stateOn: false });
  arr.push({ title: '书签管理', subtitle: '搜索、新建、编辑、排序书签', keywords: '书签 bookmark 收藏', kind: 'overlay', target: 'bookmarks', stateOn: false });
  arr.push({ title: '导入/导出书签', subtitle: '共 ' + s.bookmarkCount.toString() + ' 个', keywords: '书签 导出 导入 备份 恢复', kind: 'overlay', target: 'bookmarkTransfer', stateOn: false });
  arr.push({ title: '下载管理', subtitle: s.downloadCount.toString() + ' 个任务 · ' + s.downloadModeText, keywords: '下载 文件 任务 保存 位置 目录 路径', kind: 'overlay', target: 'downloads', stateOn: false });
  arr.push({ title: '下载保存位置', subtitle: s.downloadModeText, keywords: '下载 保存 位置 路径 目录 文件夹 询问 每次', kind: 'overlay', target: 'downloads', stateOn: false });
  arr.push({ title: '退出时自动清理', subtitle: s.exitClearEnabled ? '已开启' : '已关闭', keywords: '退出 清理 缓存 cookie 历史 下载', kind: 'toggle', target: 'exitClearEnabled', stateOn: s.exitClearEnabled });
  arr.push({ title: '导入/导出设置', subtitle: '备份与恢复', keywords: '设置 备份 导出 导入 恢复', kind: 'overlay', target: 'settingsTransfer', stateOn: false });
  arr.push({ title: '退出清理项目', subtitle: '已选 ' + s.exitClearSelectedCount.toString() + ' 项', keywords: '退出 清理 项目 缓存 cookie 历史 下载', kind: 'overlay', target: 'exitClearItems', stateOn: false });
  arr.push({ title: '立即清理数据', subtitle: '缓存、Cookies、历史、下载', keywords: '立即 清理 缓存 cookie 历史 下载', kind: 'overlay', target: 'clearNow', stateOn: false });
  arr.push({ title: '运行日志', subtitle: '共 ' + s.logCount.toString() + ' 条', keywords: '日志 查看 复制 导出 调试 排错 崩溃', kind: 'overlay', target: 'logs', stateOn: false });
  arr.push({ title: '恶意网址拦截', subtitle: s.maliciousBlockEnabled ? '已开启' : '已关闭', keywords: '恶意 网址 拦截 钓鱼 诈骗 病毒 木马 安全 警告 风险 malicious phishing', kind: 'toggle', target: 'maliciousBlockEnabled', stateOn: s.maliciousBlockEnabled });
  arr.push({ title: '查看使用引导', subtitle: '重新查看首次使用说明', keywords: '引导 首次 使用 教程 欢迎 新手 onboarding 帮助 说明', kind: 'overlay', target: 'onboarding', stateOn: false });
  arr.push({ title: '开源项目说明', subtitle: '参考项目、过滤规则与许可', keywords: '开源 项目 说明 许可 license 版权 easylist 广告过滤 参考 冲浪喵 LinysBrowser github gitee mit', kind: 'overlay', target: 'openSource', stateOn: false });
  arr.push({ title: '应用图标', subtitle: '当前：' + s.appIconStyleLabel, keywords: '应用图标 图标 桌面 切换 外观 流璃', kind: 'overlay', target: 'about', stateOn: false });
  arr.push({ title: '关于 流璃浏览器', subtitle: '版本信息 · 应用图标', keywords: '关于 版本 信息 应用 图标 liuli browser', kind: 'overlay', target: 'about', stateOn: false });
  return arr;
}

export function filterSettingSearchEntries(entries: SettingSearchEntry[], query: string): SettingSearchEntry[] {
  const q: string = query.trim().toLowerCase();
  if (q.length === 0) {
    return [];
  }
  const tokens: string[] = q.split(' ').filter((t: string) => t.length > 0);
  return entries.filter((e: SettingSearchEntry) => {
    const haystack: string = (e.title + ' ' + e.subtitle + ' ' + e.keywords).toLowerCase();
    for (let i = 0; i < tokens.length; i++) {
      if (haystack.indexOf(tokens[i]) < 0) {
        return false;
      }
    }
    return true;
  });
}

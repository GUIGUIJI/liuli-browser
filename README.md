# 流璃浏览器（Liuli Browser）

> 把光装进浏览器。

流璃（Liuli Browser）是一款 Safari 风格 × 鸿蒙沉浸光感的浏览器原型，使用 ArkTS + ArkUI + ArkWeb 构建。

当前版本：**1.1.0 Release**（实验性原型）

GitHub 仓库名：`liuli-browser`

> 项目主要用于验证 HarmonyOS 沉浸光感材质、单胶囊 / 双胶囊工具栏与 ArkWeb 浏览器能力的组合方式。界面与功能已按本人需求重构，但仍属于个人实验项目。

## 发布文件

- [RELEASE_NOTES.md](RELEASE_NOTES.md)：1.1.0 发布说明（亮点、更新、安装要求、已知限制）
- [CHANGELOG.md](CHANGELOG.md)：公开版本更新日志
- [docs/CHANGELOG-DEV.md](docs/CHANGELOG-DEV.md)：开发过程迭代记录（1.8.x 内部版本）

## 界面预览

| 起始页 | 广告拦截 |
| :---: | :---: |
| ![起始页](docs/screenshots/01-start-page.jpg) | ![广告拦截](docs/screenshots/02-adblock.jpg) |

| 网站设定 | 资源嗅探 |
| :---: | :---: |
| ![网站设定](docs/screenshots/03-site-settings.jpg) | ![资源嗅探](docs/screenshots/04-resource-sniffer.jpg) |

| 关于与图标切换 |
| :---: |
| ![关于与图标切换](docs/screenshots/05-about-icons.jpg) |

## 功能

- **网页浏览**：基于系统 ArkWeb，支持真实网页加载、标题同步、加载进度、网络错误页与重试。
- **多标签页**：普通 / 无痕模式与标签页、网格预览、缩略图截图、长按菜单、排序与左滑关闭。
- **地址栏**：搜索与网址识别、历史与搜索建议、前进后退、自定义地址栏显示内容（标题 / 地址 / 域名）。
- **书签与历史**：搜索、编辑、A-Z 排序、单条删除、同站清理、导入 / 导出。
- **下载管理**：下载任务列表、进度与状态持久化、保存位置设置；支持每次询问、自选公共文件夹（只授权一次、文件管理可见）或应用内目录。
- **广告拦截**：内置订阅源（EasyList China、EasyList、EasyPrivacy、Anti-Adblock Filters、CJX Annoyance）、自定义规则与按站点开关。
- **网站设定与权限**：字体缩放、电脑模式、User-Agent、JavaScript、图片、Cookies、弹窗、返回不重载、拦截自动重定向；支持按站点独立覆盖。
- **阅读与外观**：壁纸（渐变 / 灰白 / 自定义图片）、深色模式（跟随系统 / 深色 / 浅色）、网页强制深色、字体大小、沉浸光感材质。
- **状态栏与底栏**：状态栏模糊方式与实时预览、状态栏 / 底栏自动反色、底栏经典单胶囊 / 双胶囊双布局。
- **默认浏览器**：支持在系统设置设为默认浏览器，外部 `http` / `https` 链接直接在流璃打开。
- **应用图标**：「关于 流璃浏览器」内置 5 款图标（流光环 / 玻璃 L / 折光窗口 / 流波镜 / 玻璃棱镜），基于 API 26 `alternateIcons` 与 `setAlternateIcon` 直接切换桌面图标并持久化。
- **隐私与清理**：无痕浏览、退出时自动清理、缓存 / Cookies / 历史 / 下载记录清理、配置导入导出。
- **设置与工具**：设置搜索、工具栏按钮自定义、运行日志、保存网页、网页截图、开源项目与许可说明。
- **资源嗅探**：通过请求拦截与页面 DOM/Performance 扫描记录视频、音频、m3u8/mpd 流媒体清单与常见文档；支持分类筛选、重新扫描、复制链接、新标签打开与下载。
- **标记广告**：网页工具中进入标记模式，点选页面元素生成 CSS 选择器并写入 `##选择器` 自定义规则，立即隐藏并持久化。
- **拦截自动重定向**：网站设定中可开关；无操作时阻止主页面跨站自动跳转，最近 2.5 秒有触摸或页面首次加载 1.5 秒内放行。
- **用户脚本（轻量版油猴）**：脚本设置页支持总开关、导入 `.user.js`、手动新建/编辑/删除、单脚本启停、`@match`/`@include`/`@exclude` 通配规则与 `document-start`/`document-end` 运行时机；提供基础 GM API（`GM_getValue`、`GM_setValue`、`GM_deleteValue`、`GM_listValues`、`GM_addStyle`、`GM_log`、`GM_openInTab`、`GM_notification`、`GM_info`），内置 8 个常用脚本（解除复制限制、图片双击放大、网页护眼模式、视频倍速按钮、文章直接展开/收起、百度搜索隐藏推广、隐藏“打开App”引导、网页返回顶部按钮）可一键添加；脚本随设置备份一起导入导出。

## 运行环境

- HarmonyOS 7 / API 26（`compileSdkVersion` 与 `targetSdkVersion` 均为 26.0.0）
- DevEco Studio，开启自动签名后真机运行
- 系统设置中已开启“沉浸光感”（`ImmersiveMaterial`）
- 设备类型：phone / tablet

## 构建运行

1. 使用 DevEco Studio 打开本目录。
2. 等待 Hvigor / oh-package Sync 完成。
3. 在 DevEco Studio 中配置自动签名或选择本地签名配置。
4. 连接 HarmonyOS 7（API 26）真机或模拟器，执行 Run。
5. 若界面材质未生效，请在系统设置中确认已开启“沉浸光感”。

> 正式包名：`com.liuli.browser`。

## 项目结构

```text
liuli-browser/
├── AppScope/
│   ├── app.json5                 # 应用版本、包名、图标
│   └── resources/                # 应用级资源
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── common/           # 颜色常量、设置协议与基础工具函数
│       │   │   ├── AppColors.ets
│       │   │   ├── BrowserUtils.ets
│       │   │   ├── BookmarkHistory.ets
│       │   │   ├── DownloadUtils.ets
│       │   │   ├── RuntimeLog.ets
│       │   │   ├── ResourceSniffer.ets
│       │   │   ├── SettingsSearch.ets
│       │   │   ├── TabState.ets
│       │   │   ├── SettingsCodec.ets
│       │   │   ├── SiteRules.ets
│       │   │   ├── AdblockEngine.ets
│       │   │   └── SitePermissions.ets
│       │   ├── components/
│       │   │   ├── ResourceSnifferOverlay.ets       # 拆分出的界面组件
│       │   │   ├── AddressOverlay.ets
│       │   │   ├── AdblockOverlay.ets
│       │   │   ├── BookmarkEditOverlay.ets
│       │   │   ├── BookmarksOverlay.ets
│       │   │   ├── ContextMenuOverlay.ets
│       │   │   ├── DownloadsOverlay.ets
│       │   │   ├── FontSizeOverlay.ets
│       │   │   ├── HistoryOverlay.ets
│       │   │   ├── LogsOverlay.ets
│       │   │   ├── FindBar.ets
│       │   │   ├── ErrorPage.ets
│       │   │   ├── OptionSheet.ets
│       │   │   ├── SettingRow.ets
│       │   │   ├── SettingsOverlay.ets
│       │   │   ├── SettingsSubpageOverlay.ets
│       │   │   ├── ShareOverlay.ets
│       │   │   ├── SiteDetailOverlay.ets
│       │   │   ├── SiteOverridesOverlay.ets
│       │   │   ├── SitePermissionsOverlay.ets
│       │   │   ├── TabsOverlay.ets
│       │   │   ├── ToolbarCustomizeOverlay.ets
│       │   │   ├── ToolsOverlay.ets
│       │   │   └── WebsiteSettingsOverlay.ets
│       │   ├── entryability/     # EntryAbility
│       │   └── pages/Index.ets   # 应用主界面与全部浮层
│       ├── module.json5          # 模块配置与权限
│       └── resources/            # 颜色、字符串、图标
├── build-profile.json5           # 构建配置（API 26）
├── oh-package.json5              # 依赖配置
└── CHANGELOG.md                  # 版本记录
```

## 已知限制

- 仅适配 HarmonyOS 7 / API 26，低版本系统可能无法编译或缺少沉浸光感材质。
- 使用系统 ArkWeb 内核，不包含自定义 Chromium。
- 主界面仍集中在 `Index.ets`，颜色、基础工具和设置协议已抽离到 `common/`，界面组件尚未完全拆分。
- HTTP 4xx / 5xx 服务器错误页不会替换为内置错误页，仅处理主框架网络错误。
- 多标签页共用同一页面栈，标签较多时内存占用会上升。
- 下载、导入导出等能力依赖系统接口与设备文件管理器，不同设备行为可能略有差异。
- 尚未提供自动化测试与 CI 构建。

## 开源说明与致谢

- 参考项目：[冲浪喵 LinysBrowser_NEXT](https://github.com/awaLiny2333/LinysBrowser_NEXT)（作者 awa_Liny，MIT License）
- 广告过滤规则：EasyList China、EasyList、EasyPrivacy、Anti-Adblock Filters、CJX Annoyance，版权归各规则作者所有，应用仅在线订阅并用于本机拦截。
- 界面与网页渲染使用 HarmonyOS 提供的 ArkUI、ArkWeb 与系统 Symbol。

## 许可证

本项目采用 [MIT License](LICENSE)。

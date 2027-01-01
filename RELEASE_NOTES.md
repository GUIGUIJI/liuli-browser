# 流璃浏览器 1.1.0 发布说明

> 把光装进浏览器。

- **版本**：1.1.0 Release（versionCode `1010000`）
- **发布日期**：2027-01-01
- **包名**：`com.liuli.browser`
- **平台**：HarmonyOS 7 / API 26（phone / tablet）
- **仓库名**：`liuli-browser`

## 版本定位

流璃浏览器在 1.0.0 基础上的体验更新版本，重点改进状态栏 / 底栏外观、深浅色与窗口切换稳定性，并补充默认浏览器支持。界面与功能基于 HarmonyOS 原生 ArkUI / ArkWeb 实现。

## 核心亮点

- **原生网页浏览**：ArkWeb 内核加载、进度与标题同步、错误页重试、无痕模式、多标签预览与缩略图。
- **沉浸光感界面**：统一玻璃卡片、悬浮底栏、5 款可切换桌面图标、渐变 / 灰白 / 自定义壁纸。
- **状态栏与底栏**：支持网页内模糊、backdropBlur、backgroundEffect、BlurStyle.Thin、沉浸与关闭；状态栏 / 底栏按网页亮度自动反色。
- **底栏双布局**：经典单胶囊与双胶囊自由切换，双胶囊可自定义外显项与顺序。
- **深色模式**：支持跟随系统 / 深色 / 浅色，网页强制深色可仅在深色模式下生效，支持全局压暗。
- **默认浏览器**：支持外部 `http` / `https` 链接直接在流璃中打开。
- **站点级精细控制**：逐站点覆盖 JavaScript、图片、弹窗、字体、UA、电脑模式、Cookies、返回不重载，并支持拦截自动重定向。
- **广告拦截与扩展**：多订阅源 + 自定义规则、网页点选标记广告、轻量用户脚本（兼容常用 GM API，内置 8 个脚本）。
- **资源嗅探与本地优先**：发现页面视频、音频、m3u8 / mpd 流媒体清单与文档；设置、书签、历史、下载记录、权限与站点配置全部本地持久化，支持备份导入 / 导出。
- **隐私保护**：无痕日志仅记录域名；退出自动清理；权限按「网站 + 权限项」记忆。

## 1.1.0 更新内容

### 新增功能

- 底栏双布局：支持经典单胶囊 / 双胶囊切换，可自定义外显项与顺序。
- 底栏反色：按网页底部亮度自动切换图标与文字深浅。
- 状态栏模糊方式：支持网页内模糊、系统模糊、沉浸与关闭，带实时预览。
- 深色模式：支持跟随系统 / 深色 / 浅色，新增全局压暗与仅深色生效。
- 默认浏览器：支持外部 `http` / `https` 链接直接在流璃打开。

### Bug 修复

- 修复系统深浅色切换后网页空白、透出壁纸的问题。
- 修复全屏视频黑边导致状态栏 / 底栏反色错误。
- 修复深色站点、固定顶栏与强制深色页图标反色异常。
- 修复状态栏模糊层透底、压住网页及固定导航被遮挡。
- 修复 B 站视频播放时背景先黑后白。
- 修复 Bing 滚动停止后顶部搜索栏露出偏慢。
- 修复底栏流光 / 粒子溢出圆角，以及 A 布局缺少跟手形变。
- 修复旧备份覆盖状态栏模式、沉浸模式首屏异常及切换标签高度不一致。
- 修复设置搜索「触感反馈」点击后不切换状态。

## 安装与构建

本发布附件为 **完整源码工程 zip**，不是已签名 HAP。安装到真机需要：

1. 使用 DevEco Studio 打开解压后的 `GlassBrowser`（或 `liuli-browser`）目录。
2. 等待 Hvigor / oh-package Sync 完成。
3. 配置自动签名或本地签名。
4. 连接 HarmonyOS 7 / API 26 真机，执行 Run 或 Build Hap。
5. 系统设置中如未开启「沉浸光感」，玻璃材质可能不会按预期显示。

## 权限说明

- 网络：`ohos.permission.INTERNET`
- 振动反馈：`ohos.permission.VIBRATE`
- 持久文件访问：`ohos.permission.FILE_ACCESS_PERSIST`
- 定位：`ohos.permission.APPROXIMATELY_LOCATION`、`ohos.permission.LOCATION`
- 摄像头 / 麦克风：`ohos.permission.CAMERA`、`ohos.permission.MICROPHONE`
- 运动传感器：`ohos.permission.ACCELEROMETER`、`ohos.permission.GYROSCOPE`
- 手势检测：`ohos.permission.DETECT_GESTURE`
- 默认浏览器：`ohos.permission.DEFAULT_WEB_BROWSER`

权限仅在对应网页功能触发时按站点向用户申请并记录，不用于后台采集。

## 已知限制

- 仅适配 HarmonyOS 7 / API 26，低版本系统可能无法编译或缺少沉浸光感材质。
- 使用系统 ArkWeb 内核，不包含自带 Chromium。
- 系统 Cookies 策略接口为全局状态，多标签并发加载时按活动标签同步，极端情况下仍受系统限制。
- HTTP 4xx / 5xx 服务器错误页不会替换为内置错误页，仅处理主框架网络错误。
- 多标签共用同一页面栈，标签较多时内存占用会上升。
- 下载、导入导出依赖系统文件选择器，不同设备行为可能略有差异。
- 尚未提供自动化测试与 CI 构建。

## 开源与致谢

- 参考项目：[冲浪喵 LinysBrowser_NEXT](https://github.com/awaLiny2333/LinysBrowser_NEXT)（作者 awa_Liny，MIT License）
- 广告规则：EasyList China、EasyList、EasyPrivacy、Anti-Adblock Filters、CJX Annoyance，版权归各规则作者所有，仅在线订阅并用于本机拦截。
- 界面与网页渲染使用 HarmonyOS ArkUI、ArkWeb 与系统 Symbol。

## 许可证

本项目采用 MIT License，详见 [LICENSE](LICENSE)。

## 后续开发：底栏双胶囊调整

- 移除顶部三按钮，地址搜索独立为左侧搜索胶囊；其余功能与顶部三项合并进右侧功能胶囊。
- 收起态默认外显后退 / 前进 / 刷新 / 设置（最多 4 个，可自定义），展开后 6 列 2 行展示全部 12 项；动画与预览页一致（0.36s 展开、地址延迟淡出、内容淡入）。

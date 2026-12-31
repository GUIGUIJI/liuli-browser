# 流璃浏览器 1.0.0 发布说明

> 把光装进浏览器。

- **版本**：1.0.0 Release（versionCode `1000000`）
- **发布日期**：2026-12-31
- **包名**：`com.liuli.browser`
- **平台**：HarmonyOS 7 / API 26（phone / tablet）
- **仓库名**：`liuli-browser`

## 版本定位

流璃浏览器的首个公开版本，也是经过真机回归的稳定基线版本。界面采用 Safari 风格的单胶囊工具栏与鸿蒙沉浸光感材质，核心浏览、扩展和隐私能力均基于 HarmonyOS 原生 ArkUI / ArkWeb 实现。

## 核心亮点

- **原生网页浏览**：ArkWeb 内核加载、进度与标题同步、错误页重试、无痕模式、多标签预览与缩略图。
- **沉浸光感界面**：统一玻璃卡片、悬浮底栏、5 款可切换桌面图标、渐变 / 灰白 / 自定义壁纸。
- **站点级精细控制**：逐站点覆盖 JavaScript、图片、弹窗、字体、UA、电脑模式、Cookies、返回不重载，并支持拦截自动重定向。
- **广告拦截与扩展**：多订阅源 + 自定义规则、网页点选标记广告、轻量用户脚本（兼容常用 GM API，内置 8 个脚本）。
- **资源嗅探**：发现页面视频、音频、m3u8 / mpd 流媒体清单与文档，支持筛选、复制、新标签打开和下载。
- **本地优先**：设置、书签、历史、下载记录、权限与站点配置全部本地持久化，支持设置备份导入 / 导出。
- **隐私保护**：无痕日志仅记录域名；退出自动清理；权限按「网站 + 权限项」记忆。

## 1.0.0 重点修复与收尾

- 跨站跳转首次加载即使用目标站点配置，不再慢一页生效。
- 「网站设定」子页修改后当前值实时刷新。
- 顶部三按钮栏空白区域触摸透传给网页，仅三个按钮拦截点击。
- 启动页图标改为透明圆角。
- 应用图标切换增加并发保护，恢复设置 / 导入备份时同步桌面图标。
- 无痕页面运行日志不写入完整 URL。
- 设置备份导入增加字段级类型校验与数据清洗，修复标签自动关闭天数未参与设置合并的问题。
- 设置持久化只写变化的 key；关闭标签时清理站点 host 缓存；退出时清理轮询与延时定时器。
- 开始页「最近访问 / 书签 / 下载」卡片精简，总高度由约 196px 降至 136px。
- 版本号统一由 `entry/src/main/ets/common/AppMeta.ets` 读取。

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

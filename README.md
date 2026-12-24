# 鸿蒙亮览（HarmonyBrightBrowser）

鸿蒙亮览以 [Aira Browser Community](https://github.com/mason173/aira-browser/tree/5e75a7fb752bfb2c1f9246c89f1af5eec53e9e9f) 的鸿蒙客户端为底座。ArkTS、ArkUI 和原生模块源码都随仓库交付，DevEco Studio 可以从源码构建应用。网页由 HarmonyOS 自带的 ArkWeb（Chromium）渲染。

## 使用方法

- **普通浏览**支持地址栏搜索、多标签、书签、历史、下载、无痕窗口和网页站点设置。
- 在浏览器工具菜单选择「展示模式」。普通标签页会以当前 HTTP 或 HTTPS 网址进入展示，首页和无痕标签则从空白页开始。
- 展示模式默认沉浸式全屏并保持当前窗口常亮。首次确认 OLED 烧屏提示后，应用会记住确认状态。
- 点左上角「☰」或从屏幕右侧稍靠里向左滑，展开包含网址栏、跳转和扫码的导航栏。约 8 秒无操作后导航栏收起。
- 导航栏展开后，再点左上角「☰」可以使用前进、后退、刷新、常亮、横竖屏和全屏切换。选择「退出展示」返回原来的浏览窗口。
- 展示模式的相机权限在点击「扫码」时申请。系统返回手势优先执行网页后退，网页没有上一页时退出展示。

## 从源码构建

1. 安装支持 HarmonyOS NEXT API 26 的 DevEco Studio 和 HarmonyOS SDK。目标设备需要 API 26 或更新版本。
2. 从仓库根目录运行 `npm ci`，安装构建校验和脚本生成工具。
3. 用 DevEco Studio 打开 `AiraBrowser/` 并同步 OHPM 依赖。要安装到设备，用普通调试签名配置包名 `com.example.harmonybrightbrowser`，再运行 `entry`。也可以从这个目录使用 DevEco Studio 自带的 `hvigorw --mode module -p product=default -p module=entry@default -p buildMode=debug assembleHap` 生成 HAP。

签名配置和证书只保存在本机。Community 构建使用本地浏览数据，Aira 的官方账号和云服务需要独立的发行能力。

## 源码导览

应用代码位于 `AiraBrowser/entry/src/main/ets/`。

| 目录 | 负责功能 |
| --- | --- |
| `app/pages/BrowserShellPage.ets` | 浏览主界面和标签页、导航栏、菜单的连接 |
| `core/browser/` | 标签生命周期、网页导航、窗口和工具菜单 |
| `services/web/` | ArkWeb 运行时和网页能力 |
| `features/brightDisplay/` | 鸿蒙亮览展示模式、窗口常亮、安全区域、扫码和旋转 |
| `data/` | 浏览数据和偏好设置 |
| `../cpp/` | C++ 下载模块和本地网络诊断 |

## 已知限制

- 展示模式的常亮仅在当前窗口位于前台时生效。系统返回手势仍由系统接收。
- 展示模式使用独立窗口重新打开网址。当前标签的滚动位置、表单内容和内存状态留在原标签。
- OLED 屏幕长期固定画面存在烧屏风险，展示模式仅适合短期使用。
- 网页兼容性取决于设备自带的 ArkWeb 版本。上游 Rust 广告过滤封装声明了单独的专有许可，本发行版移除了该模块。

## 源码与许可

上游版本是 Aira Browser Community 的提交 `5e75a7fb752bfb2c1f9246c89f1af5eec53e9e9f`。本项目保留上游 [GPL-3.0 许可证](LICENSE)、[第三方许可声明](THIRD_PARTY_NOTICES.md) 和[商标政策](TRADEMARKS.md)。

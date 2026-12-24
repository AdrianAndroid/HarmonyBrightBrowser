# 鸿蒙亮览（HarmonyBrightBrowser）

鸿蒙亮览是适合短期网页展示的轻量浏览器，使用 HarmonyOS 自带的 ArkWeb 和系统扫码界面。应用包名为 `com.example.harmonybrightbrowser`。

## 编译与安装

1. 用支持 HarmonyOS 26 SDK 的 DevEco Studio 打开仓库根目录，等待 Hvigor 同步完成。
2. 在设备管理器中选择 HarmonyOS NEXT 5.0.0（API 12）或更高版本的手机或平板。扫码需要配备相机且支持系统 Scan Kit 的设备。
3. 调试安装前，在 DevEco Studio 的 **File → Project Structure → Signing Configs** 配置调试签名，然后运行 `entry`。仓库内的构建配置可以生成未签名 HAP，签名需要由本机 DevEco Studio 配置。

## 使用方法

- 启动后默认显示全屏空白网页，并开启窗口常亮。首次确认 OLED 烧屏提示后，应用会记住确认状态。
- 点击左上角的半透明菜单按钮（☰），展开顶部导航栏。也可以从屏幕右侧稍靠里向左滑动打开。静置约 8 秒，导航栏会自动收起。
- 导航栏中间是网址栏，右侧是「扫码」。输入网址后点「跳转」。手工输入省略协议时使用 HTTPS。也可以点「扫码」，授权相机后扫描 HTTP 或 HTTPS 链接二维码。
- 导航栏展开后，再点左上角的菜单，可后退、前进、刷新、切换屏幕常亮及全屏，也可手动收起导航栏。点「旋转屏幕」可在横屏和竖屏之间切换。系统返回手势会优先后退一页，网页无上一页时退出应用。

## 已知限制

- 常亮仅对前台窗口生效。应用进入后台后，屏幕休眠由系统管理。
- 系统返回手势仍有效。使用右侧呼出导航栏时，从系统返回热区稍靠里的位置起滑。
- OLED 屏幕长期固定画面存在烧屏风险，本应用仅适合短期展示使用。
- 网页兼容性取决于设备自带的 ArkWeb 版本。

## 官方接口

- [ArkWeb 页面加载](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/web-page-loading/)
- [Scan Kit 系统扫码界面](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/scan-scanbarcode/)
- [窗口沉浸式开发](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/immersive-window-feature/)

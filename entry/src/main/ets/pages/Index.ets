import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { BusinessError } from '@kit.BasicServicesKit';
import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { scanBarcode, scanCore } from '@kit.ScanKit';
import { BROWSER_WINDOW, setFullscreen, START_FULLSCREEN, START_KEEP_AWAKE } from '../common/BrowserWindow';
import { parseWebAddress } from '../common/WebAddress';

const BLANK_PAGE = 'about:blank';
const NOTICE_KEY = 'oled_notice_acknowledged';
const PANEL_IDLE_MS = 8000;
const SCAN_CANCELLED = 1000500002;

@Entry
@Component
struct Index {
  @State private panelOpen: boolean = false;
  @State private keepAwake: boolean = true;
  @State private fullscreen: boolean = true;
  @State private addressInput: string = '';
  @State private canGoBack: boolean = false;
  @State private canGoForward: boolean = false;
  @State private changingFullscreen: boolean = false;
  @State private changingKeepAwake: boolean = false;

  private readonly webController: webview.WebviewController = new webview.WebviewController();
  private activeWindow?: window.Window;
  private webReady: boolean = false;
  private scanning: boolean = false;
  private panelTimer: number = -1;

  aboutToAppear(): void {
    const storage = this.getUIContext().getSharedLocalStorage();
    this.activeWindow = storage?.get<window.Window>(BROWSER_WINDOW);
    this.fullscreen = storage?.get<boolean>(START_FULLSCREEN) ?? false;
    this.keepAwake = storage?.get<boolean>(START_KEEP_AWAKE) ?? false;
    this.showOledNotice();
  }

  aboutToDisappear(): void {
    this.stopPanelTimer();
  }

  onPageHide(): void {
    this.hidePanel();
  }

  onBackPress(): boolean {
    // 使用页面的标准返回回调。Web 有上一页时先后退，否则结束当前 Ability。
    if (this.goBack()) {
      return true;
    }
    const context = this.getAbilityContext();
    if (!context) {
      return false;
    }
    context.terminateSelf().catch(() => this.notify('暂时无法退出应用'));
    return true;
  }

  private getAbilityContext(): common.UIAbilityContext | undefined {
    return this.getUIContext().getHostContext() as common.UIAbilityContext | undefined;
  }

  private notify(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message });
  }

  private async showOledNotice(): Promise<void> {
    const context = this.getAbilityContext();
    if (!context) {
      return;
    }
    let store: preferences.Preferences | undefined;
    try {
      store = await preferences.getPreferences(context, 'browser_preferences');
      if (await store.get(NOTICE_KEY, false) === true) {
        return;
      }
    } catch (_) {
      hilog.warn(0x0000, 'HarmonyBrightBrowser', '读取烧屏提示状态失败');
    }

    try {
      // 确认后立即写入并刷盘，后续启动沿用同一标记。
      this.getUIContext().showAlertDialog({
        title: '提示',
        message: 'OLED 屏幕长期固定画面存在烧屏风险，本应用仅适合短期展示使用。',
        autoCancel: false,
        confirm: {
          value: '知道了',
          action: async () => {
            try {
              if (store) {
                await store.put(NOTICE_KEY, true);
                await store.flush();
              }
            } catch (_) {
              hilog.warn(0x0000, 'HarmonyBrightBrowser', '保存烧屏提示状态失败');
            }
          }
        }
      });
    } catch (_) {
      hilog.warn(0x0000, 'HarmonyBrightBrowser', '无法显示烧屏提示');
    }
  }

  private showPanel(): void {
    if (this.panelOpen || this.scanning) {
      return;
    }
    const address = this.webReady ? this.webController.getUrl() : BLANK_PAGE;
    this.addressInput = address === BLANK_PAGE ? '' : address;
    this.updateNavigation();
    this.getUIContext().animateTo({ duration: 220, curve: Curve.EaseOut }, () => {
      this.panelOpen = true;
    });
    this.resetPanelTimer();
  }

  private hidePanel(): void {
    this.stopPanelTimer();
    if (!this.panelOpen) {
      return;
    }
    this.getUIContext().getFocusController().clearFocus();
    this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseIn }, () => {
      this.panelOpen = false;
    });
  }

  private stopPanelTimer(): void {
    if (this.panelTimer !== -1) {
      clearTimeout(this.panelTimer);
      this.panelTimer = -1;
    }
  }

  private resetPanelTimer(): void {
    this.stopPanelTimer();
    if (this.panelOpen) {
      this.panelTimer = setTimeout(() => this.hidePanel(), PANEL_IDLE_MS);
    }
  }

  private openAddress(): void {
    const address = parseWebAddress(this.addressInput, true);
    if (!address) {
      this.notify('请输入有效的网页链接');
      return;
    }
    this.loadAddress(address);
  }

  private loadAddress(address: string): void {
    if (!this.webReady) {
      this.notify('网页组件正在准备，请稍后重试');
      return;
    }
    try {
      this.webController.loadUrl(address);
      this.hidePanel();
    } catch (_) {
      this.notify('网页加载失败，请检查网址或网络连接');
    }
  }

  private updateNavigation(): void {
    this.canGoBack = this.webReady && this.webController.accessBackward();
    this.canGoForward = this.webReady && this.webController.accessForward();
  }

  private goBack(): boolean {
    if (!this.webReady || !this.webController.accessBackward()) {
      return false;
    }
    this.webController.backward();
    return true;
  }

  private async scan(): Promise<void> {
    const context = this.getAbilityContext();
    if (!context || this.scanning) {
      return;
    }
    this.scanning = true;
    this.hidePanel();
    try {
      // 仅在用户点击扫码时动态申请相机权限。系统扫码页负责相机的开启和释放。
      const access = await abilityAccessCtrl.createAtManager()
        .requestPermissionsFromUser(context, ['ohos.permission.CAMERA']);
      if (access.authResults[0] !== abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        this.notify('相机权限未开启，可在系统设置中授权后重试');
        return;
      }
      const result = await scanBarcode.startScanForResult(context, {
        scanTypes: [scanCore.ScanType.QR_CODE],
        enableAlbum: false
      });
      const address = parseWebAddress(result.originalValue, false);
      if (address) {
        this.loadAddress(address);
      } else {
        this.notify('未识别到有效的网页链接');
      }
    } catch (error) {
      if ((error as BusinessError).code !== SCAN_CANCELLED) {
        this.notify('无法完成扫码，请检查相机权限或稍后重试');
      }
    } finally {
      this.scanning = false;
    }
  }

  private async changeKeepAwake(enabled: boolean): Promise<void> {
    const mainWindow = this.activeWindow;
    if (!mainWindow || this.changingKeepAwake) {
      return;
    }
    this.changingKeepAwake = true;
    const previous = this.keepAwake;
    this.keepAwake = enabled;
    try {
      // 开关只设置当前窗口的常亮请求，前后台生效范围由系统管理。
      await mainWindow.setWindowKeepScreenOn(enabled);
    } catch (_) {
      this.keepAwake = previous;
      this.notify('未能切换屏幕常亮，请重试');
    } finally {
      this.changingKeepAwake = false;
    }
  }

  private async changeFullscreen(): Promise<void> {
    const mainWindow = this.activeWindow;
    if (!mainWindow || this.changingFullscreen) {
      return;
    }
    this.changingFullscreen = true;
    const enabled = !this.fullscreen;
    try {
      await setFullscreen(mainWindow, enabled);
      this.fullscreen = enabled;
    } catch (_) {
      await setFullscreen(mainWindow, this.fullscreen).catch(() => {
        hilog.warn(0x0000, 'HarmonyBrightBrowser', '恢复系统栏状态失败');
      });
      this.notify('未能切换全屏，请重试');
    } finally {
      this.changingFullscreen = false;
    }
  }

  @Builder
  private controlPanel() {
    Scroll() {
      Column({ space: 12 }) {
        Row({ space: 8 }) {
          Button('扫码')
            .layoutWeight(1)
            .height(44)
            .backgroundColor('#116255')
            .onClick(() => this.scan())
          Button('关闭面板', { buttonStyle: ButtonStyleMode.TEXTUAL })
            .height(44)
            .fontColor('#243842')
            .onClick(() => this.hidePanel())
        }.width('100%')

        Row({ space: 8 }) {
          TextInput({ text: this.addressInput, placeholder: '输入网址' })
            .layoutWeight(1)
            .height(44)
            .type(InputType.URL)
            .enterKeyType(EnterKeyType.Go)
            .backgroundColor('#FFFFFF')
            .fontColor('#182B34')
            .placeholderColor('#53636B')
            .onChange((value: string) => {
              this.addressInput = value;
              this.resetPanelTimer();
            })
            .onSubmit(() => {
              this.resetPanelTimer();
              this.openAddress();
            })
          Button('跳转', { buttonStyle: ButtonStyleMode.NORMAL })
            .height(44)
            .fontColor('#174A42')
            .onClick(() => this.openAddress())
        }.width('100%')

        Row({ space: 8 }) {
          Button('后退', { buttonStyle: ButtonStyleMode.NORMAL })
            .layoutWeight(1)
            .height(44)
            .enabled(this.canGoBack)
            .onClick(() => this.goBack())
          Button('前进', { buttonStyle: ButtonStyleMode.NORMAL })
            .layoutWeight(1)
            .height(44)
            .enabled(this.canGoForward)
            .onClick(() => this.webController.forward())
          Button('刷新', { buttonStyle: ButtonStyleMode.NORMAL })
            .layoutWeight(1)
            .height(44)
            .onClick(() => this.webController.refresh())
        }.width('100%')

        Divider().color('#D4E0E1')

        Row() {
          Text('屏幕常亮')
            .layoutWeight(1)
            .fontColor('#243842')
          Toggle({ type: ToggleType.Switch, isOn: this.keepAwake })
            .accessibilityText('屏幕常亮')
            .enabled(!this.changingKeepAwake)
            .selectedColor('#116255')
            .onChange((enabled: boolean) => this.changeKeepAwake(enabled))
        }.width('100%').height(44)

        Button(this.fullscreen ? '退出全屏' : '恢复全屏', { buttonStyle: ButtonStyleMode.NORMAL })
          .width('100%')
          .height(44)
          .enabled(!this.changingFullscreen)
          .onClick(() => this.changeFullscreen())
      }
      .padding(16)
      .width('100%')
    }
    .width('100%')
    .constraintSize({ maxWidth: 320, maxHeight: '100%' })
    .padding(4)
    .backgroundColor('#F1F6F5')
    .borderRadius(20)
    .shadow(ShadowStyle.OUTER_DEFAULT_MD)
    .transition(TransitionEffect.move(TransitionEdge.END))
    .onTouch(() => this.resetPanelTimer())
    .onClick(() => this.resetPanelTimer())
  }

  build() {
    Stack({ alignContent: Alignment.End }) {
      Web({ src: BLANK_PAGE, controller: this.webController })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .onControllerAttached(() => {
          this.webReady = true;
        })
        .onPageBegin(() => this.updateNavigation())
        .onPageEnd(() => this.updateNavigation())
        .onRefreshAccessedHistory(() => this.updateNavigation())
        .onErrorReceive((event) => {
          if (event?.request.isMainFrame()) {
            this.notify('网页加载失败，请检查网址或网络连接');
          }
        })
        .onHttpErrorReceive((event) => {
          if (event?.request.isMainFrame()) {
            this.notify('网页加载失败（HTTP ' + event.response.getResponseCode() + '）');
          }
        })

      if (this.panelOpen) {
        this.controlPanel()
      } else {
        // 从右侧应用内的透明区域向左滑出面板，最外侧的系统返回手势由系统接收。
        Row()
          .width(36)
          .height('100%')
          .hitTestBehavior(HitTestMode.Transparent)
          .gesture(
            PanGesture({ direction: PanDirection.Left, distance: 28 })
              .onActionEnd(() => this.showPanel())
          )
      }

      Button('☰', { type: ButtonType.Circle })
        .width(44)
        .height(44)
        .fontSize(22)
        .fontColor(Color.White)
        .backgroundColor('#A6243842')
        .position({ x: 12, y: 12 })
        .accessibilityText(this.panelOpen ? '关闭浏览控制面板' : '打开浏览控制面板')
        .onClick(() => {
          if (this.panelOpen) {
            this.hidePanel();
          } else {
            this.showPanel();
          }
        })
    }
    .width('100%')
    .height('100%')
    .clip(true)
    .backgroundColor(Color.White)
  }
}

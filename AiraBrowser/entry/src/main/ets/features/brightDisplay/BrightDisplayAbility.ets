import { UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BROWSER_WINDOW, setFullscreen, START_FULLSCREEN, START_KEEP_AWAKE } from './BrowserWindow';

import { DISPLAY_URL, readBrightDisplayUrl } from './BrightDisplayLaunch';

const TAG = 'HarmonyBrightBrowser';

export default class BrightDisplayAbility extends UIAbility {
  private mainWindow?: window.Window;
  private initialUrl: string = 'about:blank';

  onCreate(want: Want): void {
    this.initialUrl = readBrightDisplayUrl(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    this.mainWindow = windowStage.getMainWindowSync();
    this.loadBrowser(windowStage, this.mainWindow).catch(() => {
      hilog.error(0x0000, TAG, '浏览器页面加载失败');
    });
  }

  private async loadBrowser(windowStage: window.WindowStage, mainWindow: window.Window): Promise<void> {
    // 先设置沉浸式和常亮，再挂载 Web 页面。窗口进入后台时由系统暂停常亮。
    const settings = await Promise.allSettled([
      setFullscreen(mainWindow, true),
      mainWindow.setWindowKeepScreenOn(true)
    ]);
    if (this.mainWindow !== mainWindow) {
      return;
    }
    const fullscreen = settings[0].status === 'fulfilled';
    const keepAwake = settings[1].status === 'fulfilled';
    if (!fullscreen || !keepAwake) {
      hilog.warn(0x0000, TAG, '启动时有窗口设置未生效');
    }
    const storage = new LocalStorage();
    storage.setOrCreate(BROWSER_WINDOW, mainWindow);
    storage.setOrCreate(START_FULLSCREEN, fullscreen);
    storage.setOrCreate(START_KEEP_AWAKE, keepAwake);
    storage.setOrCreate(DISPLAY_URL, this.initialUrl);
    await windowStage.loadContent('features/brightDisplay/BrightDisplayPage', storage);
  }

  onWindowStageWillDestroy(): void {
    const mainWindow = this.mainWindow;
    this.mainWindow = undefined;
    // 窗口销毁前主动释放常亮，窗口生命周期结束后也会由系统清理。
    mainWindow?.setWindowKeepScreenOn(false).catch(() => {
      hilog.warn(0x0000, TAG, '释放窗口常亮失败');
    });
  }
}

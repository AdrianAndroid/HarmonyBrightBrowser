import { window } from '@kit.ArkUI';

export const BROWSER_WINDOW = 'browserWindow';
export const START_FULLSCREEN = 'startFullscreen';
export const START_KEEP_AWAKE = 'startKeepAwake';

export async function setFullscreen(mainWindow: window.Window, enabled: boolean): Promise<void> {
  // 沉浸式布局和系统栏显隐是独立设置，导航指示条由单独的官方接口控制。
  const bars: Array<'status' | 'navigation'> = enabled ? [] : ['status', 'navigation'];
  await mainWindow.setWindowLayoutFullScreen(enabled);
  await mainWindow.setWindowSystemBarEnable(bars);
  await mainWindow.setSpecificSystemBarEnabled('navigationIndicator', !enabled);
}

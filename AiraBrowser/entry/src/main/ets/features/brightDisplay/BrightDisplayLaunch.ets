import { common, Want } from '@kit.AbilityKit';
import { parseWebAddress } from './WebAddress';

export const DISPLAY_URL = 'harmonyBright.displayUrl';

export function readBrightDisplayUrl(want: Want): string {
  const value = want.parameters?.brightDisplayUrl;
  return typeof value === 'string' ? parseWebAddress(value, false) ?? 'about:blank' : 'about:blank';
}

export function openBrightDisplay(context: common.UIAbilityContext, address: string): Promise<void> {
  return context.startAbility({
    bundleName: context.abilityInfo.bundleName,
    moduleName: 'entry',
    abilityName: 'BrightDisplayAbility',
    parameters: { brightDisplayUrl: parseWebAddress(address, false) ?? '' }
  });
}

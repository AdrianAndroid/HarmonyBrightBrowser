import { url } from '@kit.ArkTS';

export function parseWebAddress(input: string, allowMissingScheme: boolean): string | undefined {
  const value = input.trim();
  if (!value || /[\s\\]/.test(value)) {
    return undefined;
  }
  const hasWebScheme = /^https?:\/\/[^/?#]/i.test(value);
  if (!hasWebScheme && (!allowMissingScheme || value.includes('://') || /^[/?#]/.test(value))) {
    return undefined;
  }
  try {
    const address = url.URL.parseURL(hasWebScheme ? value : 'https://' + value);
    if (address.hostname && (address.protocol === 'http:' || address.protocol === 'https:')) {
      return address.href;
    }
  } catch (_) {
    return undefined;
  }
  return undefined;
}

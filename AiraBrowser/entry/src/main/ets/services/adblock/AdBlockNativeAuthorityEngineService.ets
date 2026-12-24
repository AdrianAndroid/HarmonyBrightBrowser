import { AdBlockRequestEvaluationInput } from './AdBlockRequestEvaluationModels';

export interface AdBlockNativeAuthorityEvaluation {
  shouldBlock: boolean;
  cspDirectives: string;
  redirectDataUrl: string;
  rewrittenUrl: string;
}

export interface AdBlockNativeCosmeticResources {
  hideSelectorsJson: string;
  proceduralActionsJson: string;
  exceptionsJson: string;
  injectedScript: string;
  generichide: boolean;
}

export interface AdBlockNativeAuthorityBuildResult {
  handle: number;
  networkRuleCount: number;
  cosmeticRuleCount: number;
  ruleCount: number;
}

// 此发行版未打包上游许可另有标注的原生过滤引擎。浏览仍按 ArkWeb 原有行为执行。
export class AdBlockNativeAuthorityEngineService {
  async buildEngine(_rulesetPath: string): Promise<AdBlockNativeAuthorityBuildResult> {
    throw new Error('This distribution does not include the native content filtering engine.');
  }

  releaseEngine(_handle: number): void {
  }

  isEligible(_input: AdBlockRequestEvaluationInput): boolean {
    return false;
  }

  evaluate(_handle: number, _input: AdBlockRequestEvaluationInput): AdBlockNativeAuthorityEvaluation {
    return {
      shouldBlock: false,
      cspDirectives: '',
      redirectDataUrl: '',
      rewrittenUrl: ''
    };
  }

  getCosmeticResources(
    _handle: number,
    _url: string,
    _classesJson: string = '[]',
    _idsJson: string = '[]'
  ): AdBlockNativeCosmeticResources {
    return {
      hideSelectorsJson: '[]',
      proceduralActionsJson: '[]',
      exceptionsJson: '[]',
      injectedScript: '',
      generichide: false
    };
  }

  backendVersion(): string {
    return 'unavailable';
  }
}

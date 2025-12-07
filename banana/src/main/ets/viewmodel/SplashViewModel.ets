import { ArrayUtil, DialogUtil, StrUtil } from '@pura/harmony-utils';
import { NoticeInfoBean } from '../bean/NoticeInfoBean';
import { Config } from '../bean/Config';
import NetworkConstants from '../net/NetworkConstants';
import ApiService from '../net/ApiService';
import { router } from '@kit.ArkUI';
import { Key } from '../utils/Key';

@ObservedV2
export class SplashViewModel {
  @Trace loginState: ResourceStr = '正在初始化中...'
  noticeInfo: NoticeInfoBean | null = null;
  config: Config | null = null;

  async init() {
    const fastDomain = await this.getFastBaseUrlFromEntrance();
    if (fastDomain) {
      NetworkConstants.setBaseUrl(fastDomain[0])
      this.noticeInfo = fastDomain[1]
      this.loginState = "初始化配置..."
      await this.getConfig()
      AppStorage.setAndRef(Key.noticeInfo, this.noticeInfo)
      AppStorage.setAndRef(Key.configInfo, this.config)
      // if (!CookieUtils.isLogined()) {
      //   this.loginState = "自动登录中..."
      //   await SplashViewModel.fastLogin();
      // }
      router.replaceUrl({
        url: 'pages/AcceleratePage'
      })
    } else {
      DialogUtil.showConfirmDialog({
        title: "提示",
        message: "初始化失败，请关闭应用后重试或者联系站长!",
        confirm: {
          value: "确定",
          fontColor: $r('app.color.themeColor'),
          action: () => {
            router.back()
          }
        },
        autoCancel: true
      })
    }
  }

  private async getFastBaseUrlFromEntrance(): Promise<[string, NoticeInfoBean] | undefined> {
    let fastDomain: [string, NoticeInfoBean] | undefined = undefined;
    let curDomain = NetworkConstants.getBaseUrl();
    if (StrUtil.isNotEmpty(curDomain)) {
      fastDomain = await ApiService.getUserApi(curDomain)
      if (fastDomain != null) {
        return fastDomain
      }
    }

    let domainLists: string[] = [];
    let retryEntranceTime = 2
    while (ArrayUtil.isEmpty(domainLists) && retryEntranceTime-- > 0) {
      try {
        domainLists = await this.getBaseUrls()
      } catch (e) {
      }
    }
    if (ArrayUtil.isEmpty(domainLists)) {
      return undefined;
    }

    let retryDomainTime = 2
    while (fastDomain == undefined && retryDomainTime-- > 0) {
      try {
        fastDomain = await this.getFastBaseUrl(domainLists);
      } catch (e) {
      }
    }
    return fastDomain
  }

  private async getConfig(): Promise<void> {
    let times = 3
    while (times-- > 0 && this.config == null) {
      const response = await ApiService.getConfig();
      if(response.isSuccess() && response.data){
        this.config = response.data
      }
    }
  }

  private async getFastBaseUrl(baseUrls: string[]): Promise<[string, NoticeInfoBean] | undefined> {
    try {
      // 通过baseurl列表，构建一个public api列表 测试最快的baseurl
      const promises = baseUrls.map((baseUrl: string) => {
        return new Promise<[string, NoticeInfoBean]>(async (resolve, reject) => {
          const result = await ApiService.getUserApi(baseUrl);
          if(result){
            resolve(result)
          }else{
            reject()
          }
        })
      });

      // 使用await等待Promise.any解决
      return await Promise.any(promises);
    } catch (error) {
      // 处理错误，例如所有请求都失败的情况
      console.error('All requests failed:', error);
    }
    return undefined;
  }

  private async getBaseUrls(): Promise<string[]> {
    // 创建所有请求的Promise
    const promises = NetworkConstants.entranceUrls.map((entranceUrl: string) => {
      return new Promise<string[]>(async (resolve, reject) => {
        const urls = await ApiService.getBaseUrls(entranceUrl);
        if (ArrayUtil.isNotEmpty(urls)) {
          resolve(urls)
        } else {
          reject()
        }
      })
    });
    let result : string[] = [];
    try {
      result = await Promise.any(promises);
    }catch (e) {
    }
    return result;
  }
}



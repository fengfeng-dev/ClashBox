import { PreferencesUtil, StrUtil } from '@pura/harmony-utils';
import { Key } from '../utils/Key';

class NetworkConstants {
  private curDomain: string = "";
  entranceUrls = [
    'https://bj-gzbana.oss-cn-fuzhou.aliyuncs.com/urls.json',
    'https://bj-gzgzbana.oss-cn-guangzhou.aliyuncs.com/urls.json',
    'https://yamagata-u-ncsc.s3.ap-northeast-1.amazonaws.com/v2/urls.json',
    'https://hongkong-univ-arch.s3.ap-east-1.amazonaws.com/v2/urls.json',
    'https://c0.bshub.net/v2/urls.json'
  ];
  private encryptUrls: string[] = []

  setBaseUrl(baseUrl: string) {
    this.curDomain = baseUrl;
    PreferencesUtil.putSync(Key.curDomain, this.curDomain, Key.domains)
    this.encryptUrls = [this.getLoginUrl(), this.getUserInfoUrl(), this.getFastLoginUrl()];
  }

  getBaseUrl(): string {
    if (StrUtil.isNotEmpty(this.curDomain)) {
      return this.curDomain;
    }
    this.curDomain = PreferencesUtil.getStringSync(Key.curDomain, '', Key.domains)
    return this.curDomain;
  }

  getLoginUrl(): string {
    return `${this.getBaseUrl()}/v1/login`
  }

  getRegisterUrl(): string {
    return `${this.getBaseUrl()}/auth/register`
  }

  getForgetPasswordUrl(): string {
    return `${this.getBaseUrl()}/auth/register`
  }

  getSendEmailCodeUrl(): string {
    return `${this.getBaseUrl()}/auth/sendEmailCode`
  }

  getNodeUrl(): string {
    return `${this.getBaseUrl()}/v1/link`
  }

  getUserInfoUrl(): string {
    return `${this.getBaseUrl()}/v1/userinfo`
  }

  getNoticeUrl(): string {
    return `${this.getBaseUrl()}/v1/broadcast`
  }

  getConfigUrl(): string {
    return `${this.getBaseUrl()}/v1/config`
  }

  getOnlineUrl(): string {
    return `${this.getBaseUrl()}/v1/online`
  }

  getBuyUrl(): string {
    return `${this.getBaseUrl()}/user/shop`
  }

  getPersonalCenterUrl(): string {
    return `${this.getBaseUrl()}/user`
  }

  getShareUrl(): string {
    return `${this.getBaseUrl()}/user/invite`
  }

  getUserAnnouncementUrl(): string {
    return `${this.getBaseUrl()}/user/announcement`
  }

  getRestPassUrl(): string {
    return `${this.getBaseUrl()}/password/reset_password`
  }

  getUserRegisterUrl(): string {
    return `${this.getBaseUrl()}/auth/register`
  }

  getLinkUrl(path: String): string {
    return `${this.getBaseUrl()}${path}`;
  }

  getShopUrl(): string {
    return `${this.getBaseUrl()}/user/shop?format=json`
  }

  getBuyGoodUrl(): string {
    return `${this.getBaseUrl()}/payment/purchase`
  }

  getBuyGoodResultUrl(): string {
    return `${this.getBaseUrl()}/payment/status`
  }

  getShareInfoUrl(): string {
    return `${this.getBaseUrl()}/user/invite?format=json`
  }

  getShareLinkUrl(): string {
    return `${this.getBaseUrl()}/api/v2/public`
  }

  getSubscribeInformationUrl(): string {
    return `${this.getBaseUrl()}/user/shop#`
  }

  getFastLoginUrl() {
    return `${this.getBaseUrl()}/auth/no_register`
  }

  isNeedDecrypt(url: String): boolean {
    let needDecrypt = false;
    for (let index = 0; index < this.encryptUrls.length; index++) {
      const encryptUrl = this.encryptUrls[index];
      if (url.startsWith(encryptUrl)) {
        needDecrypt = true;
        break;
      }
    }
    return needDecrypt;
  }
}

export default new NetworkConstants();
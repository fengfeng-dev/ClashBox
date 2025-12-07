import { AxiosHeaders } from '@ohos/axios';
import { DeviceUtil, StrUtil } from '@pura/harmony-utils';
import { BaseResponse } from '../bean/BaseResponse';
import { Config } from '../bean/Config';
import { EntranceInfo } from '../bean/EntranceInfo';
import { LoginResponseBean } from '../bean/LoginResponseBean';
import { NoticeInfoBean } from '../bean/NoticeInfoBean';
import { PayResponseBean } from '../bean/PayResponseBean';
import { PurchaseResult } from '../bean/PurchaseResult';
import { RegisterResponseBean } from '../bean/RegisterResponseBean';
import { SendEmailCodeResponseBean } from '../bean/SendEmailCodeResponseBean';
import { ShareInfoResponseBean } from '../bean/ShareInfoResponseBean';
import { ShopInfo, ShopInfos } from '../bean/ShopInfos';
import axiosClient from './AxiosRequest';
import NetworkConstants from './NetworkConstants';

class ApiService {

  async getConfig() {
    return axiosClient.get<BaseResponse<Config>>({
      url: NetworkConstants.getConfigUrl(),
      headers: new AxiosHeaders()
    })
  }

  async getUserApi(baseUrl: string): Promise<[string, NoticeInfoBean] | undefined> {
    const url = `${baseUrl}/api/v2/public`

    const response = await axiosClient.get<BaseResponse<NoticeInfoBean>>({
      url: url,
      headers: new AxiosHeaders()
    })

    if (response.isSuccess() && response.data) {
      return [baseUrl, response.data]
    }

    return undefined;
  }

  async getBaseUrls(entranceUrl: string) {
    const response = await axiosClient.get<BaseResponse<EntranceInfo>>({
      url: entranceUrl,
      headers: new AxiosHeaders(),
    })
    if (response.isSuccess() && response.data) {
      const urls = response.data.base_url.filter((item: string): boolean => {
        return StrUtil.isNotEmpty(item) && (item.startsWith("http://") || item.startsWith("https://"));
      });
      return urls;
    }else{
      return [];
    }
  }

  async login(username: string, password: string) {
    return axiosClient.post<BaseResponse<BaseResponse<LoginResponseBean>>>({
      url: NetworkConstants.getLoginUrl(),
      headers: new AxiosHeaders(),
      showLoading: true,
      data: {
        username: username,
        password: password
      }
    })
  }

  async register(
    nickname: string,
    email: string,
    emailCode: string,
    password: string,
    confirmPassword: string,
    inviteCode: string = "",
    email_verify: boolean = false
  ) {

    if(StrUtil.isEmpty(inviteCode)){
      inviteCode = "0"
    }
    return axiosClient.post<BaseResponse<RegisterResponseBean>>({
      url: NetworkConstants.getRegisterUrl(),
      headers: new AxiosHeaders(),
      showLoading: true,
      data: {
        device_id:DeviceUtil.getDeviceId(),
        name: nickname,
        email: email,
        passwd: password,
        repasswd: confirmPassword,
        code: inviteCode,
        email_verify: email_verify,
        emailCode: emailCode
      }
    })
  }

  async getEmailCode(email: string) {
    return axiosClient.post<BaseResponse<SendEmailCodeResponseBean>>({
      url: NetworkConstants.getRestPassUrl(),
      headers: new AxiosHeaders(),
      showLoading: true,
      data: {
        email: email
      }
    })
  }

  async resetPassword(email: string, emailCode: string, password: string, confirmPassword: string) {
    return axiosClient.post<BaseResponse<LoginResponseBean>>({
      url: NetworkConstants.getRestPassUrl(),
      headers: new AxiosHeaders(),
      showLoading: true,
      data: {
        email: email,
        emailcode: emailCode,
        passwd: password,
        repasswd: confirmPassword
      }
    })
  }

  async getUserInfo() {
    return axiosClient.get<BaseResponse<BaseResponse<LoginResponseBean>>>({
      url: NetworkConstants.getUserInfoUrl(),
      headers: new AxiosHeaders(),
      showLoading: false
    })
  }

  async getShopInfo(){
    return axiosClient.get<BaseResponse<ShopInfos>>({
      url: NetworkConstants.getShopUrl(),
      headers: new AxiosHeaders(),
      showLoading: true
    })
  }

  async getShareInfo(){
    return axiosClient.get<BaseResponse<ShareInfoResponseBean>>({
      url: NetworkConstants.getShareInfoUrl(),
      headers: new AxiosHeaders(),
      showLoading: true
    })
  }

  async purchase(payType: string, shopInfo: ShopInfo) {
    const url = `${NetworkConstants.getBuyGoodUrl()}?type=${payType}`
    return axiosClient.post<BaseResponse<PayResponseBean>>({
      url: url,
      headers: new AxiosHeaders(),
      data: {
        shopid: shopInfo.id.toString(),
        amount: shopInfo.price
      },
      showLoading: true
    })
  }

  async getPurchaseResult(type: string, pid: string)  {
    const url = `${NetworkConstants.getBuyGoodResultUrl()}?type=${type}&pid=${pid}`
    return axiosClient.get<BaseResponse<PurchaseResult>>({
      url: url,
      headers: new AxiosHeaders(),
      showLoading: false
    })
  }
}

export default new ApiService();
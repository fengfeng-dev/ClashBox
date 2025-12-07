import { AxiosError, AxiosHeaders, AxiosRequestHeaders, AxiosResponse, InternalAxiosRequestConfig } from '@ohos/axios';
import { AxiosHttpRequest } from './AxiosHttp';
import { JSON } from '@kit.ArkTS';
import { closeLoadingDialog, showLoadingDialog } from '../utils/ToastUtil';
import { BaseResponse } from '../bean/BaseResponse';
import { AppUtil, DialogUtil, LogUtil } from '@pura/harmony-utils';
import { RC4Util } from '../utils/RC4Util';
import NetworkConstants from './NetworkConstants';
import { CookieUtils } from '../utils/CookieUtils';
import { getChannel } from '../utils/ChannelUtils';
import router from '@ohos.router';
import LoginUtils from '../utils/LoginUtils';

/**
 * axios请求客户端创建
 */
const axiosClient = new AxiosHttpRequest({
  timeout: 10 * 1000,
  headers: {
    'Accept': 'application/json',
  } as AxiosRequestHeaders,
  interceptorHooks: {
    requestInterceptor: async (config) => {
      if (['post', 'put'].includes((config.method ?? "").toLowerCase())) {
        config.headers['Content-Type'] = 'application/json';
        config.transformRequest = (data: object, _: AxiosHeaders) => {
          return data
        }
      }
      if (CookieUtils.isLogined()) {
        config.headers.set('Cookie', CookieUtils.getLocalCookieStr())
      }
      config.headers.set('version_name', AppUtil.getVersionName());
      config.headers.set('version_code', AppUtil.getVersionCode());
      config.headers.set('channel', getChannel());
      axiosClient.config.showLoading = config.showLoading
      if (axiosClient.config.showLoading) {
        showLoadingDialog()
      }
      return config;
    },
    requestInterceptorCatch: (err) => {
      if (axiosClient.config.showLoading) {
        closeLoadingDialog()
      }
      return err;
    },
    responseInterceptor: async (response: AxiosResponse) => {
      let requestUrl = response.config.url ?? ''
      //优先执行自己的请求响应拦截器，在执行通用请求request的
      if (axiosClient.config.showLoading) {
        closeLoadingDialog()
      }
      if (NetworkConstants.isNeedDecrypt(requestUrl)) {
        response.data = JSON.parse(RC4Util.decrypt(response.data));
      }
      netLog(response.config, response)
      if (response.status >= 200 && response.status < 300) {
        if (requestUrl.startsWith(NetworkConstants.getLoginUrl()) || requestUrl.startsWith(NetworkConstants.getFastLoginUrl())) { //登录请求，保存cookie
          await CookieUtils.saveCookie(response.headers?.['set-cookie'] ?? [])
        }
        response.data = BaseResponse.success(response.data);
      } else {
        response.data = errorHandler(response.status, response.statusText);
      }
      return response;
    },
    responseInterceptorCatch: (error) => {
      if (axiosClient.config.showLoading) {
        closeLoadingDialog()
      }
      if (error instanceof AxiosError) {
        netLog(error.config, error.response)
        let errorCode = -1;
        let errorMsg = error.message;
        if (error.code && Number.isInteger(error.code)) {
          error = Number.parseInt(error.code)
        }
        return Promise.reject(errorHandler(errorCode, errorMsg));
      }
      return Promise.reject(errorHandler());
    },
  }
});



function errorHandler(statusCode: number = -1, message: string = '网络异常，请稍后重试！') {
  switch (statusCode) {
    case 401:
    case 403:
      message = "登录过期，请重新登录";
      DialogUtil.showConfirmDialog({
        title: "提示",
        message: "登录过期，请重新登录",
        confirm: {
          value: "确定",
          fontColor: $r('app.color.themeColor'),
          action: async () => {
            await LoginUtils.clearLoginInfo();
            router.clear();
            router.replaceUrl({
              url:'pages/LoginPage'
            })
          }
        },
        autoCancel: false,
        backCancel:false
      })
      break;
    case 404:
      message = "网络请求不存在"
      break;
    case 500:
    case 501:
    case 503:
      message = "服务器错误，请稍后重试！"
      break;
  }
  return BaseResponse.error(statusCode, message);
}

function netLog(config?: InternalAxiosRequestConfig, response?: AxiosResponse) {
  LogUtil.debug('NetLog',
    `Request:\n${JSON.stringify(config ?? "", null, 2)}\nResponse Code: ${response?.status ??
      ""}\nResponse Headers:\n${response?.headers}\nResponse Data: \n${JSON.stringify(response?.data, null, 2)}`
  )
}

export default axiosClient;

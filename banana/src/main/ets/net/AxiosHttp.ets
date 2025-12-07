import axios, { AxiosInstance, AxiosResponse, FormData, InternalAxiosRequestConfig } from '@ohos/axios';
import { CommonType } from '../bean/CommonType';
import { BaseResponse } from '../bean/BaseResponse';

/**
 * 封装后，不支持传入拦截器
 * 需要自己定义接口继承 AxiosRequestConfig类型
 * 从而支持传入拦截器，但拦截器选项应为可选属性
 * 之后请求实例传入的options为继承了AxiosRequestConfig的自定义类型
 */
export interface InterceptorHooks {
  requestInterceptor?: (config: HttpRequestConfig) => Promise<HttpRequestConfig>;
  requestInterceptorCatch?: (error: CommonType) => CommonType;
  responseInterceptor?: (response: AxiosResponse) => AxiosResponse | Promise<AxiosResponse>;
  responseInterceptorCatch?: (error: CommonType) => CommonType;
}

export interface HttpRequestConfig extends InternalAxiosRequestConfig {
  showLoading?: boolean; //是否展示请求loading
  interceptorHooks?: InterceptorHooks;
}

/**
 * 网络请求构造
 * 基于axios框架实现
 */
export class AxiosHttpRequest {
  config: HttpRequestConfig;
  interceptorHooks?: InterceptorHooks;
  instance: AxiosInstance;

  constructor(options: HttpRequestConfig) {
    this.config = options;
    this.interceptorHooks = options.interceptorHooks;
    this.instance = axios.create(options);
    this.setupInterceptor()
  }

  setupInterceptor(): void {
    //这里主要是高版本的axios中设置拦截器的时候里面的Config属性必须是InternalAxiosRequestConfig，但是InternalAxiosRequestConfig里面的headers是必传，所以在实现的子类我设置成非必传会报错，加了个忽略注解
    this.instance.interceptors.request.use(
      this.interceptorHooks?.requestInterceptor,
      this.interceptorHooks?.requestInterceptorCatch,
    );
    this.instance.interceptors.response.use(
      this.interceptorHooks?.responseInterceptor,
      this.interceptorHooks?.responseInterceptorCatch,
    );
  }

  // 类型参数的作用，T决定AxiosResponse实例中data的类型
  request<T = BaseResponse<object>>(config: HttpRequestConfig): Promise<T> {
    return new Promise<T>((resolve, reject) => {
      this.instance
        .request<T, AxiosResponse<T>>(config)
        .then((res: AxiosResponse<T>) => {
          resolve(res.data);
        })
        .catch((err: T) => {
          resolve(err);
        })
    });
  }

  upload<T>(url: string, formData: FormData, config?: HttpRequestConfig) {
    return new Promise<T>((resolve, reject) => {
      this.instance
        .post<T, AxiosResponse<T>, FormData>(
          url,
          formData,
          config
        )
        .then((res: AxiosResponse<T>) => {
          resolve(res.data);
        })
        .catch((err: T) => {
          resolve(err);
        })
    });

  }

  get<T = BaseResponse<object>>(config: HttpRequestConfig): Promise<T> {
    config.method = 'GET'
    return this.request<T>(config);
  }

  post<T = BaseResponse<object>>(config: HttpRequestConfig): Promise<T> {
    config.method = 'POST'
    return this.request<T>(config);
  }

  put<T = BaseResponse<object>>(config: HttpRequestConfig): Promise<T> {
    config.method = 'PUT'
    return this.request<T>(config);
  }

  delete<T = BaseResponse<object>>(config: HttpRequestConfig): Promise<T> {
    config.method = 'DELETE'
    return this.request<T>(config);
  }

  patch<T = BaseResponse<object>>(config: HttpRequestConfig): Promise<T> {
    config.method = 'PATCH'
    return this.request<T>(config);
  }
}


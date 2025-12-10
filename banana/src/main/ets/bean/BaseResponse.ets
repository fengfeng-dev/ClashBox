export class  BaseResponse<T = Object>{
  code : number = -1;
  info : string = '';
  data? : T;
  isSuccess: () => boolean = () => {
    return this.code == 200;
  };

  message: (defaultMsg?: string) => string = (defaultMsg) => {
    return this.info ?? (defaultMsg ?? "未知错误");
  }

  static error<T = Object>(statusCode: number, message: string): BaseResponse<T> {
    const response = new BaseResponse<T>();
    response.code = statusCode;
    response.info = message;
    return response;
  }

  static success<T = Object>(data?: T): BaseResponse<T> {
    const newResponse = new BaseResponse<T>();
    newResponse.code = 200;
    newResponse.info = 'success';
    newResponse.data = data;
    return newResponse;
  }
}
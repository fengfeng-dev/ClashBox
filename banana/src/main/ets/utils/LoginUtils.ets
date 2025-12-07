import { AppUtil } from '@pura/harmony-utils';
import { LoginResponseBean } from '../bean/LoginResponseBean';
import { AppState } from '../entryability/AppState';
import { CookieUtils } from './CookieUtils';
import { Key } from './Key';

class LoginUtils {
  async clearLoginInfo() {
    CookieUtils.clearCookie();
    await AppState.ResetConfig(AppUtil.getContext())
    await AppState.init();
  }

  setLoginInfo(info: LoginResponseBean) {
    AppStorage.setAndRef<LoginResponseBean>(Key.loginInfo, info)
  }

  getLoginInfo(): LoginResponseBean | undefined {
    return AppStorage.get<LoginResponseBean>(Key.loginInfo)
  }
}

export default new LoginUtils()

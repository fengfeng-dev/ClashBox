import ApiService from '../net/ApiService';
import { LogUtil, StrUtil } from '@pura/harmony-utils';
import { showToast } from '../utils/ToastUtil';
import { router } from '@kit.ArkUI';
import LoginUtils from '../utils/LoginUtils';

@ObservedV2
export class LoginViewModel {
  @Trace username: string = ''
  @Trace password: string = ''
  @Trace isProtocolChecked: boolean = false

  async onLoginClick() {
    if (StrUtil.isEmpty(this.username)) {
      showToast('请输入账号！')
      return
    }
    if (StrUtil.isEmpty(this.password)) {
      showToast('请输入密码！')
      return
    }
    if (!this.isProtocolChecked) {
      showToast('请同意并勾选用户协议！')
      return
    }

    try {
      const response = await ApiService.login(this.username, this.password);
      if (response.isSuccess() && response.data?.data) {
        LoginUtils.setLoginInfo(response.data.data)
        router.replaceUrl({
          url: 'pages/AcceleratePage'
        })
      } else {
        showToast(response.message())
      }
    }catch (e) {
      LogUtil.debug(e)
    }

  }
}



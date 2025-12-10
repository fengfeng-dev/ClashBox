import ApiService from '../net/ApiService';
import { LogUtil, ObjectUtil, StrUtil } from '@pura/harmony-utils';
import { showToast } from '../utils/ToastUtil';
import { router } from '@kit.ArkUI';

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
      if (response.isSuccess() && response.data) {
        const code = ObjectUtil.getValue<number>(response.data, 'code') ?? -1
        const message = ObjectUtil.getValue<string>(response.data, 'info')
        if (code == 200) {
          router.replaceUrl({
            url: 'pages/AcceleratePage'
          })
        } else {
          showToast(message ?? '登录失败！')
        }
      } else {
        showToast(response.message())
      }
    }catch (e) {
      LogUtil.debug(e)
    }

  }
}



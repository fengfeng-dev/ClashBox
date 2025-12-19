import { DialogUtil, ObjectUtil, StrUtil } from '@pura/harmony-utils'
import ApiService from '../net/ApiService'
import { showToast } from '../utils/ToastUtil'
import { router } from '@kit.ArkUI'

@ObservedV2
export class ForgetPasswordViewModel {
  @Trace smsCodeButtonEnable: boolean = true
  @Trace smsCodeButtonText: string = "获取验证码"
  @Trace nickname: string = ''
  @Trace email: string = ''
  @Trace emailCode: string = ''
  @Trace password: string = ''
  @Trace confirmPassword: string = ''
  @Trace inviteCode: string = "0"
  private timer: number | null = null
  private MAX_TIME: number = 60
  private curTime = this.MAX_TIME;

  async onGetEmailCodeClick() {
    let toastMsg = ''
    if (StrUtil.isEmpty(this.email)) {
      toastMsg = '邮箱不能为空!'
    }
    if (StrUtil.isNotEmpty(toastMsg)) {
      showToast(toastMsg)
      return;
    }

    const response = await ApiService.getEmailCode(this.email);
    if (response.isSuccess() && response.data) {
      const sendEmailCodeResponse = response.data
      if (sendEmailCodeResponse.ret == 0) {
        showToast(sendEmailCodeResponse.msg ?? '获取验证码失败！', { alignment: Alignment.Bottom, bottom: 50 })
      } else {
        this.startCountdown()
        showToast(sendEmailCodeResponse.msg ?? '验证码已发送！', { alignment: Alignment.Bottom, bottom: 50 })
      }
    } else {
      showToast(response.message('获取验证码失败'))
    }

  }

  async onResetPasswordClick() {
    let toastMsg = ''
    if (StrUtil.isEmpty(this.email)) {
      toastMsg = '邮箱不能为空!'
    }
    // if (StrUtil.isEmpty(this.emailCode)) {
    //   toastMsg = '邮箱验证码不能为空!'
    // }
    if (StrUtil.isEmpty(this.password)) {
      toastMsg = '旧密码不能为空!'
    }
    if (StrUtil.isEmpty(this.confirmPassword)) {
      toastMsg = '新密码不能为空!'
    }
    // if (!(this.password === this.confirmPassword)) {
    //   toastMsg = '密码前后不一致!'
    // }
    if (StrUtil.isNotEmpty(toastMsg)) {
      showToast(toastMsg)
      return;
    }

    const response = await ApiService.resetPassword(
      this.email, this.emailCode, this.password, this.confirmPassword
    )
    if (response.isSuccess() && response.data) {
      const reset = ObjectUtil.getValue<number>(response.data, 'ret');
      const msg = ObjectUtil.getValue<string>(response.data, 'msg');
      if(reset == 1){
        DialogUtil.showConfirmDialog({
          message: '重置成功，去登录？',
          confirm: {
            value: '确定', fontColor: $r('app.color.themeColorLight'), action: () => {
              router.clear();
              router.replaceUrl({
                url: "pages/LoginPage"
              })
            }
          }
        })
      }else{
        showToast( msg)
      }
    } else {
      showToast(response.message('重置密码失败'))
    }

  }

  startCountdown() {
    this.stopCountDown();
    this.smsCodeButtonEnable = false
    this.timer = setInterval(() => {
      if (this.curTime > 1) {
        this.smsCodeButtonText = `${this.curTime--}s`
      } else {
        this.stopCountDown()
      }
    }, 1000);
  }

  stopCountDown() {
    if (this.timer != null) {
      clearInterval(this.timer)
      this.curTime = this.MAX_TIME;
      this.smsCodeButtonEnable = true
      this.smsCodeButtonText = '获取验证码'
    }
  }
}
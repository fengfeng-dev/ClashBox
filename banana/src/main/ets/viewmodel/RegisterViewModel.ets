import { DialogUtil, StrUtil } from '@pura/harmony-utils';
import { NoticeInfoBean } from '../bean/NoticeInfoBean';
import ApiService from '../net/ApiService';
import { Key } from '../utils/Key';
import { showToast } from '../utils/ToastUtil';
import { router } from '@kit.ArkUI';

@ObservedV2
export class RegisterViewModel {
  @Trace smsCodeButtonEnable: boolean = true
  @Trace smsCodeButtonText: string = "获取验证码"
  @Trace nickname: string = ''
  @Trace email: string = ''
  @Trace emailCode: string = ''
  @Trace password: string = ''
  @Trace confirmPassword: string = ''
  @Trace inviteCode: string = ""
  private noticeInfo = AppStorage.get<NoticeInfoBean>(Key.noticeInfo);
  @Trace emailVerify: boolean = this.noticeInfo?.email_verify ?? false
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
      if (sendEmailCodeResponse.ret == 1) {
        this.startCountdown()
        showToast(sendEmailCodeResponse.msg ?? '验证码已发送！')
      } else {
        showToast(sendEmailCodeResponse.msg ?? '获取验证码失败！')
      }
    } else {
      showToast(response.message('获取验证码失败'))
    }
  }

  async onRegisterClick() {
    let toastMsg = ''
    if (StrUtil.isEmpty(this.email)) {
      toastMsg = '邮箱不能为空!'
    }
    if (this.emailVerify && StrUtil.isEmpty(this.emailCode)) {
      toastMsg = '邮箱验证码不能为空!'
    }
    if (StrUtil.isEmpty(this.password)) {
      toastMsg = '密码不能为空!'
    }
    if (StrUtil.isEmpty(this.confirmPassword)) {
      toastMsg = '确认密码不能为空!'
    }
    if (!(this.password === this.confirmPassword)) {
      toastMsg = '密码前后不一致!'
    }
    if (StrUtil.isNotEmpty(toastMsg)) {
      showToast(toastMsg)
      return;
    }
    const response = await ApiService.register(
      this.nickname,
      this.email,
      this.emailCode,
      this.password,
      this.confirmPassword,
      this.inviteCode,
      this.emailVerify
    );
    if (response.isSuccess() && response.data) {
      const ret = response.data.ret;
      if (ret == 1) {
        DialogUtil.showConfirmDialog({
          message: '注册成功，去登录？',
          confirm: {
            value: '确定', fontColor: $r('app.color.themeColorLight'), action: () => {
              router.clear();
              router.replaceUrl({
                url: "pages/LoginPage"
              })
            }
          }
        })
      } else {
        showToast(response.data.msg ?? '注册失败！')
      }
    } else {
      showToast(response.message())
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
import { router } from '@kit.ArkUI'
import { DialogUtil, StrUtil, ToastUtil } from '@pura/harmony-utils'
import { showToast } from '../utils/ToastUtil'
import { RegisterViewModel } from '../viewmodel/RegisterViewModel'

@Entry
@Component
struct RegisterPage {
  private viewModel = new RegisterViewModel();

  build() {
    Scroll() {
      RelativeContainer() {
        Column() {
          Text("注册")
            .fontColor($r("app.color.titleColor"))
            .fontSize(50)

          Text() {
            Span("已有账号？")
            Span("马上登陆")
              .fontColor($r("app.color.themeColor"))
          }
          .margin({ top: 11 })
          .fontColor($r("app.color.titleColor"))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            router.back()
          })

          Text("邮箱")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({ text:$$this.viewModel.email,placeholder: "请输入登录邮箱账号" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Normal)
            .padding({ left: 0, right: 0 })
            .margin({ top: 5 })
            .width("100%")
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })


          if (this.viewModel.emailVerify) {
            Text("邮箱验证码")
              .fontColor($r("app.color.titleColor"))
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 20 })

            Row() {
              TextInput({text:$$this.viewModel.emailCode, placeholder: "请输入邮箱验证码" })
                .caretColor($r("app.color.themeColor"))
                .type(InputType.Normal)
                .padding({ left: 0, right: 0 })
                .margin({ top: 5 })
                .layoutWeight(1)
                .backgroundColor(Color.Transparent)
                .borderRadius(0)
                .borderColor('#D8D8D8')
                .borderWidth({ bottom: 1 })

              Button(this.viewModel.smsCodeButtonText)
                .width(120)
                .padding({
                  top: 10,
                  bottom: 10
                })
                .fontColor($r("app.color.white"))
                .fontSize(16)
                .backgroundColor($r("app.color.black"))
                .enabled(this.viewModel.smsCodeButtonEnable)
                .onClick(() => {
                  this.viewModel.onGetEmailCodeClick()
                })
            }
            .width("100%")
          }

          Text("密码")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({text:$$this.viewModel.password, placeholder: "请输入密码" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Password)
            .margin({ top: 5 })
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })

          Text("再次密码")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({ text:$$this.viewModel.confirmPassword,placeholder: "请确认密码" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Password)
            .margin({ top: 5 })
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })


          Text("邀请码(选填)")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({text:$$this.viewModel.inviteCode, placeholder: "请输入邀请人的邀请码" })
            .caretColor($r("app.color.themeColor"))
            .margin({ top: 5 })
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })

          Button("注册")
            .width("100%")
            .height(50)
            .margin({ top: 50 })
            .fontColor($r("app.color.titleColor"))
            .backgroundColor($r("app.color.themeColor"))
            .onClick(() => {
              this.viewModel.onRegisterClick()
            })

        }
        .width("100%")
        .height("120%")
        .padding({
          left: 25,
          right: 25,
          top: 50
        })
        .backgroundColor($r("app.color.white"))
        .borderRadius({
          topLeft: 30,
          topRight: 30
        })
        .alignItems(HorizontalAlign.Start)
        .margin({
          top: -55
        })
        .alignRules(
          {
            top: { anchor: "ivLogo", align: VerticalAlign.Bottom }
          }
        )

        Image($r("app.media.ic_login_logo"))
          .width(125)
          .height(181)
          .margin(
            {
              left: 28,
              top: 55
            }
          )
          .id("ivLogo")
          .alignRules(
            {
              top: { anchor: "__container__", align: VerticalAlign.Top },
              left: { anchor: "__container__", align: HorizontalAlign.Start }
            }
          )
      }
      .width("100%")
      .height("120%")
    }
    .backgroundImage($r("app.media.bg_login"))
    .backgroundImageSize(ImageSize.Cover)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  aboutToDisappear(): void {
    this.viewModel.stopCountDown()
  }
}



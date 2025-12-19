import { ForgetPasswordViewModel } from '../viewmodel/ForgetPasswordViewModel';

@Entry
@ComponentV2
struct ForgetPasswordPage {
  private viewModel = new ForgetPasswordViewModel();

  build() {
    Scroll() {
      RelativeContainer() {
        Column() {
          Text("重置密码")
            .fontColor($r("app.color.titleColor"))
            .fontSize(50)

          Text("邮箱")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 27 })

          TextInput({text:$$this.viewModel.email, placeholder: "请输入登录邮箱账号" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Normal)
            .padding({ left: 0, right: 0 })
            .margin({ top: 5 })
            .width("100%")
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })

          // Text("邮箱验证码")
          //   .fontColor($r("app.color.titleColor"))
          //   .fontSize(20)
          //   .fontWeight(FontWeight.Medium)
          //   .margin({ top: 20 })
          // Row() {
          //   TextInput({text:$$this.viewModel.emailCode, placeholder: "请输入邮箱验证码" })
          //     .caretColor($r("app.color.themeColor"))
          //     .type(InputType.Normal)
          //     .padding({ left: 0, right: 0 })
          //     .margin({ top: 5 })
          //     .layoutWeight(1)
          //     .backgroundColor(Color.Transparent)
          //     .borderRadius(0)
          //     .borderColor('#D8D8D8')
          //     .borderWidth({ bottom: 1 })
          //
          //   Button(this.viewModel.smsCodeButtonText)
          //     .width(120)
          //     .padding({
          //       top: 10,
          //       bottom: 10
          //     })
          //     .enabled(this.viewModel.smsCodeButtonEnable)
          //     .fontColor($r("app.color.white"))
          //     .fontSize(16)
          //     .backgroundColor($r("app.color.black"))
          //     .onClick(() => {
          //       this.viewModel.onGetEmailCodeClick()
          //     })
          // }
          // .width("100%")

          Text("旧密码")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({text:$$this.viewModel.password, placeholder: "请输入旧密码" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Password)
            .margin({ top: 5 })
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })

          Text("新密码")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({text:$$this.viewModel.confirmPassword, placeholder: "请输入新密码" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Password)
            .margin({ top: 5 })
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })


          Button("重置密码")
            .width("100%")
            .height(50)
            .margin({ top: 50 })
            .fontColor($r("app.color.titleColor"))
            .backgroundColor($r("app.color.themeColor"))
            .onClick(() => {
              this.viewModel.onResetPasswordClick()
            })
        }
        .width("100%")
        .height("110%")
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
      .height("110%")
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



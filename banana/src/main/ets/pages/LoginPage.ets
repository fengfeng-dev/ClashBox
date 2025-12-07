import { LoginViewModel } from '../viewmodel/LoginViewModel'
import { router } from '@kit.ArkUI'
import { openBrowserPage } from './BrowserPage'
import NetworkConstants from '../net/NetworkConstants'

@Preview
@Entry
@ComponentV2
struct LoginPage {
  private viewModel = new LoginViewModel();

  build() {
    Scroll() {
      RelativeContainer() {
        Column() {
          Text("登录")
            .fontColor($r("app.color.titleColor"))
            .fontSize(50)

          Text() {
            Span("还没有账号？")
            Span("立即注册")
              .fontColor($r("app.color.themeColor"))
          }
          .margin({ top: 11 })
          .fontColor($r("app.color.titleColor"))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            router.pushUrl({
              url: "pages/RegisterPage"
            })
          })

          Text("邮箱")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({ text: $$this.viewModel.username, placeholder: "请输入登录邮箱账号" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Normal)
            .padding({ left: 0, right: 0 })
            .margin({ top: 5 })
            .width("100%")
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })


          Text("密码")
            .fontColor($r("app.color.titleColor"))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 20 })

          TextInput({ text: $$this.viewModel.password, placeholder: "请输入密码" })
            .caretColor($r("app.color.themeColor"))
            .type(InputType.Password)
            .margin({ top: 5 })
            .padding({ left: 0, right: 0 })
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .borderColor('#D8D8D8')
            .borderWidth({ bottom: 1 })

          Row() {
            Blank()
            Text("忘记密码?")
              .fontColor($r("app.color.titleColor"))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
          }.width("100%")
          .margin({ top: 16 })
          .onClick(() => {
            router.pushUrl({
              url: "pages/ForgetPasswordPage"
            })
          })

          Button("登录")
            .width("100%")
            .height(50)
            .margin({ top: 50 })
            .fontColor($r("app.color.titleColor"))
            .backgroundColor($r("app.color.themeColor"))
            .onClick(() => {
              this.viewModel.onLoginClick();
            })

          Row() {
            Toggle({ type: ToggleType.Checkbox, isOn: $$this.viewModel.isProtocolChecked })
              .selectedColor($r("app.color.themeColor"))

            Text() {
              Span("使用前请阅读并同意")
              Span("《服务条款及隐私政策》")
                .fontColor($r("app.color.themeColor"))
            }
            .fontSize(14)
            .onClick(() => {
              openBrowserPage(NetworkConstants.getLinkUrl("/tos"))
            })
          }
          .width("100%")
          .margin({ top: 30 })
          .justifyContent(FlexAlign.Center)
        }
        .width("100%")
        .height("100%")
        .padding({
          left: 25,
          right: 25,
          top: 50
        })
        .margin({
          top: -55
        })
        .backgroundColor($r("app.color.white"))
        .borderRadius({
          topLeft: 30,
          topRight: 30
        })
        .alignRules(
          {
            top: { anchor: "ivLogo", align: VerticalAlign.Bottom }
          }
        )
        .alignItems(HorizontalAlign.Start)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])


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
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    }
    .backgroundImage($r("app.media.bg_login"))
    .backgroundImageSize(ImageSize.Cover)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
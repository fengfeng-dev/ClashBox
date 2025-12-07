import { SplashViewModel } from '../viewmodel/SplashViewModel';

@Entry
@ComponentV2
struct SplashPage {
  private viewModel = new SplashViewModel();

  build() {
    RelativeContainer() {
      Text(this.viewModel.loginState)
        .fontSize(14)
        .fontColor($r('app.color.titleColor'))
        .margin({ right: 15, top: 5 })
        .padding({
          right: 10,
          bottom: 2,
          left: 10,
          top: 2
        })
        .backgroundColor("#80DDDBDB")
        .borderRadius(10)
        .alignRules(
          {
            top: { anchor: "__container__", align: VerticalAlign.Top },
            right: { anchor: "__container__", align: HorizontalAlign.End }
          }
        )


      Column() {
        Image($r('app.media.ic_splash_logo'))
          .width(121)
          .height(180)

        Text("香蕉VPN")
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.titleColor'))
      }
      .margin({ top: 180 })
      .alignRules(
        {
          top: { anchor: "__container__", align: VerticalAlign.Top },
          middle: { anchor: "__container__", align: HorizontalAlign.Center }
        }
      )

      Column() {
        Text("Banana VPN")
          .fontSize(24)
          .fontColor("#000100")

        Text("最快最稳定的加速专家")
          .fontSize(18)
          .margin({ top: 11 })
          .fontColor($r('app.color.subTitleColor'))
      }
      .margin({ bottom: 40 })
      .alignRules(
        {
          bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
          middle: { anchor: "__container__", align: HorizontalAlign.Center }
        }
      )
    }
    .backgroundImage($r('app.media.bg_splash'))
    .backgroundImageSize(ImageSize.FILL)
    .width("100%")
    .height("100%")
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  onPageShow(): void {
    this.viewModel.init();
  }
}
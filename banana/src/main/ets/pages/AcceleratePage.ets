import { AppUtil, WantUtil } from '@pura/harmony-utils';
import { ConfigBanner } from '../bean/Config';
import { AccelerateViewModel } from '../viewmodel/AccelerateViewModel';
import { openBrowserPage } from './BrowserPage';

@Entry
@ComponentV2
struct AcceleratePage {
  private viewModel = new AccelerateViewModel();

  public aboutToAppear(): void {
    this.viewModel.init();
  }

  public build() {
    Column() {
      RelativeContainer() {
        Image($r("app.media.ic_setting")).size({ width: 40, height: 40 })
          .alignRules({
            center: { anchor: "__container__", align: VerticalAlign.Center },
            left: { anchor: "__container__", align: HorizontalAlign.Start }
          })
          .onClick(() => {
            this.viewModel.onPersonalCenterClick()
          })

        Text("香蕉VPN").fontColor($r("app.color.titleColor")).fontSize(20).fontWeight(FontWeight.Bold)
          .alignRules({
            center: { anchor: "__container__", align: VerticalAlign.Center },
            middle: { anchor: "__container__", align: HorizontalAlign.Center }
          })

        Row({ space: 10 }) {
          Column({ space: 1 }) {
            Image($r("app.media.ic_gift"))
              .width(20)
            Text('抽奖')
              .fontColor($r("app.color.white"))
              .fontSize(9)
              .fontWeight(FontWeight.Bold)
          }
          .width(40)
          .height(40)
          .backgroundColor('#E73827')
          .justifyContent(FlexAlign.Center)
          .border({ radius: 5 })
          .onClick(() => {
            this.viewModel.onGiftClick()
          })

          Image($r("app.media.ic_custom_server")).size({ width: 40, height: 40 })
            .onClick(() => {
              this.viewModel.onCustomerServiceClick()
            })
        }.alignRules({
          center: { anchor: "__container__", align: VerticalAlign.Center },
          right: { anchor: "__container__", align: HorizontalAlign.End }
        })

      }.width("100%").height(40).margin({ top: 15 }).padding({
        left: 12, right: 12
      })

      Column() {
        Row() {
          Image($r("app.media.ic_search")).width(20).height(20)

          TextInput({ text: $$this.viewModel.searchText, placeholder: "搜索应用/热门事件" })
            .caretColor($r("app.color.themeColor"))
            .padding({ left: 5, right: 5 })
            .backgroundColor(Color.Transparent)
            .fontColor($r("app.color.titleColor"))
            .fontSize(14)
            .placeholderColor("#6A6969")
            .placeholderFont({ size: 14 })
            .layoutWeight(1)

          Image($r("app.media.ic_search_google")).width(56).height(18).margin({ top: 2, right: 2 })
            .onClick(() => {
              this.viewModel.onSearchClick()
            })

          Text("搜索").fontColor($r("app.color.titleColor")).fontSize(14).onClick(() => {
            this.viewModel.onSearchClick()
          })
        }
        .height(45)
        .padding({
          left: 20, right: 20
        })
        .margin({
          top: 14, left: 15, right: 15
        })
        .backgroundColor("#80FFFFFF")
        .borderRadius(26)
        .alignItems(VerticalAlign.Center)

        Stack() {
          Column() {
            Text() {
              Span(this.viewModel.expireTimeTxt).fontSize(40).fontColor($r('app.color.titleColor')).fontWeight(FontWeight.Medium)
              Span("\n距离到期剩余").fontSize(14).fontColor($r('app.color.titleColor'))
            }.textAlign(TextAlign.Center)

            Text() {
              Span(this.viewModel.trafficTxt).fontSize(40).fontColor($r('app.color.titleColor')).fontWeight(FontWeight.Medium)
              Span("\n剩余流量").fontSize(14).fontColor($r('app.color.titleColor'))
            }.textAlign(TextAlign.Center).margin({ top: 20 })

            Text("网址导航")
              .width(180)
              .height(40)
              .backgroundColor("#80FFFFFF")
              .borderRadius(8)
              .margin({ top: 20 })
              .align(Alignment.Center)
              .fontColor($r("app.color.titleColor"))
              .fontSize(16)
              .textAlign(TextAlign.Center)
              .onClick(() => {
                this.viewModel.onWebsiteClick()
              })
          }
        }.width("100%").layoutWeight(1)
      }.width("100%").layoutWeight(1)

      Column() {
        Text() {
          Span("已选节点\n").fontSize(16).fontWeight(FontWeight.Medium).fontColor("#80000100")
          Span(this.viewModel.curLineName ?? "未选中节点")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.titleColor'))
        }.textAlign(TextAlign.Start).margin({ left: 18 })

        Image($r('app.media.bg_after_acc_out'))
          .size({ width: 284, height: 284 })
          .margin({ bottom: -142, top: -142, right: -69 })
          .zIndex(0)
          .alignSelf(ItemAlign.End)
          .visibility(this.viewModel.vpnRunning ? Visibility.Visible : Visibility.None)
          .hitTestBehavior(HitTestMode.None)


        Image(this.viewModel.vpnRunning ? $r('app.media.bg_after_acc') : $r('app.media.bg_before_acc'))
          .size({ width: 110, height: 110 })
          .margin({ bottom: -55, top: -55, right: 18 })
          .zIndex(3)
          .alignSelf(ItemAlign.End)
          .onClick(() => {
            this.viewModel.onStartVpnClick()
          })

        Flex({ direction: FlexDirection.Column, justifyContent: FlexAlign.Start }) {
          Row() {
            Text("切换节点").fontColor($r('app.color.white')).fontSize(16).fontWeight(FontWeight.Medium)
            Image($r('app.media.ic_change_line_arrow_right')).width(10).height(10)
          }
          .margin({ top: 15 })
          .padding({
            left: 10,
            right: 10,
            top: 3,
            bottom: 3
          })
          .backgroundColor($r('app.color.titleColor'))
          .borderRadius(15)
          .onClick(() => {
            this.viewModel.onLineClick()
          })

          Row() {
            Row() {
              Image($r('app.media.ic_update_vip')).width(15).height(15).margin({ right: 10 })
              Text('成为尊享会员').fontSize(20).fontWeight(FontWeight.Medium).fontColor($r('app.color.titleColor'))
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .backgroundColor($r('app.color.white'))
            .shadow(ShadowStyle.OUTER_DEFAULT_SM)
            .height(50)
            .borderRadius(12)
            .layoutWeight(3)
            .onClick(() => {
              this.viewModel.onShopClick()
            })

            Blank(10)

            Row() {
              Image($r('app.media.ic_share')).width(16).height(17).margin({ right: 10 })
              Text('分享').fontSize(20).fontWeight(FontWeight.Medium).fontColor($r('app.color.titleColor'))
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .backgroundColor($r('app.color.white'))
            .shadow(ShadowStyle.OUTER_DEFAULT_SM)
            .borderRadius(12)
            .height(50)
            .layoutWeight(2)
            .onClick(() => {
              this.viewModel.onShareClick()
            })
          }.margin({ top: 15 })

          Swiper() {
            ForEach(this.viewModel.banners, (banner: ConfigBanner) => {
              Image(banner.image)
                .height("100%")
                .height('100%')
                .objectFit(ImageFit.Cover)
                .onClick(() => {
                  if(banner.url.startsWith("store://")){
                    WantUtil.toAppGalleryDetail(AppUtil.getBundleName())
                  }else{
                    openBrowserPage(banner.url)
                  }
                })
            })
          }
          .width("100%")
          .layoutWeight(1)
          .borderRadius(12)
          .shadow(ShadowStyle.OUTER_DEFAULT_SM)
          .margin({ top: 20 })
          .loop(true)
          .autoPlay(true)
          .interval(5000)

        }
        .width("100%")
        .layoutWeight(1)
        .margin({ top: 14 })
        .padding({ left: 18, right: 18 })
        .backgroundColor($r('app.color.white'))
        .borderRadius({ topLeft: 30, topRight: 30 })
      }.alignItems(HorizontalAlign.Start).layoutWeight(1).expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    }
    .width("100%")
    .height("100%")
    .backgroundImage($r("app.media.bg_accelerate"))
    .backgroundImageSize(ImageSize.Cover)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }

  onPageShow() {
    this.viewModel.onPageShow();
  }

}



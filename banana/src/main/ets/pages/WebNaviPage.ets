import { WebNaviLabelBean } from '../bean/WebNaviLabelBean';
import { NavigationComponent } from '../component/NavigationComponent';
import { router } from '@kit.ArkUI';
import { WebNaviAppDetail, WebNaviBean } from '../bean/WebNaviBean';
import { Config, ConfigBanner } from '../bean/Config';
import { WantUtil } from '@pura/harmony-utils';
import { openWebNaviDetailPage } from './WebNaviDetailPage';
import WebNaviViewModel from '../viewmodel/WebNaviViewModel';
import { Key } from '../utils/Key';

@Entry
@Component
struct WebNaviPage {
  webNaviBean: WebNaviBean | null = null
  banners: ConfigBanner[] = AppStorage.get<Config>(Key.configInfo)?.banner ?? []

  aboutToAppear(): void {
    this.webNaviBean = WebNaviViewModel.getWebNaviInfo(getContext())
  }

  build() {
    Scroll() {
      Column() {
        NavigationComponent({ title: '网址导航' })
        Swiper() {
          ForEach(this.banners, (banner: ConfigBanner) => {
            Image(banner.image)
              .width("100%")
              .height('100%')
              .margin({ left: 18, right: 18 })
              .borderRadius(12)
              .objectFit(ImageFit.Cover)
              .onClick(() => {
                WantUtil.toWebBrowser(banner.url)
              })
          })
        }
        .width("100%")
        .height(171)
        .margin({ top: 20 })
        .indicator(false)
        .loop(true)
        .autoPlay(true)
        .interval(5000)

        Column() {
          Row() {
            Divider()
              .width(5)
              .height(20)
              .backgroundColor('#FBD029')
              .margin({ right: 8 })


            Text('应用分类')
              .fontColor($r('app.color.titleColor'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)

            Text('查看更多>')
              .fontColor($r('app.color.titleColor'))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/WebNaviMorePage',
              params: {
                tabIndex: 1,
                appCategoryIndex: 0,
                webNaviBean: this.webNaviBean
              }
            })
          })

          Grid() {
            ForEach(
              WebNaviViewModel.appClasses,
              (item: WebNaviLabelBean) => {
                GridItem() {
                  Column() {
                    Image(item.icon)
                      .width(50)
                      .height(50)
                    Text(item.name)
                      .fontColor($r('app.color.titleColor'))
                      .fontSize(12)
                      .margin({ top: 3 })
                  }
                  .margin({ top: 10, bottom: 10 })
                  .onClick(item.clickFunc)
                  .alignItems(HorizontalAlign.Center)
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    router.pushUrl({
                      url: 'pages/WebNaviMorePage',
                      params: {
                        tabIndex: 1,
                        appCategoryIndex: this.getAppCategoryIndex(item.name),
                        webNaviBean: this.webNaviBean
                      }
                    })
                  })
                }
              },
              (item: WebNaviLabelBean) => item.name
            )
          }
          .height(170)
          .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr')
          .margin({ top: 10, bottom: 10 })

          Row() {
            Divider()
              .width(5)
              .height(20)
              .backgroundColor('#D23765')
              .margin({ right: 8 })

            Text('热门必备')
              .fontColor($r('app.color.titleColor'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)

            Text('查看更多>')
              .fontColor($r('app.color.titleColor'))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .onClick(() => {
            router.pushUrl({
              url: 'pages/WebNaviMorePage',
              params: {
                tabIndex: 0,
                appCategoryName: 0,
                webNaviBean: this.webNaviBean
              }
            })
          })

          Grid() {
            ForEach(
              this.webNaviBean?.hot_list?.slice(0, 20),
              (item: WebNaviAppDetail) => {
                GridItem() {
                  Column() {
                    Image(item.img_url)
                      .width(50)
                      .height(50)
                      .backgroundColor(Color.Black)
                      .borderRadius(12)
                    Text(item.name)
                      .fontColor($r('app.color.titleColor'))
                      .fontSize(12)
                      .margin({ top: 3 })
                      .textAlign(TextAlign.Center)
                  }
                  .margin({ top: 10, bottom: 10 })
                  .alignItems(HorizontalAlign.Center)
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    openWebNaviDetailPage(item.url)
                  })
                }
              },
              (item: WebNaviAppDetail) => item.name
            )

          }
          .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr 1fr 1fr')
          .height(350)
          .margin({ top: 10 })
        }
        .width('100%')
        .padding(18)
        .margin({ top: -15 })
        .backgroundColor($r('app.color.white'))
        .borderRadius(30)
      }
    }
    .scrollBar(BarState.Off)
    .backgroundColor($r('app.color.themeColor'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  getAppCategoryIndex(appCategoryName: string) {
    let index = this.webNaviBean?.class_list?.findIndex((item) => {
      return item.name === appCategoryName
    })
    if (index == -1) {
      index = 0
    }
    return index;
  }
}
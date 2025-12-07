import { NavigationComponent } from '../component/NavigationComponent';
import { WebNaviAppDetail, WebNaviBean, WebNaviClass } from '../bean/WebNaviBean';
import { router } from '@kit.ArkUI';
import { openWebNaviDetailPage } from './WebNaviDetailPage';
import { StrUtil, WantUtil } from '@pura/harmony-utils';

interface WebNaviMoreBean {
  tabIndex: number,
  appCategoryIndex: number
  webNaviBean: WebNaviBean
}

@Entry
@Component
struct WebNaviMorePage {
  @State curTabIndex: number = (router.getParams() as WebNaviMoreBean).tabIndex
  @State curAppCategoryIndex: number = (router.getParams() as WebNaviMoreBean).appCategoryIndex
  @State curAppCategoryList: WebNaviAppDetail[] = []
  @State searchText: string = ''

  webNaviBean: WebNaviBean = (router.getParams() as WebNaviMoreBean).webNaviBean

  aboutToAppear(): void {
    this.curAppCategoryList = this.webNaviBean.class_app_list[this.curAppCategoryIndex]
  }

  build() {
    Column() {
      NavigationComponent({ title: '查看更多' })

      Row() {
        Image($r("app.media.ic_search")).width(20).height(20)

        TextInput({ text: $$this.searchText,placeholder: "搜索应用/热门事件" })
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
            this.onSearchClick()
          })

        Text("搜索").fontColor($r("app.color.titleColor")).fontSize(14).onClick(() => {
          this.onSearchClick()
        })
      }
      .height(45)
      .padding({
        left: 20, right: 20
      })
      .margin(15)
      .backgroundColor("#80FFFFFF")
      .borderRadius(26)
      .alignItems(VerticalAlign.Center)

      Tabs({ index: this.curTabIndex }) {
        TabContent() {
          this.hotRankPage()
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .tabBar(this.tabBuilder('热门排行', 0))

        TabContent() {
          this.appCategoryPage()
        }
        .width('100%')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .tabBar(this.tabBuilder('应用分类', 1))
      }
      .barMode(BarMode.Fixed)
      .barHeight(52)
      .width('100%')
      .layoutWeight(1)
      .backgroundColor($r('app.color.white'))
      .borderRadius({ topLeft: 30, topRight: 30 })
      .onChange((index: number) => {
        this.curTabIndex = index
      })
    }
    .backgroundColor($r('app.color.themeColorLight'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }

  @Builder
  tabBuilder(title: string, targetIndex: number) {
    Column() {
      Text(title)
        .fontColor($r('app.color.titleColor'))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)

      Text()
        .backgroundColor(this.curTabIndex == targetIndex ? $r('app.color.themeColorLight') : Color.Transparent)
        .width(60)
        .height(3)
        .borderRadius(3)
        .margin({ top: 4 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  hotRankPage() {
    List() {
      ForEach(this.webNaviBean.hot_list, (item: WebNaviAppDetail, index: number) => {
        ListItem() {
          this.item(true, index, item);
        }
      })
    }
    .width('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }

  @Builder
  appCategoryPage() {
    Row() {
      List({ space: 10 }) {
        ForEach(this.webNaviBean.class_list, (item: WebNaviClass, index: number) => {
          ListItem() {
            if (this.curAppCategoryIndex != index) {
              Text(item.name)
                .width(78)
                .height(35)
                .textAlign(TextAlign.Center)
            } else {
              Text(item.name)
                .width(78)
                .height(35)
                .textAlign(TextAlign.Center)
                .backgroundColor($r('app.color.themeColorLight'))
                .borderRadius(5)
            }
          }
          .onClick(() => {
            this.curAppCategoryIndex = index;
            this.curAppCategoryList = this.webNaviBean.class_app_list[this.curAppCategoryIndex]
          })
        })
      }
      .width(78)
      .margin({ top: 10 })
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      List() {
        ForEach(this.curAppCategoryList, (item: WebNaviAppDetail, index: number) => {
          ListItem() {
            this.item(false, index, item);
          }
        })
      }
      .layoutWeight(1)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }

  @Builder
  item(showIndex: boolean = false, index: number, item: WebNaviAppDetail) {
    Row() {
      if (showIndex) {
        Text(index.toString())
      }
      Image(item.img_url)
        .width(50)
        .height(50)
        .margin({ left: 13, right: 13 })
        .backgroundColor(Color.White)
        .borderRadius(12)
      Column() {
        Text(item.name)
          .fontColor($r('app.color.titleColor'))
          .fontSize(14)
        Text(item.content)
          .fontColor($r('app.color.subTitleColor'))
          .fontSize(12)
          .maxLines(2)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .alignItems(VerticalAlign.Center)
    .padding({
      left: 15,
      right: 15,
      top: 10,
      bottom: 10
    })
    .onClick(() => {
      openWebNaviDetailPage(item.url)
    })
  }

  onSearchClick() {
    if (StrUtil.isNotEmpty(this.searchText)) {
      WantUtil.toWebBrowser(`https://www.google.com.hk/search?q=${this.searchText}`)
    }
  }
}
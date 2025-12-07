import { getExtraInfo, getRealName, getShopInfoContent, ShopInfo, ShopInfos } from '../bean/ShopInfos'
import { NavigationComponent } from '../component/NavigationComponent'
import { router } from '@kit.ArkUI'
import { ArrayUtil, StrUtil } from '@pura/harmony-utils'


@Entry
@Component
struct ShopPage {
  shopInfos: ShopInfos = router.getParams() as ShopInfos
  shopInfoList: ShopInfo[][] = []
  tabStrs: string[] = []
  @State curTabIndex: number = -1
  @State curShopInfoList: ShopInfo[] = []
  @State curLineMsgList: string[] = []

  aboutToAppear(): void {
    let normalShopInfo = this.shopInfos.list.filter((shopInfo: ShopInfo) => {
      return (getShopInfoContent(shopInfo)?.class_type ?? '') == '1'
    })
    if (ArrayUtil.isNotEmpty(normalShopInfo)) {
      this.shopInfoList.push(normalShopInfo)
      this.tabStrs.push('普通')
    }

    const vipShopInfo = this.shopInfos.list.filter((shopInfo: ShopInfo) => {
      return (getShopInfoContent(shopInfo)?.class_type ?? '') == '2'
    })
    if (ArrayUtil.isNotEmpty(vipShopInfo)) {
      this.shopInfoList.push(vipShopInfo)
      this.tabStrs.push('VIP')
    }

    const svipShopInfo = this.shopInfos.list.filter((shopInfo: ShopInfo) => {
      return (getShopInfoContent(shopInfo)?.class_type ?? '') == '3'
    })
    if (ArrayUtil.isNotEmpty(svipShopInfo)) {
      this.shopInfoList.push(svipShopInfo)
      this.tabStrs.push('SVIP')
    }
    if (this.tabStrs.length > 0) {
      this.changeTabIndex(this.tabStrs.length - 1)
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Text()
        .width('100%')
        .height(425)
        .backgroundColor('#FBD029')
        .borderRadius({ bottomLeft: 30, bottomRight: 30 })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

      Column() {
        NavigationComponent({ title: "成为尊贵会员" })

        Row() {
          ForEach(this.tabStrs, (item: string, index: number) => {
            if (this.curTabIndex == index) {
              Text(item)
                .height('100%')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.titleColor'))
                .backgroundColor($r('app.color.white'))
                .borderRadius(12)
                .onClick(() => {
                  this.changeTabIndex(index)
                })
            } else {
              Text(item)
                .height('100%')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.titleColor'))
                .onClick(() => {
                  this.changeTabIndex(index)
                })
            }
          })
        }
        .height(55)
        .borderRadius(12)
        .backgroundColor("#66FFFFFF")
        .margin({
          left: 18,
          right: 18,
          top: 20,
        })

        List() {
          ListItem() {
            Row() {
              Column({ space: 15 }) {
                ForEach(this.curLineMsgList, (msg: string) => {
                  Row() {
                    Image($r('app.media.ic_check_mark'))
                      .width(15)
                      .height(15)
                      .margin({ right: 5 })
                    Text(msg)
                      .fontColor($r("app.color.titleColor"))
                      .textOverflow({ overflow: TextOverflow.Clip })
                      .fontSize(15)
                  }.alignItems(VerticalAlign.Center)
                })
              }
              .layoutWeight(1)
              .margin({ bottom: 30 })
              .alignItems(HorizontalAlign.Start)

              Image($r('app.media.ic_vip_package'))
                .width(87)
                .height(158)
                .alignSelf(ItemAlign.End)
            }
            .padding({ left: 18, right: 18, top: 18 })
            .justifyContent(FlexAlign.Start)
            .backgroundColor("#FBD029")
          }

          ForEach(this.curShopInfoList, (item: ShopInfo, index: number) => {
            LineItem({ item: item, index: index });
          })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      }
    }.width('100%')
    .height('100%')

  }

  changeTabIndex(index: number) {
    if (this.curTabIndex != index) {
      this.curTabIndex = index;
      this.curShopInfoList = this.shopInfoList[this.curTabIndex]
      this.curLineMsgList = getShopInfoContent(this.curShopInfoList[0])?.content_extra?.split(";")?.map((value) => {
        return value.replace('check-', '')
      }) ?? []
    }
  }
}

@Component
struct LineItem {
  item: ShopInfo | null = null
  index: number = 0
  isFirst: boolean = this.index == 0

  build() {
    RelativeContainer() {
      Row() {
        Column() {
          Row() {
            Text(getRealName(this.item!))
              .fontColor($r("app.color.titleColor"))
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
            if (this.index == 0) {
              Text('最热')
                .fontColor($r("app.color.white"))
                .fontSize(14)
                .margin({ left: 5 })
                .padding({
                  top: 2,
                  bottom: 2,
                  left: 5,
                  right: 5
                })
                .backgroundColor("#FC5E45")
                .borderRadius(12)
                .textAlign(TextAlign.Center)
            }
          }
          .alignItems(VerticalAlign.Center)

          Text(`¥ ${this.item?.price ?? ''}`)
            .fontColor($r("app.color.titleColor"))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 1 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 15 })
        .layoutWeight(1)

        Button("订阅")
          .width(70)
          .height(43)
          .margin({ right: 15 })
          .backgroundColor($r('app.color.titleColor'))
          .fontColor(Color.White)
          .fontSize(16)

      }.alignRules({
        center: { anchor: '__container__', align: VerticalAlign.Center },
      })

      if (StrUtil.isNotEmpty(getExtraInfo(this.item).trim())) {
        Text(getExtraInfo(this.item).trim())
          .fontColor($r("app.color.titleColor"))
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(16)
          .backgroundColor($r('app.color.themeColor'))
          .padding({
            top: 2,
            bottom: 2,
            left: 15,
            right: 15
          })
          .borderRadius({ bottomLeft: 10, topRight: 10 })
          .alignRules({
            left: { anchor: '__container__', align: HorizontalAlign.Start },
            bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
          })
      }
    }
    .height(100)
    .backgroundColor($r('app.color.white'))
    .margin({ left: 18, right: 18, top: 18 })
    .borderRadius({
      topLeft: 12,
      topRight: 12,
      bottomLeft: 12,
      bottomRight: 12
    })
    .borderColor("#FFB700")
    .borderWidth(this.index == 0 ? 2 : 0)
    .shadow(ShadowStyle.OUTER_DEFAULT_SM)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/PayPage',
        params: this.item!
      })
    })
  }
}
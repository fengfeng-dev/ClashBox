import { NavigationComponent } from '../component/NavigationComponent'
import { getRealName, ShopInfo } from '../bean/ShopInfos'
import { router } from '@kit.ArkUI'
import { PayViewModel } from '../viewmodel/PayViewModel'
import { PayTypeBean } from '../bean/PayTypeLabelBean'

@Entry
@ComponentV2
struct PayPage {
  private shopInfo: ShopInfo = router.getParams() as ShopInfo
  private viewModel: PayViewModel = new PayViewModel(this.shopInfo)

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Text()
        .width('100%')
        .height(215)
        .backgroundColor('#FBD029')
        .borderRadius({ bottomLeft: 30, bottomRight: 30 })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

      Column() {
        NavigationComponent({ title: "付款" })

        Column({ space: 15 }) {
          Text(getRealName(this.shopInfo))
            .fontColor($r("app.color.titleColor"))
            .textOverflow({ overflow: TextOverflow.Clip })
            .fontSize(22)
            .fontWeight(FontWeight.Bold)

          ForEach(this.viewModel.lineMsg, (msg: string) => {
            Row() {
              Image($r('app.media.ic_check_mark'))
                .width(15)
                .height(15)
                .margin({ right: 5 })
              Text(msg)
                .fontColor($r("app.color.titleColor"))
                .textOverflow({ overflow: TextOverflow.Clip })
                .fontSize(15)
                .layoutWeight(1)
            }.alignItems(VerticalAlign.Center)
          })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 23, left: 18, right: 18 })
        .padding(18)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .shadow(ShadowStyle.OUTER_DEFAULT_SM)

        Text("支付方式")
          .fontColor($r("app.color.titleColor"))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 18, top: 18, bottom: 18 })

        List({ space: 14 }) {
          ForEach(this.viewModel.payTypes, (item: PayTypeBean, index: number) => {
            ListItem() {
              Row() {
                Image(item.icon).width(30).height(30).margin({ right: 10 })
                Text(item.name)
                  .fontColor($r('app.color.titleColor'))
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .layoutWeight(1)
                Image($r('app.media.ic_check_mark'))
                  .width(20)
                  .width(20)
                  .visibility(this.viewModel.payTpyeIndex == index ? Visibility.Visible : Visibility.Hidden)
              }
              .height(60)
              .padding(16)
              .margin({ left: 18, right: 18 })
              .alignItems(VerticalAlign.Center)
              .backgroundColor(this.viewModel.payTpyeIndex != index ? $r('app.color.white') :
                $r('app.color.themeColorLight'))
              .borderRadius(12)
              .shadow(ShadowStyle.OUTER_DEFAULT_XS)
              .onClick(() => {
                this.viewModel.payTpyeIndex = index
              })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)


        Column() {
          Text(`￥${this.shopInfo.price}`)
            .fontColor($r("app.color.themeColor"))
            .textOverflow({ overflow: TextOverflow.Clip })
            .fontSize(30)
            .fontWeight(FontWeight.Bold)

          Text('待支付金额')
            .fontColor('#CC4C4C4C')
            .textOverflow({ overflow: TextOverflow.Clip })
            .fontSize(12)
            .fontWeight(FontWeight.Bold)

          Button("付款")
            .height(50)
            .margin({
              top: 13,
            })
            .width('100%')
            .fontColor($r("app.color.titleColor"))
            .fontWeight(FontWeight.Bold)
            .backgroundColor($r("app.color.themeColor"))
            .onClick(() => {
              this.viewModel.onPayClick()
            })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .padding({ left: 20, right: 20, top: 3 })
        .borderRadius({ topLeft: 12, topRight: 12 })
        .shadow(ShadowStyle.OUTER_DEFAULT_SM)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)

    }
  }

  onPageShow() {
    this.viewModel.onPageShow()
  }

}
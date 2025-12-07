import { router } from '@kit.ArkUI'

@Component
export struct NavigationComponent {
  title: string = ""
  leftPadding: number = 18

  build() {
    RelativeContainer() {
      Image($r('app.media.ic_back_banana'))
        .size({ width: 35, height: 35 })
        .margin({left:this.leftPadding})
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center }
        })
        .onClick((event) => {
          router.back()
        })

      Text(this.title)
        .fontColor($r("app.color.titleColor"))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .alignRules({
          middle: { anchor: '__container__', align: HorizontalAlign.Center },
          center: { anchor: '__container__', align: VerticalAlign.Center }
        })
    }
    .width('100%')
    .height(40)
    .margin({ top: 15 })
  }
}
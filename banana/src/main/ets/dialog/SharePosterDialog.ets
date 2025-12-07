import { DialogOptions } from "@pura/harmony-dialog"

@Builder
export function SharePosterDialog(options: SharePosterDialogOptions) {
  SharePosterComponent({
    options:options
  })
}

export interface  SharePosterDialogOptions extends  DialogOptions {
  qrcode: PixelMap | ResourceStr
  onSharePosterClick?:(id:string)=>void
  onSavePosterClick?:(id:string)=>void
  onCloseClick?:()=>void
}

@Component
struct SharePosterComponent {
  options?:SharePosterDialogOptions
  build() {
    Column() {
      Column() {
        Stack({ alignContent:Alignment.Bottom}) {
          Row() {
            Image(this.options?.qrcode ??  $r('app.media.app_icon'))
              .size({ width: 50, height: 50 })
              .margin({ right: 13 })

            Text('扫码下载 扫码即用\n专属二维码 按住扫码')
              .fontColor($r('app.color.titleColor'))
              .fontSize(14)
              .textAlign(TextAlign.Start)
          }
          .margin({ bottom:50 })
        }
        .width(340)
        .height(400)
        .backgroundImage($r('app.media.bg_share_download'))
        .backgroundImageSize(ImageSize.Cover)
        .id('poster')

        Column() {
          Button("海报分享")
            .width('100%')
            .height(45)
            .fontColor($r("app.color.titleColor"))
            .fontWeight(FontWeight.Bold)
            .backgroundColor($r("app.color.themeColor"))
            .onClick(() => {
              if(this.options?.onSharePosterClick){
                this.options.onSharePosterClick('poster')
              }
            })

          Button("保存相册")
            .width('100%')
            .height(45)
            .margin({
              top: 23,
            })
            .fontColor($r("app.color.white"))
            .fontWeight(FontWeight.Bold)
            .backgroundColor($r("app.color.titleColor"))
            .onClick(() => {
              if(this.options?.onSavePosterClick){
                this.options.onSavePosterClick('poster')
              }
            })
        }
        .width('100%')
        .padding({ left: 18, right: 18, bottom: 18 })
      }
      .width(340)
      .backgroundImage($r('app.media.bg_share_poster_dialog'))
      .backgroundImageSize(ImageSize.Cover)
      .borderRadius(30)

      Image($r('app.media.ic_close_share_dialog'))
        .size({ width: 50, height: 50 })
        .margin({ top: 20 })
        .onClick(()=>{
          if(this.options?.onCloseClick)
            this.options.onCloseClick()
        })
    }
    .width(340)
  }
}





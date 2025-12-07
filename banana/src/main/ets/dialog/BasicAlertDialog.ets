import { DialogHelper, DialogOptions } from '@pura/harmony-dialog'
import { DialogUtil, DisplayUtil } from '@pura/harmony-utils'

@Builder
export function BasicAlertDialog(options?: BasicAlertDialogOptions) {
  BasicAlertComponent({ options })
}

export interface  BasicAlertDialogOptions extends  DialogOptions {
  title?: string
  message?: string
  autoCancel?: boolean
  confirm?: string
  onConfirmClick?: () => void
  onCloseClick?: () => void
}

@Component
struct BasicAlertComponent {
  options?: BasicAlertDialogOptions

  build() {
    Column() {
      Column() {
        Image($r('app.media.ic_basic_alert'))
          .size({ width: 148, height: 222 })
          .zIndex(2)

        Column() {
          Text(this.options?.title ?? '温馨提示')
            .fontColor($r('app.color.titleColor'))
            .fontSize(20)
            .margin({ top: 20 })
            .fontWeight(FontWeight.Bold)
            .textAlign(TextAlign.Start)

          Text(this.options?.message ?? '\'速度更快\'')
            .fontColor("#999999")
            .fontSize(16)
            .margin({ top: 20 })
            .textAlign(TextAlign.Start)

          Button(this.options?.confirm ?? "确定")
            .width('100%')
            .height(45)
            .fontColor($r("app.color.titleColor"))
            .margin({ top: 20, bottom: 20 })
            .fontWeight(FontWeight.Bold)
            .backgroundColor($r("app.color.themeColor"))
            .onClick(() => {
              DialogHelper.closeDialog(this.options?.dialogId)
              if (this.options?.onConfirmClick) {
                this.options.onConfirmClick()
              }
            })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius(30)
        .margin({ top: -120 })
        .padding({ top: 120, left: 18, right: 18 })
      }

      Image($r('app.media.ic_close_share_dialog'))
        .size({ width: 50, height: 50 })
        .margin({ top: 20 })
        .onClick(() => {
          DialogHelper.closeDialog(this.options?.dialogId)
          if (this.options?.onCloseClick) {
            this.options.onCloseClick()
          }
        })
    }
    .width(px2vp(DisplayUtil.getWidth()) - 30)
  }
}



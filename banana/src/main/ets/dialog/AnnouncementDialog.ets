import { DialogHelper, DialogOptions } from '@pura/harmony-dialog';
import { LengthMetrics } from '@ohos.arkui.node';

@Builder
export function AnnouncementDialog(options: AnnouncementDialogOptions) {
  AnnouncementComponent({ options: options })
}

export interface AnnouncementDialogOptions extends DialogOptions {
  notice: string
  dialogId: string
}

@Component
struct AnnouncementComponent {
  options?: AnnouncementDialogOptions

  build() {
    Column() {
      Image($r('app.media.ic_logo_notice'))
        .size({ width: 78, height: 112 })
        .margin({ left: 23 })
        .zIndex(1)
        .alignSelf(ItemAlign.Start)
      Column() {
        Text('香蕉加速器 官方公告')
          .width(280)
          .height(79)
          .fontSize(22)
          .fontColor($r('app.color.titleColor'))
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.themeColorLight'))
          .borderRadius({ topLeft: 30, topRight: 30 })

        Scroll() {
          Text(this.options?.notice ?? '')
            .padding(10)
            .fontColor($r('app.color.titleColor'))
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .lineSpacing(LengthMetrics.vp(12))
        }
        .width(280)
        .height(360)
        .backgroundColor($r('app.color.white'))
        .borderRadius({ bottomLeft: 30, bottomRight: 30 })
      }
      .width(360)
      .margin({ top: -30 })

      Image($r('app.media.ic_close_share_dialog'))
        .size({ width: 50, height: 50 })
        .margin({ top: 20 })
        .onClick(() => {
          if(DialogHelper.isShowing(this.options?.dialogId ?? '')){
            DialogHelper.closeDialog(this.options?.dialogId ?? '')
          }
        })
    }.width(280)
  }
}
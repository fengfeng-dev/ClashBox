import { DialogHelper, SpinType } from '@pura/harmony-dialog';
import { ToastOptions, ToastUtil } from '@pura/harmony-utils';

export function showToast(msg: ResourceStr, options?: ToastOptions) {
  ToastUtil.showToast(msg, options ?? { alignment: Alignment.Bottom, offset: { dx: 0, dy: -200 } })
}

export function showLoadingDialog(loadingMsg: string = "加载中....") {
  DialogHelper.showLoadingDialog({
    loadType: SpinType.spinL,
    loadColor: $r('app.color.themeColor'),
    loadSize: 30,
    backgroundColor: Color.White,
    content: loadingMsg ?? "",
    fontSize: 15,
    fontColor: $r('app.color.titleColor'),
    padding: {
      top: 20,
      right: 30,
      bottom: 20,
      left: 30
    },
    autoCancel: false,
    backCancel:false
  })
}

export function closeLoadingDialog() {
  DialogHelper.closeLoading()
}
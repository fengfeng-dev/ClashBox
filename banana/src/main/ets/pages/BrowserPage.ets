import { router } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { WantUtil } from '@pura/harmony-utils';
import { BrowserArgument } from '../bean/BrowserArgument';
import { CookieUtils } from '../utils/CookieUtils';

@Entry
@Component
struct BrowserPage {
  webviewController: webview.WebviewController = new webview.WebviewController();
  path: string = (router.getParams() as BrowserArgument).path
  @State title: ResourceStr = $r('app.string.app_name')
  @State progressValue: number = 0
  @State progressVisibility: boolean = true

  aboutToAppear(): void {
    if (CookieUtils.isLogined()) {
      CookieUtils.getLocalCookie().forEach((value) => {
        webview.WebCookieManager.configCookieSync(this.path, value)
      })
    }
    webview.WebviewController.setWebDebuggingAccess(true)
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back_banana'))
          .size({ width: 35, height: 35 })
          .margin({ left: 18 })
          .onClick((event) => {
            if (this.webviewController.accessBackward()) {
              this.webviewController.backward()
            } else {
              router.back()
            }
          })

        Image($r('app.media.ic_close'))
          .size({ width: 25, height: 25 })
          .margin({ left: 10, right: 15 })
          .onClick((event) => {
            router.back()
          })

        Text(this.title)
          .layoutWeight(1)
          .fontColor($r("app.color.titleColor"))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .margin({ right: 18 })
          .textOverflow({ overflow: TextOverflow.MARQUEE })
      }
      .height(40)
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin({ top: 5 })

      if (this.progressVisibility) {
        Progress({ value: this.progressValue, total: 100, style: ProgressStyle.Linear, })
          .color($r('app.color.themeColorLight'))
      }

      Web({ src: this.path, controller: this.webviewController })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .onLoadIntercept((event: OnLoadInterceptEvent) => {
          let url = event.data.getRequestUrl()
          console.log("onLoadIntercept:" + url)
          if (url == "rocket://close") {
            router.back()
            return true
          }

          if (url.startsWith("mqqwpa://") || url.startsWith("mqqapi://")) {
            try {
              WantUtil.toWebBrowser(url)
              return true
            } catch (err) {
            }
          }

          if (url.startsWith("weixin://")) {
            try {
              WantUtil.toWebBrowser(url)
              return true
            } catch (err) {
            }
          }

          if (url.startsWith("alipays:") || url.startsWith("alipay")) {
            try {
              WantUtil.toWebBrowser(url)
              return true
            } catch (err) {
            }
          }

          return false;
        })
        .onPageBegin(() => {
          this.progressVisibility = true
        })
        .onProgressChange((event) => {
          this.progressValue = event.newProgress
        })
        .onPageEnd(() => {
          this.progressVisibility = false
        })
        .onTitleReceive((event) => {
          this.title = event.title
        })
        .onDownloadStart((event) => {
          WantUtil.toWebBrowser(event.url)
        })
        .fileAccess(true)
        .domStorageAccess(true)
        .javaScriptAccess(true)
        .multiWindowAccess(true)
        .allowWindowOpenMethod(true)
        .onWindowNew((event) => {
          openBrowserPage(event.targetUrl)
          // 将新窗口对应WebviewController返回给Web内核。
          // 如果不需要打开新窗口请调用event.handler.setWebController接口设置成null。
          // 若不调用event.handler.setWebController接口，会造成render进程阻塞。
          event.handler.setWebController(null);
        })
    }
  }

  onBackPress(): boolean | void {
    if (this.webviewController.accessBackward()) {
      this.webviewController.backward()
      return true
    }
  }
}

export function openBrowserPage(url: string) {
  router.pushUrl({
    url: 'pages/BrowserPage',
    params: {
      path: url
    }

  }, router.RouterMode.Standard)
}
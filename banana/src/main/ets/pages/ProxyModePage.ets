import { DialogUtil } from '@pura/harmony-utils'
import { ClashConfig, ProxyMode } from 'proxy_core'
import { ProxyModeInfo } from '../bean/ProxyMode'
import { EventHub, EventKey } from '../common/EventHub'
import { NavigationComponent } from '../component/NavigationComponent'
import ProxyModeViewModel from '../viewmodel/ProxyModeViewModel'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct ProxyModePage {
  clashConfig? : ClashConfig = AppStorage.get<ClashConfig>("clashConfig");

  @State proxyModeIndex: number = 0

  aboutToAppear(): void {
    this.proxyModeIndex = (this.clashConfig?.mode ?? ProxyMode.Rule) == ProxyMode.Rule ? 0 : 1
  }

  build() {
    Column() {
      NavigationComponent({ title: "代理模式" })

      List({initialIndex:this.proxyModeIndex}) {
        ForEach(ProxyModeViewModel.proxyModes, (item: ProxyModeInfo, index: number) => {
          ListItem() {
            Row() {
              Text(item.name)
                .fontColor($r('app.color.titleColor'))
                .fontSize(16)
                .fontWeight(FontWeight.Bold)

              Image($r('app.media.ic_help'))
                .width(20)
                .height(20)
                .margin({ left: 25 })
                .onClick(() => {
                  DialogUtil.showConfirmDialog({
                    title: "详情",
                    message: item.help,
                    confirm:{value:"",action:()=>{}},
                    autoCancel:true
                  })
                })

              Blank()
                .layoutWeight(1)

              Image($r('app.media.ic_check_mark'))
                .width(20)
                .width(20)
                .visibility(this.proxyModeIndex == index ? Visibility.Visible : Visibility.Hidden)
            }
            .height(60)
            .padding(16)
            .margin({ left: 18, right: 18 })
            .alignItems(VerticalAlign.Center)
            .backgroundColor(this.proxyModeIndex != index ? $r('app.color.white') : $r('app.color.themeColorLight'))
            .borderRadius(12)
            .shadow(ShadowStyle.OUTER_DEFAULT_XS)
            .onClick(() => {
              if(this.proxyModeIndex != index){
                this.proxyModeIndex = index
                const proxyMode = index == 0 ? ProxyMode.Rule : ProxyMode.Global
                EventHub.sendEvent(EventKey.SwitchModeCard,proxyMode)
                router.back()
              }
            })
          }.padding({ top: 20 })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .margin({ top: 30 })
      .padding({ top: 20 })
      .backgroundColor($r('app.color.white'))
      .scrollBar(BarState.Off)
      .borderRadius({ topLeft: 30, topRight: 30 })
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .width('100%')
    .height('100%')
    .backgroundColor("#FBD029")
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}
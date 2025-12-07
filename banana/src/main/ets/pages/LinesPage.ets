import { NavigationComponent } from '../component/NavigationComponent';
import { router } from '@kit.ArkUI';
import { Proxy, ProxyGroup } from 'proxy_core';
import { LinesViewModel } from '../viewmodel/LinesViewModel';


@Entry
@ComponentV2
struct LinesPage {
  private proxyGroup: ProxyGroup = router.getParams() as ProxyGroup;
  private viewModel = new LinesViewModel(this.proxyGroup);

  build() {
    Column() {
      NavigationComponent({ title: "节点选择" })

      List({ initialIndex: this.viewModel.defaultIndex }) {
        ForEach(this.proxyGroup?.proxies, (item: Proxy) => {
          this.lineItem(item!);
        })
      }
      .width('100%')
      .layoutWeight(1)
      .margin({ top: 20 })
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

  @Builder
  lineItem(item: Proxy) {
    ListItem() {
      Row() {
        Image(this.viewModel.getImageResourceByLineName(item.name))
          .size({ width: 28, height: 28 })
          .borderRadius(14)
          .shadow(ShadowStyle.OUTER_DEFAULT_XS)

        Text(item.name)
          .layoutWeight(1)
          .fontColor($r("app.color.titleColor"))
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(16)
          .margin({ left: 10, right: 10 })


        Toggle({ type: ToggleType.Checkbox, isOn: true })
          .selectedColor('#fc533d')
          .visibility((this.viewModel.now == item.name) ? Visibility.Visible : Visibility.Hidden)
      }
    }
    .backgroundColor((item.name != this.viewModel.now) ? $r('app.color.white') : $r('app.color.themeColorLight'))
    .padding({
      left: 16,
      right: 16,
      top: 16,
      bottom: 16
    })
    .margin({ left: 18, right: 18, top: 18 })
    .borderRadius({
      topLeft: 12,
      topRight: 12,
      bottomLeft: 12,
      bottomRight: 12
    })
    .shadow(ShadowStyle.OUTER_DEFAULT_SM)
    .onClick(() => {
      this.viewModel.onItemClick(item.name);
    })
  }
}


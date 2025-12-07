import { NaviLabelBean } from '../bean/NaviLabelBean';
import { naviList } from '../viewmodel/PersonalCenterViewModel';
import { NavigationComponent } from '../component/NavigationComponent';
import { router } from '@kit.ArkUI';
import { getExpireTimeText, getTrafficText, LoginResponseBean } from '../bean/LoginResponseBean';
import { AppUtil, DateUtil, PreferencesUtil } from '@pura/harmony-utils';
import LoginUtils from '../utils/LoginUtils';

@Entry
@Component
struct PersonalCenterPage {
  userInfo: LoginResponseBean = router.getParams() as LoginResponseBean
  expireTimeTxt: string = '0天'
  trafficTxt: string = '0GB'
  userName: string = 'test@qq.com'
  packageLevel: string = "LV0"

  aboutToAppear(): void {
    this.onUserInfoChange();
  }

  build() {
    Column() {
      Column() {

        NavigationComponent({ title: '个人中心', leftPadding: 0 })

        Row() {
          Image($r('app.media.ic_personal_avatar'))
            .size({ width: 60, height: 60 })
            .margin({ right: 13 })

          Column() {
            Text('邮箱账号')
              .fontColor($r("app.color.titleColor"))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)

            Text(this.userName)
              .fontColor($r("app.color.titleColor"))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Button("退出")
            .width(70)
            .height(43)
            .backgroundColor($r('app.color.titleColor'))
            .fontColor("#FBD029")
            .fontSize(16)
            .onClick(async () => {
              await LoginUtils.clearLoginInfo();
              router.clear();
              router.replaceUrl({
                url: 'pages/LoginPage'
              })
            })
        }
        .width('100%')
        .margin({ top: 32 })

        Row() {
          Text() {
            Span(this.packageLevel).fontSize(20).fontColor($r('app.color.titleColor')).fontWeight(FontWeight.Medium)
            Span("\n\n").fontSize(5)
            Span("套餐等级").fontSize(12).fontColor('#CC4C4C4C')
          }
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

          Divider()
            .strokeWidth(1)
            .height(33)
            .vertical(true)
            .color("D8D8D8")

          Text() {
            Span(this.expireTimeTxt).fontSize(20).fontColor($r('app.color.titleColor')).fontWeight(FontWeight.Medium)
            Span("\n\n").fontSize(5)
            Span("到期剩余").fontSize(12).fontColor('#CC4C4C4C')
          }
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

          Divider()
            .strokeWidth(1)
            .height(33)
            .vertical(true)
            .color("D8D8D8")

          Text() {
            Span(this.trafficTxt).fontSize(20).fontColor($r('app.color.titleColor')).fontWeight(FontWeight.Medium)
            Span("\n\n").fontSize(5)
            Span("剩余流量").fontSize(12).fontColor('#CC4C4C4C')
          }
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        }
        .width('100%')
        .height(80)
        .margin({ top: 32 })
        .alignItems(VerticalAlign.Center)
        .backgroundColor($r('app.color.white'))
        .shadow(ShadowStyle.OUTER_DEFAULT_SM)
        .borderRadius(12)

      }
      .width('100%')
      .height(259)
      .padding({ left: 18, right: 18 })
      .backgroundImage($r('app.media.bg_personal_top'))
      .backgroundImageSize(ImageSize.Cover)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

      Text('服务选项')
        .fontColor($r("app.color.titleColor"))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 30, left: 18 })

      Flex({ direction: FlexDirection.Row, wrap: FlexWrap.Wrap }) {
        ForEach(naviList, (item: NaviLabelBean) => {
          Column() {
            Image(item.icon).width(36).height(36).margin({ bottom: 16 })
            Text(item.name)
              .fontColor('#CC4C4C4C')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
          }
          .width('33%')
          .padding({ top: 15, bottom: 15 })
          .alignItems(HorizontalAlign.Center)
          .onClick(item.clickFunc)
        })
      }.width('100%')

      Blank()

      Text(`当前版本:v${AppUtil.getVersionName()}`)
        .fontColor($r("app.color.titleColor"))
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .alignSelf(ItemAlign.Center)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }

  onUserInfoChange() {
    //用户名
    this.userName = this.userInfo.true_name

    //套餐等级
    this.packageLevel = `LV${this.userInfo.class}`
    //时间
    this.expireTimeTxt = getExpireTimeText(this.userInfo);
    //流量
    this.trafficTxt = getTrafficText(this.userInfo);
  }
}


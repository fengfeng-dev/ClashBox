import { ShareInfoResponseBean } from '../bean/ShareInfoResponseBean';
import { NavigationComponent } from '../component/NavigationComponent';
import { router } from '@kit.ArkUI';
import {
    AppUtil,
    DateUtil,
    FileUtil,
    ImageUtil,
    PickerUtil,
    ScanUtil,
    SnapshotUtil
} from '@pura/harmony-utils';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { systemShare } from '@kit.ShareKit';
import { common } from '@kit.AbilityKit';
import { DialogHelper, SpinType } from '@pura/harmony-dialog';
import { SharePosterDialog, SharePosterDialogOptions } from '../dialog/SharePosterDialog';
import { showToast } from '../utils/ToastUtil';
import { fileUri } from '@kit.CoreFileKit';

let curQrcode: PixelMap | ResourceStr = $r('app.media.app_icon')

@Entry
@Component
struct InvitePage {
  shareInfo: ShareInfoResponseBean = router.getParams() as ShareInfoResponseBean
  @State qrcode: PixelMap | ResourceStr = $r('app.media.app_icon')

  async aboutToAppear() {
    this.qrcode = await ScanUtil.generateBarcode(this.shareInfo.message)
    curQrcode = this.qrcode
  }

  build() {
    Column() {
      NavigationComponent({ title: "我的邀请" })

      Image($r('app.media.ic_invite_avatar'))
        .size({ width: 70, height: 70 })
        .margin({ top: 20 })

      Column() {
        Text('推荐朋友获取奖励')
          .fontColor('#CC4C4C4C')
          .fontSize(14)
          .margin({ top: 55 })

        Row() {
          Text() {
            Span(`${this.shareInfo.paybacks?.data?.length ?? 0}人`)
              .fontColor($r('app.color.titleColor'))
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
            Span('\n\n').fontSize(5)
            Span('成功推荐')
              .fontColor('#CC4C4C4C')
              .fontSize(12)
          }
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

          Divider()
            .vertical(true)
            .width(1)
            .height(32)
            .backgroundColor("#D8D8D8")

          Text() {
            Span(`${this.shareInfo.paybacks_sum ?? 0}`)
              .fontColor($r('app.color.titleColor'))
              .fontWeight(FontWeight.Bold)
              .fontSize(24)
            Span('\n\n').fontSize(5)
            Span('当前奖励')
              .fontColor('#CC4C4C4C')
              .fontSize(12)
          }
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        }
        .margin({ top: 22 })
      }
      .width('100%')
      .height(182)
      .margin({ top: -40 })
      .backgroundImage($r('app.media.bg_invite_top'))
      .backgroundImageSize(ImageSize.Cover)

      Row() {
        Text() {
          Span(this.shareInfo.code?.code ?? '')
            .fontColor($r('app.color.titleColor'))
            .fontWeight(FontWeight.Bold)
            .fontSize(24)
          Span('\n\n').fontSize(5)
          Span('邀请码')
            .fontColor('#CC4C4C4C')
            .fontSize(12)
        }
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

        Divider()
          .vertical(true)
          .width(1)
          .height(32)
          .backgroundColor("#D8D8D8")

        Text() {
          Span('20%')
            .fontColor($r('app.color.titleColor'))
            .fontWeight(FontWeight.Bold)
            .fontSize(24)
          Span('\n\n').fontSize(5)
          Span('返利比例')
            .fontColor('#CC4C4C4C')
            .fontSize(12)
        }
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(110)
      .margin({ top: 10 })
      .backgroundImage($r('app.media.bg_invite_code'))
      .backgroundImageSize(ImageSize.Cover)

      Row() {
        Image(this.qrcode)
          .size({ width: 92, height: 92 })
          .margin({ right: 17 })

        Text('规则:好友通过您分享链接注册账号或者在APP内注册账号填写您的邀请码，即算推荐成功;当他每次获得会员时，您都可获得奖励!此活动于Apple Inc.无关')
          .layoutWeight(1)
          .fontColor($r('app.color.titleColor'))
          .fontSize(12)
      }
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .padding(12)
      .margin({ left: 18, right: 18, top: 20 })
      .shadow(ShadowStyle.OUTER_DEFAULT_SM)

      Column() {
        Button("海报分享")
          .width('100%')
          .height(55)
          .margin({
            top: 50,
          })
          .fontColor($r("app.color.titleColor"))
          .fontWeight(FontWeight.Bold)
          .backgroundColor($r("app.color.themeColor"))
          .onClick(() => {
            this.onShowPoserClick()
          })

        Button("链接分享")
          .width('100%')
          .height(55)
          .margin({
            top: 23,
          })
          .fontColor($r("app.color.white"))
          .fontWeight(FontWeight.Bold)
          .backgroundColor($r("app.color.titleColor"))
          .onClick(() => {
            this.onShareLinkClick();

          })
      }
      .width('100%')
      .padding({ left: 18, right: 18 })

    }
    .width('100%')
    .height('100%')
    .backgroundImage($r('app.media.bg_invite'))
    .backgroundImageSize(ImageSize.Cover)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  onShowPoserClick() {
    DialogHelper.showCustomDialog<SharePosterDialogOptions>(wrapBuilder(SharePosterDialog), {
      dialogId: "poster_dialog_id",
      autoCancel: false,
      qrcode: curQrcode,
      onSharePosterClick: async (id: string) => {
        await this.sharePoster(id);
      },
      onSavePosterClick: async (id: string) => {
        await this.savePoster(id);
      },
      onCloseClick: () => {
        if(DialogHelper.isShowing('poster_dialog_id')){
          DialogHelper.closeDialog("poster_dialog_id")
        }
      }
    })
  }

  onShareLinkClick() {
    let shareData: systemShare.SharedData = new systemShare.SharedData({
      utd: utd.UniformDataType.TEXT,
      content: this.shareInfo.message ?? '', // 仅为示例 使用时请替换为自己的链接
    });
    // 进行分享面板显示
    let controller: systemShare.ShareController = new systemShare.ShareController(shareData);
    let context = getContext(this) as common.UIAbilityContext;
    controller.show(context, {
      selectionMode: systemShare.SelectionMode.SINGLE,
      previewMode: systemShare.SharePreviewMode.DEFAULT,
    })
  }

  async savePoster(id: string) {
    try {
      const imageName = `${AppUtil.getBundleName()}_${DateUtil.getTodayStr('yyyy-MM-dd')}.png`;
      const uris = await PickerUtil.savePhoto([imageName]);
      const uri = uris[0];
      if (uri) {
        let pixelMap = await SnapshotUtil.get(id);
        let file = await FileUtil.open(uri);
        await ImageUtil.packToFileFromPixelMap(pixelMap, file.fd, { format: 'image/png', quality: 100 });
        FileUtil.close(file.fd);
        showToast("图片保存成功");
      } else {
        showToast("图片保存失败");
      }
    } catch (err) {
      showToast(`保存图片，异常：\n${JSON.stringify(err)}`);
    }
  }

  async sharePoster(id: string) {
    const filePath = `${getContext().filesDir}/temp/`;
    const imageName = `${AppUtil.getBundleName()}_share.png`;
    let saveSuccess = true;
    try {
      DialogHelper.showLoadingDialog({
        loadType: SpinType.spinP,
        loadColor: $r('app.color.themeColor'),
        loadSize: 70,
        backgroundColor: Color.White,
        fontSize: 18,
        fontColor: $r('app.color.titleColor'),
        padding: {
          top: 30,
          right: 50,
          bottom: 30,
          left: 50
        },
        autoCancel: false
      });
      let pixelMap = await SnapshotUtil.get(id);
      await ImageUtil.savePixelMap(pixelMap, filePath, imageName);
    } catch (e) {
      saveSuccess = false;
      showToast('分享失败，请稍后重试');
    } finally {
      DialogHelper.closeLoading();
    }
    if (saveSuccess) {
      let utdTypeId = utd.getUniformDataTypeByFilenameExtension('.png', utd.UniformDataType.IMAGE);
      let shareData: systemShare.SharedData = new systemShare.SharedData({
        utd: utdTypeId,
        uri: fileUri.getUriFromPath(filePath + imageName),
      });
      // 进行分享面板显示
      let controller: systemShare.ShareController = new systemShare.ShareController(shareData);
      let context = getContext() as common.UIAbilityContext;
      controller.show(context, {
        selectionMode: systemShare.SelectionMode.SINGLE,
        previewMode: systemShare.SharePreviewMode.DEFAULT,
      });
    }
  }
}




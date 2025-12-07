import { NaviLabelBean } from '../bean/NaviLabelBean';
import { router } from '@kit.ArkUI';
import { ArrayUtil, StrUtil } from '@pura/harmony-utils';
import { showToast } from '../utils/ToastUtil';
import { openBrowserPage } from '../pages/BrowserPage';
import { AnnouncementDialog, AnnouncementDialogOptions } from '../dialog/AnnouncementDialog';
import { DialogHelper } from '@pura/harmony-dialog';
import NetworkConstants from '../net/NetworkConstants';
import { Key } from '../utils/Key';
import { NoticeInfoBean } from '../bean/NoticeInfoBean';
import ApiService from '../net/ApiService';

let noticeInfo = AppStorage.get<NoticeInfoBean>(Key.noticeInfo)

export let naviList: NaviLabelBean[] = [
  {
    name: "个人中心",
    icon: $r('app.media.ic_nav_personal_center'),
    clickFunc: () => {
      openBrowserPage(NetworkConstants.getLinkUrl("/user"))
    }
  },
  {
    name: "购买套餐",
    icon: $r('app.media.ic_nav_buy'),
    clickFunc: async () => {
      const response = await ApiService.getShopInfo()
      if (response.isSuccess() && response.data) {
        const shopInfos = response.data;
        if (shopInfos.ret == 1 && ArrayUtil.isNotEmpty(shopInfos.list)) {
          router.pushUrl({
            url: 'pages/ShopPage',
            params: shopInfos
          })
        } else {
          showToast('未获取到商品信息')
        }
      } else {
        showToast('未获取到商品信息')
      }
    }
  },
  {
    name: "我的邀请",
    icon: $r('app.media.ic_nav_invite'),
    clickFunc: async () => {
      const response = await ApiService.getShareInfo();
      if (response.isSuccess() && response.data) {
        const shareInfo = response.data;
        if (shareInfo.ret == 1) {
          router.pushUrl({
            url: 'pages/InvitePage',
            params: shareInfo
          })
        } else {
          showToast(shareInfo.msg ?? '')
        }
      } else {
        showToast(response.message('获取信息失败，请稍后重试！'))
      }
    }
  },
  {
    name: "网址导航",
    icon: $r('app.media.ic_nav_web'),
    clickFunc: () => {
      router.pushUrl({
        url: 'pages/WebNaviPage'
      })
    }
  },
  {
    name: "代理模式",
    icon: $r('app.media.ic_nav_proxy_mode'),
    clickFunc: () => {
      router.pushUrl({
        url: 'pages/ProxyModePage'
      })
    }
  },
  {
    name: "官网公告",
    icon: $r('app.media.ic_nav_notice'),
    clickFunc: async () => {
      if (StrUtil.isNotEmpty(noticeInfo?.announce)) {
        const announcement = await StyledString.fromHtml(noticeInfo?.announce)
        const option: AnnouncementDialogOptions = {
          notice: announcement.getString(),
          dialogId: 'AnnouncementDialog'
        }
        DialogHelper.showCustomDialog<AnnouncementDialogOptions>(wrapBuilder(AnnouncementDialog), option)
      }
    }
  },
  {
    name: "服务协议",
    icon: $r('app.media.ic_nav_server_protocol'),
    clickFunc: () => {
      openBrowserPage(NetworkConstants.getLinkUrl("/tos"))
    }
  }
]

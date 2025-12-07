import { DialogHelper } from '@pura/harmony-dialog';
import { AppUtil, ArrayUtil, DialogUtil, LogUtil, StrUtil, WantUtil } from '@pura/harmony-utils';
import { Config, ConfigBanner } from '../bean/Config';
import {
  getExpireTimeText,
  getTrafficText,
  isExpired,
  isExpiredOrNoTraffic,
  isResidualTraffic,
  LoginResponseBean
} from '../bean/LoginResponseBean';
import url from '@ohos.url';
import { BasicAlertDialog, BasicAlertDialogOptions } from '../dialog/BasicAlertDialog';
import ClashViewModel from '../entryability/ClashViewModel';
import { ClashConfig, Profile, ProfileType, ProxyGroup, ProxyMode } from 'proxy_core';
import { closeLoadingDialog, showLoadingDialog, showToast } from '../utils/ToastUtil';
import { EventHub, EventKey } from '../common/EventHub';
import { Key } from '../utils/Key';
import { CookieUtils } from '../utils/CookieUtils';
import { AnnouncementDialog, AnnouncementDialogOptions } from '../dialog/AnnouncementDialog';
import { ConfigExtendedParams } from 'proxy_core/src/main/ets/models/ClashConfig';
import NetworkConstants from '../net/NetworkConstants';
import { NoticeInfoBean } from '../bean/NoticeInfoBean';
import ApiService from '../net/ApiService';
import router from '@ohos.router';
import { openBrowserPage } from '../pages/BrowserPage';
import LoginUtils from '../utils/LoginUtils';
import { JSON } from '@kit.ArkTS';

@ObservedV2
export class AccelerateViewModel {
  private  readonly TAG = 'AccelerateViewModel';
  noticeInfo = AppStorage.get<NoticeInfoBean>(Key.noticeInfo)
  @Trace curLineName: string = '未选中节点';
  @Trace vpnRunning: boolean = false
  @Trace expireTimeTxt: string = '0天'
  @Trace trafficTxt: string = '0GB'
  private config = AppStorage.get<Config>(Key.configInfo)
  @Trace userInfo?: LoginResponseBean;
  @Trace searchText: string = ''
  currentProfile?: Profile;
  proxyGroup?: ProxyGroup;
  isNoticeShowed: boolean = false;
  private defaultBanners: ConfigBanner[] = [
    {
      image: $r('app.media.banner_image2'),
      url: `store://appgallery.huawei.com/app/detail?id=${AppUtil.getBundleName()}`
    },
    {
      image: $r('app.media.banner_image1'),
      url: NetworkConstants.getLinkUrl("/user")
    }
  ]
  @Trace banners: ConfigBanner[] = this.config?.banner ?? this.defaultBanners;
  private needLoadCore = true;

  init() {
    this.onUserInfoChange();
    EventHub.on(EventKey.ChangeProxy, async (name: string) => {
      LogUtil.info(this.TAG, `ChangeProxy: ${name}`)
      await this.changeProxy(name)
    })
    EventHub.on(EventKey.SwitchModeCard, async (mode: ProxyMode) => {
      LogUtil.info(this.TAG, `SwitchModeCard: ${mode}`)
      await ClashViewModel.loadConfig(true)
    })
    EventHub.on(EventKey.StartedClash, () => {
      LogUtil.info(this.TAG, `StartedClash`)
      this.vpnRunning = true;
    })
    EventHub.on(EventKey.StopedClash, () => {
      LogUtil.info(this.TAG, `StopedClash`)
      this.vpnRunning = false;
    })
    EventHub.on(EventKey.FetchProxyGroup, async () => {
      const proxyGroups = await ClashViewModel.getProxyGroups(ProxyMode.Rule);
      LogUtil.info(this.TAG, `FetchProxyGroup:proxyGroups: ${JSON.stringify(proxyGroups)}`)
      this.proxyGroup = proxyGroups.find(group => group.name === "Proxy" || group.name === "Proxies");
      this.curLineName = this.proxyGroup?.now ?? '未选中节点';
      LogUtil.info(this.TAG, `FetchProxyGroup:proxyGroup: ${JSON.stringify(this.proxyGroup)}`)
    })
  }

  async onStartVpnClick() {
    if (!this.loginBlock()) {
      if (isExpiredOrNoTraffic(this.userInfo)) {
        this.showExpiredOrNoTrafficDialog()
      } else if (StrUtil.isEmpty(this.curLineName)) {
        DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
          dialogId: "BasicAlertDialog",
          title: '温馨提示',
          message: '未获取到任何节点，请检查您的账号信息，是否过期！！！',
          onCloseClick: () => {
            DialogHelper.closeDialog('BasicAlertDialog')
          },
          onConfirmClick: () => {
            DialogHelper.closeDialog('BasicAlertDialog')
          },
          autoCancel: false
        })
      } else {
        if (this.vpnRunning) {
          ClashViewModel.StopVpn()
        } else {
          ClashViewModel.StartVpn()
        }
      }
    }
  }

  async onPageShow(): Promise<void> {
    this.showNoticeDialog().then(() => {
    }).catch(() => {
    })

    if (CookieUtils.isLogined()) {
      const response = await ApiService.getUserInfo();
      if (response.isSuccess() && response.data?.data) {
        const newUserInfo: LoginResponseBean = response.data.data;
        let isLevelChanged: boolean = false;
        if (this.userInfo) {
          isLevelChanged = newUserInfo.class > this.userInfo.class
        }
        this.userInfo = newUserInfo;
        LoginUtils.setLoginInfo(newUserInfo);
        this.onUserInfoChange();
        this.updateProfile(this.userInfo.pc_sub, isLevelChanged)
      }
    }
  }

  async changeProxy(select: string) {
    if (this.currentProfile) {
      this.curLineName = select;
      const proxyGroupName = this.proxyGroup?.name ?? 'Proxy'
      await ClashViewModel.changeProxy(this.currentProfile, proxyGroupName, select);
      await ClashViewModel.changeProxy(this.currentProfile, "GLOBAL", select);
    }
  }

  async changeProxyMode(mode: ProxyMode) {
    let clashConfig = AppStorage.get<ClashConfig>("clashConfig");
    if (clashConfig) {
      clashConfig.mode = mode;
      if (this.currentProfile) {
        await ClashViewModel.loadConfig(true)
      }
    }
  }

  @Monitor("userInfo")
  onUserInfoChange() {
    //时间
    this.expireTimeTxt = getExpireTimeText(this.userInfo);
    //流量
    this.trafficTxt = getTrafficText(this.userInfo);
  }

  onCustomerServiceClick() {
    if (!this.loginBlock()) {
      openBrowserPage(`${this.noticeInfo?.support ?? ''}`)
    }
  }

  onPersonalCenterClick() {
    if (!this.loginBlock() && this.userInfo != null) {
      router.pushUrl({
        url: 'pages/PersonalCenterPage',
        params: this.userInfo
      })
    }
  }

  onLineClick() {
    if (!this.loginBlock()) {
      if (!this.proxyGroup || StrUtil.isEmpty(this.curLineName) || this.curLineName == "未选中节点") {
        DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
          title: '温馨提示',
          message: '未获取到任何节点，请检查您的账号信息，是否过期！！！',
          onCloseClick: () => {
          },
          onConfirmClick: () => {
          },
          autoCancel: false
        })
      } else if (isExpiredOrNoTraffic(this.userInfo)) {
        this.showExpiredOrNoTrafficDialog()
      } else {
        router.pushUrl({
          url: 'pages/LinesPage',
          params: this.proxyGroup!
        })
      }
    }
  }

  onWebsiteClick() {
    if (!this.loginBlock()) {
      router.pushUrl({
        url: 'pages/WebNaviPage'
      })
    }
  }

  onSearchClick() {
    if (!this.loginBlock()) {
      if (!this.vpnRunning) {
        DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
          title: '温馨提示',
          message: '请先启动VPN再访问全球互联网!!!',
          autoCancel: false
        })
      }else{
        if (StrUtil.isNotEmpty(this.searchText)) {
          WantUtil.toWebBrowser(`https://www.google.com.hk/search?q=${this.searchText}`)
        }
      }
    }
  }

  onGiftClick() {
    if (!this.loginBlock()) {
      openBrowserPage(NetworkConstants.getLinkUrl('/user/lottery_wheel'))
    }
  }

  async onShareClick() {
    if (!this.loginBlock()) {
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
  }

  async onShopClick() {
    if (!this.loginBlock()) {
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
  }

  private loginBlock(): boolean {
    if (CookieUtils.isLogined()) {
      return false
    } else {
      DialogUtil.showPrimaryDialog({
        message: '请先登录使用！',
        primaryButton: {
          value: '取消', fontColor: $r('app.color.themeColorLight'), action: () => {
          }
        },
        secondaryButton: {
          value: '确定', fontColor: $r('app.color.themeColorLight'), action: () => {
            router.replaceUrl({
              url: "pages/LoginPage"
            })
          }
        }
      })
      return true
    }
  }

  private async showNoticeDialog() {
    if (!this.isNoticeShowed && StrUtil.isNotEmpty(this.noticeInfo?.announce)) {
      const announcement = await StyledString.fromHtml(this.noticeInfo?.announce)
      const option: AnnouncementDialogOptions = {
        notice: announcement.getString(),
        dialogId: 'AnnouncementDialog'
      }
      DialogHelper.showCustomDialog<AnnouncementDialogOptions>(wrapBuilder(AnnouncementDialog), option)
      this.isNoticeShowed = true
    }
  }

  private async updateProfile(pcSub: string, isLevelChanged: boolean) {
    //更新订阅文件
    if (StrUtil.isEmpty(this.userInfo?.pc_sub)) {
      LogUtil.debug(this.TAG,"订阅地址为空")
      return
    }
    try {
      url.URL.parseURL(pcSub)
    } catch (e) {
      LogUtil.debug(this.TAG,'订阅地址格式错误')
      DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
        title: '温馨提示',
        message: '订阅地址是非法的URL!!!',
        onCloseClick: () => {
        },
        onConfirmClick: () => {
        },
        autoCancel: false
      })
      return
    }
    let profiles = await ClashViewModel.getProfiles();
    //是否需要下载订阅文件/更新订阅文件
    let pendingProfile: Profile | null = null
    let newProfile: boolean = false;
    if (ArrayUtil.isEmpty(profiles)) { //新导入profile

      const profile: Profile = new Profile(ProfileType.Url, pcSub)
      profile.loadContext(AppUtil.getContext());
      profile.name = '香蕉VPN';
      profile.autoUpdate = false;

      pendingProfile = profile;
      newProfile = true;
      LogUtil.debug(this.TAG,'Profile列表为空，新导入profile:'+JSON.stringify( profile))

    } else { //判断是否更新profile
      LogUtil.debug(this.TAG,'Profile列表不为空')
      const profile = profiles[0];
      if (profile.url != pcSub || isLevelChanged) { //更新订阅
        profile.url = pcSub
        pendingProfile = profile;
        if (isLevelChanged) {
          LogUtil.debug(this.TAG, '订阅地址不一致,更新profile:' + JSON.stringify(profile))
        } else {
          LogUtil.debug(this.TAG, '等级改变,更新profile:' + JSON.stringify(profile))
        }
      } else {
        LogUtil.debug(this.TAG, '订阅地址一致,等级未变,无需更新profile')
      }
    }
    //判断是否需要下载或者更新
    if (pendingProfile != null) {
      this.needLoadCore = true;
      if (newProfile) {
        LogUtil.debug(this.TAG, '下载配置文件')
        showLoadingDialog("下载配置文件...")
      } else {
        LogUtil.debug(this.TAG, '更新配置文件')
      }

      // 优化后的重试逻辑，增加延迟重试
      const maxRetries = 3;
      let success = false;

      for (let attempt = 1; attempt <= maxRetries; attempt++) {
        try {
          await pendingProfile.checkAndUpdate((c) => ClashViewModel.VailConfig(c))
          const isExists = await pendingProfile.check();
          if (isExists) {
            await ClashViewModel.profileRepo.addOrUpdate(pendingProfile)
            success = true;
            break;
          } else {
            throw new Error("文件保存失败！");
          }
        } catch (e) {
          LogUtil.debug(this.TAG, '下载配置文件失败(尝试' + attempt + '/' + maxRetries + '):' + e)

          // 如果不是最后一次尝试，等待一段时间再重试
          if (attempt < maxRetries) {
            // 指数退避延迟重试，第一次等待1.5秒，第二次等待3秒
            await new Promise<void>(resolve => setTimeout(resolve, 1500 * attempt));
          }
        }
      }

      if (newProfile) {
        closeLoadingDialog()
      }

      if (!success) {
        if (newProfile) {
          LogUtil.debug(this.TAG, '下载配置文件失败,重试次数已用完')
          DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
            title: '温馨提示',
            message: '导入配置文件失败，请重启APP重试',
            onCloseClick: () => {
            },
            onConfirmClick: () => {
              AppUtil.exit()
            },
            autoCancel: false
          })
        } else {
          showToast("配置文件更新失败，请检查网络连接后重试！")
          LogUtil.debug(this.TAG, '更新配置文件失败,重试次数已用完')
        }
        return;
      }
    }
    if (this.needLoadCore) {
      LogUtil.debug(this.TAG, '开始加载配置')
    } else {
      LogUtil.debug(this.TAG, '配置已存在，无需重新加载')
    }
    profiles = await ClashViewModel.getProfiles();
    if (ArrayUtil.isNotEmpty(profiles) && this.needLoadCore) {
      this.needLoadCore = false;
      this.currentProfile = profiles[0];
      let clashConfig = AppStorage.get<ClashConfig>("clashConfig");
      await ClashViewModel.loadProfileAndConfig(this.currentProfile.id, clashConfig, {
        "is-patch": false,
        "is-compatible": true,
        "override-dns": clashConfig?.overrideDns,
        "selected-map": this.currentProfile.getSelectedMap()
      } as ConfigExtendedParams)
    }
  }

  private showExpiredOrNoTrafficDialog() {
    if (isExpired(this.userInfo)) {
      DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
        title: '您的会员已到期',
        message: '香蕉VPN会员已过期，请及时续费!!!',
        confirm: '立即续费',
        onCloseClick: () => {
        },
        onConfirmClick: () => {
          this.onShopClick()
        },
        autoCancel: false
      })
    } else if (!isResidualTraffic(this.userInfo)) {
      DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
        title: '提示',
        message: '流量已用尽，请购买套餐后使用!!!',
        confirm: '立即续费',
        onCloseClick: () => {
        },
        onConfirmClick: () => {
          this.onShopClick()
        },
        autoCancel: false
      })
    }
  }
}



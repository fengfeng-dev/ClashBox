import { DialogHelper } from '@pura/harmony-dialog';
import { AppUtil, ArrayUtil, DialogUtil, LogUtil, PreferencesUtil, StrUtil, WantUtil } from '@pura/harmony-utils';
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
import { openWebNaviDetailPage } from '../pages/WebNaviDetailPage';
import router from '@ohos.router';
import { openBrowserPage } from '../pages/BrowserPage';
import LoginUtils from '../utils/LoginUtils';

@ObservedV2
export class AccelerateViewModel {
  noticeInfo = AppStorage.get<NoticeInfoBean>(Key.noticeInfo)
  @Trace curLineName: string = '未选中节点';
  @Trace vpnRunning: boolean = false
  @Trace expireTimeTxt: string = '0天'
  @Trace trafficTxt: string = '0GB'
  @Trace userInfo?: LoginResponseBean;
  @Trace searchText: string = ''
  currentProfile?: Profile;
  proxyGroup?: ProxyGroup;
  proxyMode: ProxyMode = ProxyMode.Rule;
  isNoticeShowed: boolean = false;
  private config = AppStorage.get<Config>(Key.configInfo)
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
  private startCored = false;

  init() {
    this.onUserInfoChange();
    this.proxyMode = PreferencesUtil.getNumberSync(Key.proxyMode, 0) ? ProxyMode.Rule : ProxyMode.Global;
    EventHub.on(EventKey.ChangeProxy, async (name: string) => {
      LogUtil.debug(`[changeProxy] name: ${name}`)
      await this.changeProxy(name)
    })
    EventHub.on(EventKey.SwitchModeCard, async (mode: ProxyMode) => {
      LogUtil.debug(`[changeProxyMode] mode: ${mode}`)
      await this.changeProxyMode(mode)
    })
    EventHub.on(EventKey.StartedClash, () => {
      LogUtil.debug('[startedClash]')
      this.vpnRunning = true;
    })
    EventHub.on(EventKey.StopedClash, () => {
      LogUtil.debug('[stopedClash]')
      this.vpnRunning = false;
    })
    EventHub.on(EventKey.FetchProxyGroup, async () => {
      const proxyGroups = await ClashViewModel.getProxyGroups(ProxyMode.Rule);
      LogUtil.debug(`[fetchProxyGroup] proxyGroups:${JSON.stringify(proxyGroups)}`)
      this.proxyGroup = proxyGroups.find(group => group.name == "Proxy" || group.name == "Proxies");
      this.curLineName = this.proxyGroup?.now ?? '未选中节点';
      LogUtil.debug(`[fetchProxyGroup] proxyGroup:${JSON.stringify(this.proxyGroup)}`)
    })
  }

  async onStartVpnClick() {
    if (!this.loginBlock()) {
      if (isExpiredOrNoTraffic(this.userInfo)) {
        this.showExpiredOrNoTrafficDialog()
      } else if (!this.proxyGroup || StrUtil.isEmpty(this.curLineName) || this.curLineName == "未选中节点") {
        DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
          title: '温馨提示',
          message: '未获取到任何节点，请检查您的账号信息，是否过期！！！',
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
        let isLevelChanged = false;
        if (this.userInfo) {
          isLevelChanged = newUserInfo.class != this.userInfo.class
        }
        this.userInfo = newUserInfo;
        LoginUtils.setLoginInfo(newUserInfo)
        this.updateProfile(this.userInfo.pc_sub, isLevelChanged)
        this.onUserInfoChange()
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
      if (isExpiredOrNoTraffic(this.userInfo)) {
        this.showExpiredOrNoTrafficDialog()
      } else if (!this.proxyGroup || StrUtil.isEmpty(this.curLineName) || this.curLineName == "未选中节点") {
        DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
          title: '温馨提示',
          message: '未获取到任何节点，请检查您的账号信息，是否过期！！！',
          onCloseClick: () => {
          },
          autoCancel: false
        })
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
      } else {
        if (StrUtil.isNotEmpty(this.searchText)) {
          WantUtil.toWebBrowser(`https://www.google.com.hk/search?q=${this.searchText}`)
        }
      }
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

  onGiftClick() {
    if (!this.loginBlock()) {
      openBrowserPage(NetworkConstants.getLinkUrl('/user/lottery_wheel'))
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
      LogUtil.debug('[updateProfile] 订阅URL为空，跳过更新');
      return
    }
    try {
      url.URL.parseURL(pcSub)
    } catch (e) {
      LogUtil.debug('[updateProfile] 订阅URL无效:', pcSub);
      DialogHelper.showCustomDialog<BasicAlertDialogOptions>(wrapBuilder(BasicAlertDialog), {
        title: '温馨提示',
        message: '订阅地址是非法的URL!!!',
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
      profile.name = AppUtil.getBundleName();
      profile.autoUpdate = false;

      pendingProfile = profile;
      newProfile = true;
      LogUtil.debug('[updateProfile] Profile列表为空，创建新的Profile');
    } else { //判断是否更新profile
      LogUtil.debug('[updateProfile] Profile列表不为空，判断是否需要更新');
      const profile = profiles[0];
      LogUtil.debug(`[updateProfile] 当前订阅URL: ${profile.url}, 新订阅URL: ${pcSub}, 用户等级是否发生变化: ${isLevelChanged}`);
      if (profile.url != pcSub || isLevelChanged) { //更新订阅
        profile.url = pcSub
        pendingProfile = profile;
        this.startCored = true;
        LogUtil.debug('[updateProfile] 订阅发生改变，更新订阅文件');
      } else {
        LogUtil.debug('[updateProfile] 订阅未发生改变，不更新订阅文件');
      }
    }
    //判断是否需要下载或者更新
    if (pendingProfile != null) {
      if (newProfile) {
        showLoadingDialog("下载配置文件...")
      }

      // 使用遍历方式替代 while 循环，实现更清晰的重试逻辑
      let updateResult = false;
      const maxRetries = 3;
      for (let attempt = 1; attempt <= maxRetries; attempt++) {
        try {
          LogUtil.debug(`[updateProfile] 尝试更新Profile，第 ${attempt}/${maxRetries} 次尝试`);
          await pendingProfile.checkAndUpdate((c) => ClashViewModel.VailConfig(c))
          const isExists = await pendingProfile.check();
          if (isExists) {
            await ClashViewModel.profileRepo.addOrUpdate(pendingProfile)
            LogUtil.debug('[updateProfile] Profile更新成功');
            updateResult = true;
            EventHub.sendEvent(EventKey.FetchProfile, null)
            break; // 成功则跳出循环
          } else {
            LogUtil.warn('[updateProfile] Profile文件保存失败');
          }
        } catch (e) {
          LogUtil.error(`[updateProfile] Profile更新失败，错误信息: ${e}`, e);
          if (attempt === maxRetries) {
            LogUtil.error('[updateProfile] 所有重试尝试均已失败');
          } else {
            // 添加延迟再重试，使用指数退避策略 (1秒, 2秒, 4秒)
            const delay = Math.pow(2, attempt - 1) * 1000;
            LogUtil.debug(`[updateProfile] 等待 ${delay}ms 后重试`);
            await new Promise<void>(resolve => setTimeout(resolve, delay));
          }
        }
      }
      if (newProfile) {
        closeLoadingDialog()
      }
      if (!updateResult && newProfile && !isExpiredOrNoTraffic(this.userInfo)) {
        LogUtil.debug('[updateProfile] 导入配置文件失败，请重启应用或联系管理员!!!')
        DialogUtil.showPrimaryDialog({
          message: '导入配置文件失败，请重启应用或联系管理员!!!',
          primaryButton: {
            value: '取消', fontColor: $r('app.color.themeColorLight'), action: () => {
            }
          },
          secondaryButton: {
            value: '确定', fontColor: $r('app.color.themeColorLight'), action: () => {
              AppUtil.exit();
            }
          }
        })
        return
      }
    }
    profiles = await ClashViewModel.getProfiles();
    if (ArrayUtil.isNotEmpty(profiles) && !this.startCored) {
      LogUtil.debug('[updateProfile] 启动Clash');
      this.startCored = true;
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



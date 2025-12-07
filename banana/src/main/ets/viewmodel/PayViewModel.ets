import { StrUtil } from '@pura/harmony-utils';
import { NoticeInfoBean } from '../bean/NoticeInfoBean';
import { PayTypeBean } from '../bean/PayTypeLabelBean';
import { getShopInfoContent, ShopInfo } from '../bean/ShopInfos';
import ApiService from '../net/ApiService';
import { openBrowserPage } from '../pages/BrowserPage';
import { Key } from '../utils/Key';
import { showToast } from '../utils/ToastUtil';

@ObservedV2
export class PayViewModel {
  @Trace lineMsg: Array<string> = [];
  @Trace payTypes: PayTypeBean[] = [];
  @Trace payTpyeIndex: number = -1
  private shopInfo: ShopInfo;
  private noticeInfo = AppStorage.get<NoticeInfoBean>(Key.noticeInfo);
  private curPayType: string = ''
  private curPayPid: string = ''

  constructor(shopInfo: ShopInfo) {
    this.shopInfo = shopInfo;
    this.lineMsg = getShopInfoContent(this.shopInfo)?.content_extra?.split(";")?.map((value) => {
      return value.replace('check-', '')
    }) ?? []
    this.payTypes = this.getPayTypes()
  }


  getPayTypes(): PayTypeBean[] {
    let payTypes: PayTypeBean[] = []
    if (this.noticeInfo?.payments.alipay ?? true) {
      payTypes.push({
        name: "支付宝",
        icon: $r('app.media.ic_alipay'),
        payType: 'alipay'
      });
    }
    if (this.noticeInfo?.payments.wechat ?? true) {
      payTypes.push({
        name: "微信",
        icon: $r('app.media.ic_wechat'),
        payType: 'wechat'
      });
    }
    if (this.noticeInfo?.payments.credit ?? true) {
      payTypes.push({
        name: "信用卡",
        icon: $r('app.media.ic_card'),
        payType: 'credit'
      });
    }
    if (this.noticeInfo?.payments.crypto ?? true) {
      payTypes.push({
        name: "虚拟币",
        icon: $r('app.media.ic_bit'),
        payType: 'crypto'
      });
    }
    return payTypes;
  }

  async onPageShow() {
    if (StrUtil.isNotEmpty(this.curPayType) && StrUtil.isNotEmpty(this.curPayPid)) {
      const response = await ApiService.getPurchaseResult(
        this.curPayType,
        this.curPayPid
      );
      if (response.isSuccess() && response.data) {
        const payResult = response.data
        showToast(payResult.message)
        this.curPayType = ''
        this.curPayPid = ''
      } else {
        showToast(response.message())
      }
    }
  }

  async onPayClick() {
    if (this.payTpyeIndex == -1) {
      showToast('请选择支付方式')
      return;
    }
    const payType = this.payTypes[this.payTpyeIndex].payType
    const response = await ApiService.purchase(
      payType,
      this.shopInfo
    );
    if (response.isSuccess() && response.data) {
      const payResponse = response.data
      if (payResponse.code == 0) {
        this.curPayType = payType
        this.curPayPid = payResponse.pid
        openBrowserPage(payResponse.url)
      } else {
        showToast(payResponse.message ?? '支付失败，请稍后重试')
      }
    } else {
      showToast(response.message('支付失败，请稍后重试'))
    }
  }
}

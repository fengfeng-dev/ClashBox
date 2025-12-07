import { Proxy, ProxyGroup } from 'proxy_core';
import { EventHub, EventKey } from '../common/EventHub';
import { router } from '@kit.ArkUI';

@ObservedV2
export class LinesViewModel {
  @Trace now: string = ''
  @Trace defaultIndex = 0;
  private countries: Record<string, Resource> = {
    '美国': $r('app.media.ic_country_us'),
    '香港': $r('app.media.ic_country_hk'),
    '新加': $r('app.media.ic_country_sg'),
    '日本': $r('app.media.ic_country_jp'),
    '回国': $r('app.media.ic_country_cn'),
    '中国': $r('app.media.ic_country_cn'),
    '台湾': $r('app.media.ic_country_tw'),
    '菲律': $r('app.media.ic_country_ph'),
    '俄罗': $r('app.media.ic_country_ru'),
    '韩国': $r('app.media.ic_country_kr'),
    '德国': $r('app.media.ic_country_de'),
    '英国': $r('app.media.ic_country_gb'),
    '法国': $r('app.media.ic_country_fr'),
    '越南': $r('app.media.ic_country_vn'),
    '印度': $r('app.media.ic_country_in'),
    '印尼': $r('app.media.ic_country_id'),
    '澳门': $r('app.media.ic_country_mo'),
    '马来': $r('app.media.ic_country_my'),
    '荷兰': $r('app.media.ic_country_nl'),
    '罗马': $r('app.media.ic_country_ro'),
    '澳大': $r('app.media.ic_country_au')
  };
  private regex: RegExp =
    new RegExp("(美国|香港|新加|日本|回国|中国|台湾|菲律|俄罗|韩国|德国|英国|法国|越南|印度|印尼|澳门|马来|荷兰|罗马|澳大)");
  private proxyGroup: ProxyGroup;

  constructor(proxyGroup: ProxyGroup) {
    this.proxyGroup = proxyGroup;
    this.now = this.proxyGroup?.now ?? '';
    this.defaultIndex = this.proxyGroup.proxies.findIndex((item: Proxy) => item.name == this.now) ?? 0;
  }


  getImageResourceByLineName(lineName: string): Resource {
    const regExpMatchResult = lineName.match(this.regex);
    if (regExpMatchResult && regExpMatchResult.length > 0) {
      // 返回匹配上的第一个结果（匹配结果是一个数组，第一个匹配项是完整匹配）
      const key = regExpMatchResult[0]
      if (this.countries[key]) {
        return this.countries[key]
      }
    }
    return $r('app.media.app_icon')
  }

  onItemClick(name: string) {
    if (this.now != name) {
      this.now = name
      EventHub.sendEvent(EventKey.ChangeProxy, name);
      router.back()
    }
  }
}
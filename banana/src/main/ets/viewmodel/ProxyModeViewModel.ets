import { ProxyModeInfo } from '../bean/ProxyMode';

class ProxyModeViewModel {
  proxyModes: ProxyModeInfo[] = [
    {
      name: "规则模式",
      help: "国内业务访问走本地流量，海外业务走代理服务器访问；"
    },
    {
      name: "全局模式",
      help: "所有流量通过海外代理服务器进行访问，改变IP；（Ins、Tiktok、X、Pinteret、ChatGPT需要全局模式）"
    }
  ];
}

export default new ProxyModeViewModel()
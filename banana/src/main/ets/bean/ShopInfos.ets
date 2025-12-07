import { JSON } from '@kit.ArkTS';

export interface ShopInfos {
  ret: number,
  list: ShopInfo[]
}

export interface ShopInfo {
  id: number
  name: string
  order0: number
  price: string
  type: number
  content: string
  auto_renew: number
  auto_reset_bandwidth: number
  status: number
}

export interface ShopInfoContent {
  bandwidth: string
  expire: string
  class_type: string
  class_expire: string
  speedlimit: string
  connector: string
  content_extra: string
}

export function getShopInfoContent(shopInfo?: ShopInfo): ShopInfoContent|null {
  if(shopInfo == null){
    return null;
  }
  const newContent = shopInfo.content.replace('\"class\"', '\"class_type\"')
  return JSON.parse(newContent) as ShopInfoContent;
}

export function getRealName(shopInfo?: ShopInfo): string {
  if (shopInfo == null) {
    return '';
  }
  let realName = shopInfo.name.replace(" ", "").replace(RegExp("^[0-9]+"), "")
  const strs = realName.split(":")
  if (strs.length == 2) {
    realName = strs[1]
  }
  const index = realName.indexOf("送", 0)
  if (index != -1) {
    realName = realName.substring(0, index)
  }
  return realName
}

export function getExtraInfo(shopInfo?: ShopInfo): string {
  if (shopInfo == null) {
    return '';
  }
  let realName = shopInfo.name.replace(" ", "").replace(RegExp("^[0-9]+"), "")
  const strs = realName.split(":")
  if (strs.length == 2) {
    realName = strs[1]
  }

  let extraInfo = ''
  if (strs.length == 2) {
    extraInfo = strs[0]
  }

  const index = realName.indexOf("送", 0)
  if (index != -1) {
    extraInfo += `${realName.substring(index)}`
  }
  return extraInfo
}




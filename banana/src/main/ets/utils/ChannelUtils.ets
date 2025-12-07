import { StrUtil } from "@pura/harmony-utils"

export function getChannel(): string {
  let channel = 'huawei'
  if (StrUtil.isEmpty(channel)) {
    channel = "huawei"
  }
  return channel
}

export function isHuawei(): boolean {
  return getChannel() == "huawei"
}
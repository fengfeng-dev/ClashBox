import { ArrayUtil, PreferencesUtil } from "@pura/harmony-utils";
import { Key } from "./Key";

export class CookieUtils {
  private static cookies: string[] = []

  static async saveCookie(cookies: string[]): Promise<void> {
    CookieUtils.cookies = cookies;
    await PreferencesUtil.put(Key.cookie, cookies)
  }

  static getLocalCookie(): string[] {
    if (ArrayUtil.isEmpty(CookieUtils.cookies)) {
      CookieUtils.cookies = PreferencesUtil.getSync(Key.cookie, []) as string[]
    }
    return CookieUtils.cookies;
  }

  static getLocalCookieStr():string{
    let localCookieStr = ''
    const cookies = CookieUtils.getLocalCookie();
    if (ArrayUtil.isNotEmpty(cookies)) {
      localCookieStr = cookies.join(';')
    }
    return localCookieStr;
  }

  static isLogined(): boolean {
    return ArrayUtil.isNotEmpty(CookieUtils.getLocalCookie())
  }

  static clearCookie(): void {
    CookieUtils.cookies = []
    PreferencesUtil.deleteSync(Key.cookie)
  }
}
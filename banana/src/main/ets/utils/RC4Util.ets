import { util } from '@kit.ArkTS';
import { Base64Util } from '@pura/harmony-utils';

export class RC4Util {
  static readonly RC4_SECRET = "RocketMaker";

  private static initKey(aKey: string): number[] {
    const bkey = new util.TextEncoder('utf-8').encode(aKey);
    const state: number[] = [];
    for (let i = 0; i < 256; i++) {
      state.push(i);
    }
    let index1 = 0;
    let index2 = 0;

    if (bkey.length === 0) {
      return [];
    }

    for (let i = 0; i < 256; i++) {
      index2 = (bkey[index1] + state[i] + index2) & 0xff;
      let temp = state[i];
      state[i] = state[index2];
      state[index2] = temp;
      index1 = (index1 + 1) % bkey.length;
    }

    return state;
  }

  private static rc4Base(input: Uint8Array, mKkey: string): Uint8Array {
    let x = 0;
    let y = 0;
    const key = RC4Util.initKey(mKkey);
    const result = new Uint8Array(input.length);

    for (let i = 0; i < input.length; i++) {
      x = (x + 1) & 0xff;
      y = (key[x] + y) & 0xff;
      let temp = key[x];
      key[x] = key[y];
      key[y] = temp;
      const xorIndex = (key[x] + key[y]) & 0xff;
      result[i] = input[i] ^ key[xorIndex];
    }

    return result;
  }

  static decrypt(originResult: string) {
    let re4Result = RC4Util.rc4Base(Base64Util.decodeSync(originResult), RC4Util.RC4_SECRET)
    return new util.TextDecoder('utf-8').decode(re4Result);
  }
}
import { ArrayList } from '@kit.ArkTS';

export interface WebNaviBean {
  class_app_list: WebNaviAppDetail[][];
  class_list: WebNaviClass[];
  hack_list: ArrayList<WebNaviAppDetail>;
  hot_list: WebNaviAppDetail[];
}

export interface WebNaviAppDetail {
  name: string;
  img_url: string;
  url: string;
  content: string;
}

export interface WebNaviClass {
  name: string;
}
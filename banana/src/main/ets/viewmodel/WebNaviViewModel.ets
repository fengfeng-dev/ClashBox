import { WebNaviLabelBean } from '../bean/WebNaviLabelBean';
import { JSON, util } from '@kit.ArkTS';
import { WebNaviBean } from '../bean/WebNaviBean';
import { Context } from '@kit.AbilityKit';

class WebNaviViewModel {
  appClasses: WebNaviLabelBean[] = [
    {
      name: 'AI',
      icon: $r('app.media.ic_class_ai'),
      clickFunc: () => {
      }
    },
    {
      name: '视频',
      icon: $r('app.media.ic_class_video'),
      clickFunc: () => {
      }
    },
    {
      name: '动漫',
      icon: $r('app.media.ic_class_animation'),
      clickFunc: () => {
      }
    },
    {
      name: '成人',
      icon: $r('app.media.ic_class_18'),
      clickFunc: () => {
      }
    },
    {
      name: '新闻',
      icon: $r('app.media.ic_class_news'),
      clickFunc: () => {
      }
    },
    {
      name: '社交',
      icon: $r('app.media.ic_class_social'),
      clickFunc: () => {
      }
    },
    {
      name: '游戏',
      icon: $r('app.media.ic_class_game'),
      clickFunc: () => {
      }
    },
    {
      name: '币圈',
      icon: $r('app.media.ic_class_coin'),
      clickFunc: () => {
      }
    },
    {
      name: '购物',
      icon: $r('app.media.ic_class_shop'),
      clickFunc: () => {
      }
    }
  ];

  getWebNaviInfo(context: Context): WebNaviBean {
    const bytes = context.resourceManager.getRawFileContentSync('web_navi.json')
    const webNaviStr = new util.TextDecoder('utf-8').decode(bytes)
    const webNaviBean = JSON.parse(webNaviStr) as WebNaviBean
    return webNaviBean;
  }
}

export default new WebNaviViewModel();

export interface NaviLabelBean {
  name: string,
  icon: ResourceStr,
  clickFunc: (event: ClickEvent) => void;
}

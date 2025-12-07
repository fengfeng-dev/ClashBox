export interface WebNaviLabelBean {
  name: string,
  icon: ResourceStr,
  clickFunc: (event: ClickEvent) => void;
}

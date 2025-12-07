export interface Config {
  bootstrap: ConfigBootstrap;
  login: ConfigLogin;
  nav: ConfigNav[];
  levelDesc: ConfigLevelDesc;
  holdConnect: boolean;
  online: ConfigOnline;
  banner: ConfigBanner[];
}

export interface ConfigBootstrap {
  width: number;
  height: number;
}

export interface ConfigLogin {
  bgImg: string;
  bgDesc: string;
}

export interface ConfigNav {
  desc: string;
  color: string;
  link: string;
}

export interface ConfigLevelDesc {
  l0: string;
  l1: string;
  l2: string;
  l3: string;
}

export interface ConfigOnlineCallback {}

export interface ConfigOnline {
  enable: boolean;
  callback: ConfigOnlineCallback;
}

export interface ConfigBanner {
  image: ResourceStr;
  url: string;
}
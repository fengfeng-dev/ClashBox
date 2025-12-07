export interface NoticeInfoBean {
	announce: string;
	support: string;
	release: ReleaseBean;
	checkin: CheckinBean;
	email_verify: boolean;
	hide_shop: number[];
	payments: PaymentsBean;
}
export interface ReleaseBean {
	version: number;
	download: string;
	changelog: string;
}
export interface CheckinBean {
	skip_versions: number[];
	duration: number;
	image: string;
	url: string;
}
export interface PaymentsBean {
	alipay: boolean;
	wechat: boolean;
	credit: boolean;
	crypto: boolean;
}
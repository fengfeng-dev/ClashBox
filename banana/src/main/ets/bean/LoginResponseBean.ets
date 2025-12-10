import { DateUtil } from '@pura/harmony-utils';

export interface LoginResponseBean {
	username: string;
	true_name: string;
	traffic: LoginResponseBeanTraffic;
	last_checkin: string;
	reg_date: string;
	balance: string;
	class: number;
	class_expire: string;
	node_speedlimit: number;
	node_connector: number;
	pc_sub: string;
	android_sub: string[];
	defaultProxy: string;
	user_id: number;
	is_qlogin: boolean;
}
export interface LoginResponseBeanTraffic {
	total: number;
	used: number;
}

//判断是否还有流量
export function  isResidualTraffic(loginInfo?:LoginResponseBean): boolean {
	if (loginInfo && loginInfo.traffic) {
		return loginInfo.traffic.total > loginInfo.traffic.used;
	}
	return false;
}

//判断是否还有流量
export function isExpired(loginInfo?:LoginResponseBean): boolean {
	if (loginInfo) {
		const nowTime = DateUtil.getToday()
		const expireTime = DateUtil.getFormatDateStr(loginInfo.class_expire ?? '',);
		const remainTime = DateUtil.compareDays(nowTime, expireTime);
		return remainTime <= 0;
	} else {
		return true;
	}
}

export function isExpiredOrNoTraffic(userInfo?: LoginResponseBean) {
	return isExpired(userInfo) || !isResidualTraffic(userInfo);
}

export function getExpireTimeText(loginInfo?: LoginResponseBean): string {
	if (loginInfo) {
		const nowTime = DateUtil.getToday()
		const expireTime = DateUtil.getFormatDateStr(loginInfo?.class_expire ?? '');
		const remainTime = DateUtil.compareDays(nowTime, expireTime);
		if(remainTime == 1){
			const remainMill = DateUtil.compareDate(nowTime, expireTime) / 1000;
			const hours = Math.floor(remainMill / 3600);
			if (hours > 0) {
				return `${hours}小时`;
			} else {
				const minutes = Math.floor(remainMill / 60);
				return `${minutes}分钟`;
			}
		}else{
			return `${remainTime > 0 ? remainTime + "天" : "已过期"}`
		}
	} else {
		return '0天'
	}
}

export function getTrafficText(userInfo?: LoginResponseBean): string {
	let trafficTxt = "0GB";
	if (userInfo && userInfo.traffic) {
		let resetTraffic = (userInfo.traffic.total - userInfo.traffic.used) / (1024 * 1024.0);
		if (resetTraffic < 1024) {
			trafficTxt = resetTraffic.toFixed(1) + "MB"
		} else {
			resetTraffic = resetTraffic / 1024.0
			if (resetTraffic > 1024) {
				trafficTxt = (resetTraffic / 1024.0).toFixed(1) + 'TB'
			} else {
				trafficTxt = resetTraffic.toFixed(1) + "GB"
			}
		}
	}
	return trafficTxt;
}
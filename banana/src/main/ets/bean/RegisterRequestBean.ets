export interface RegisterRequestBean {
  device_id: string,
  name: string,
  email: string,
  passwd: string,
  repasswd: string,
  code: string,
  emailcode?: string | null,
}
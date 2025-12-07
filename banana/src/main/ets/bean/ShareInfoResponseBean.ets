@Observed
export class ShareInfoResponseBean {
  public ret?: number = 0;
  public msg?: string;
  public code?: ShareInfoResponseBeanCode;
  public invite_url?: string;
  public code_payback?: number = 0;
  public invite_num?: number = 0;
  public paybacks?: ShareInfoResponseBeanPaybacks;
  public paybacks_sum?: number = 0;
  public message?: string;
}

@Observed
export class ShareInfoResponseBeanCode {
  public id?: number = 0;
  public code?: string;
  public user_id?: number = 0;
  public created_at?: string;
  public updated_at?: string ;
}

@Observed
export class ShareInfoResponseBeanPaybacksLinks {
  public url?: string = "";
  public label?: string = "";
  public active?: boolean = false;
}

@Observed
export class ShareInfoResponseBeanPaybacks {
  public current_page?: number = 0;
  public data?: object[] = [];
  public first_page_url?: string = "";
  public from?: string = "";
  public last_page?: number = 0;
  public last_page_url?: string = "";
  public links?: ShareInfoResponseBeanPaybacksLinks[] = [];
  public next_page_url?: string = "";
  public path?: string = "";
  public per_page?: number = 0;
  public prev_page_url?: string = "";
  public to?: string = "";
  public total?: number = 0;
}
/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : 短信配置</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2024年05月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */

import Request from "@/js/Request";

export default {
  load() {
    return Request.get("/sms/config")
  },
  save(params) {
    return Request.post("/sms/config", params)
  },
  test(phone) {
    return Request.get("/sms/config/test", {phone})
  }
}
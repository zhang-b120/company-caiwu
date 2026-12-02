/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年12月05日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import Request from "@/js/Request";

export default {
  list(params) {
    return Request.get("/renewalCode", params)
  },
  generate(params) {
    return Request.get("/renewalCode/generate", params)
  },
  remove(id) {
    return Request.delete("/renewalCode/" + id)
  },
  download(params) {
    return Request.get("/renewalCode/download", params, {
      responseType: 'blob'
    })
  }
}

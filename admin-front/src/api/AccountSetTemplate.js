/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import Request from "@/js/Request";

export default {
  list() {
    return Request.get("/ast")
  },
  items(templateId, type) {
    return Request.get("/ast/items/" + templateId, {type})
  },
  updateEncoding(templateId, encoding) {
    return Request.post("/ast/encoding/" + templateId, encoding)
  },
  import(templateId, params) {
    return Request.post(`/ast/import/` + templateId, params, {'Content-Type': 'multipart/form-data'})
  },
  importData(templateId, params) {
    return Request.post(`/ast/import/data/` + templateId, params, {'Content-Type': 'multipart/form-data'})
  },
  saveItem(form) {
    return Request.post("/ast/items", form)
  },
  deleteItem(templateId, itemId) {
    return Request.delete("/ast/items/" + templateId + "/" + itemId)
  },
  delete(templateId) {
    return Request.delete("/ast/" + templateId)
  },
  save(astForm) {
    return Request.post("/ast", astForm)
  },
  exportData(templateId) {
    return Request.get(`/ast/export/data/` + templateId, null, {
      responseType: 'blob'
    })
  }
}

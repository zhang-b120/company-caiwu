/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年10月13日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */

import Request from "@/js/Request";

export default {
  list() {
    return Request.get("/permissions")
  },
  initRole() {
    return Request.get("/permissions/initRole")
  },
  roleList() {
    return Request.get("/permissions/role")
  },
  save(params) {
    return Request[params.id ? 'post' : 'put']("/permissions", params)
  },
  saveRole(params) {
    return Request[params.id ? 'post' : 'put']("/permissions/role", params)
  },
  delete(permissionsId) {
    return Request.delete("/permissions/" + permissionsId)
  },
  deleteRole(roleId) {
    return Request.delete("/permissions/role/" + roleId)
  }
}

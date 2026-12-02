/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年09月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import Request from "@/js/Request";

export default {
	list() {
		return Request.get("/admin")
	},
	selectData() {
		return Request.get("/admin/select")
	},
	resetPassword(adminId) {
		return Request.put("/admin/reset/password/" + adminId)
	},
	save(params) {
		return Request[params.id ? 'put' : 'post']("/admin", params)
	},
	delete(adminId) {
		return Request.delete("/admin/" + adminId)
	}
}

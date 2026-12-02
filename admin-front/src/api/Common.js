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
import JsonToFormData from "@ajoelp/json-to-formdata";

export default {
	init() {
		return Request.get("/init")
	},
	login(params) {
		return Request.post("/login", JsonToFormData(params))
	},
	logout(params) {
		return Request.get("/logout")
	},
	statistics() {
		return Request.get("/statistics")
	},
	chartNums() {
		return Request.get("/chart/nums")
	},
	config() {
		return Request.get("/config")
	},
	saveConfig(params) {
		return Request.post("/config", params)
	},
	upload(type, params) {
		return Request.post(`/upload/` + type, params, {'Content-Type': 'multipart/form-data'})
	},
	updatePassword(params) {
		return Request.post("/update/password", JsonToFormData(params))
	}
}

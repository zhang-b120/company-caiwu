/**
 * 
 * <p><b>Copyright © 2010-2019开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2019年08月25日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import Request from "@/js/Request";

export const Template = {
	list(accountSetsId, accountingStandards, vatType) {
		return Request.get("/report/template/" + accountSetsId, {accountingStandards, vatType})
	},
	listByKey(accountSetsId, templateKey, templateId) {
		return Request.get("/report/template/" + accountSetsId + "/byKey", {templateKey, templateId})
	},
	load(accountSetsId, id) {
		return Request.get(`/report/template/${accountSetsId}/${id}`)
	},
	delete(accountSetsId, id) {
		return Request.delete(`/report/template/${accountSetsId}/${id}`)
	},
	save(accountSetsId, params = {}) {
		return Request.post(`/report/template/${accountSetsId}`, params)
	},
	update(accountSetsId, params = {}) {
		return Request.put(`/report/template/${accountSetsId}`, params)
	}
}

export const TemplateItems = {
	list(accountSetsId, templateId) {
		return Request.get(`/report/template/${accountSetsId}/items/${templateId}`)
	},
	save(accountSetsId, params = {}) {
		return Request.post(`/report/template/${accountSetsId}/items`, params)
	},
	update(accountSetsId, params = {}) {
		return Request.put(`/report/template/${accountSetsId}/items`, params)
	},
	delete(accountSetsId, id) {
		return Request.delete(`/report/template/${accountSetsId}/items/${id}`)
	},
	formula(accountSetsId, params) {
		return Request.post(`/report/template/${accountSetsId}/items/formula`, params)
	}
}

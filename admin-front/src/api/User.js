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
    list(params) {
        return Request.get("/user", params)
    },
    accountSets(userId) {
        return Request.get("/user/accountSets/" + userId)
    },
    updateEffectiveDate(asId, effectiveDate) {
        return Request.get("/user/update/accountSets/effectiveDate/" + asId, {effectiveDate})
    },
    authAccountSets(userId, params) {
        return Request.post("/user/authAccountSets/" + userId, params)
    },
    save(params) {
        return Request.post("/user", params)
    }
}

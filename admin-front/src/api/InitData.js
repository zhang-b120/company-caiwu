/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年04月04日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import Ajax from "@/js/Request";
import Qs from "qs";


export const VoucherWord = {
  list(accountSetsId) {
    return Ajax.get("/voucher-word", {accountSetsId})
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/voucher-word/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/voucher-word`, params)
  }
}

export const Department = {
  list(accountSetsId) {
    return Ajax.get("/department", {accountSetsId})
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/department/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/department`, params)
  }
}

export const CashFlow = {
  list(accountSetsId) {
    return Ajax.get("/cashFlow", {accountSetsId})
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/cashFlow/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/cashFlow`, params)
  }
}
export const CashierAccount = {
  list(accountSetsId) {
    return Ajax.get("/cashier/account", {accountSetsId})
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/cashier/account/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/cashier/account`, params)
  }
}

export const Currency = {
  list(accountSetsId) {
    return Ajax.get("/currency/" + accountSetsId)
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/currency/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/currency`, params)
  }
}

export const SettlementType = {
  list(accountSetsId) {
    return Ajax.get("/settlement/type/" + accountSetsId)
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/settlement/type/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/settlement/type`, params)
  }
}

export const CashierIoType = {
  list(accountSetsId) {
    return Ajax.get("/cashier/io/" + accountSetsId)
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/cashier/io`, {params: {accountSetsId, id}})
  },
  save(params = {}) {
    return Ajax.post(`/cashier/io`, params)
  },
  templateList(accountSetsId) {
    return Ajax.get("/cashier/io/template", {accountSetsId})
  },
  templateDelete(accountSetsId, id) {
    return Ajax.delete(`/cashier/io/template?` + Qs.stringify({templateId: id, accountSetsId}, {arrayFormat: 'repeat'}))
  },
  templateSave(params = {}) {
    return Ajax.post(`/cashier/io/template`, params)
  }
}

export const AssetsType = {
  list(accountSetsId) {
    return Ajax.get("/assets/type", {accountSetsId})
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/assets/type/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/assets/type`, params)
  }
}

export const InvoiceBusinessType = {
  list(accountSetsId) {
    return Ajax.get("/invoice/business", {accountSetsId})
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/invoice/business/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/invoice/business`, params)
  }
}

export const CheckoutTemplate = {
  list(accountSetsId) {
    return Ajax.get("/checkout/template/" + accountSetsId)
  },
  delete(accountSetsId, id) {
    return Ajax.delete(`/checkout/template/${accountSetsId}/${id}`)
  },
  save(params = {}) {
    return Ajax.post(`/checkout/template`, params)
  }
}

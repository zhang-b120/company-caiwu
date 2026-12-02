import Ajax from "@/js/Request";

export default {
  //工资自定义字段
  field: {
    parentList(accountSetsId) {
      return Ajax.get("/salary/field/parentList?accountSetsId=" + accountSetsId)
    },
    list(accountSetsId, params) {
      return Ajax.get("/salary/field?accountSetsId=" + accountSetsId, params)
    },
    load(accountSetsId, id) {
      return Ajax.get(`/salary/field/${id}?accountSetsId=` + accountSetsId)
    },
    save(accountSetsId, params) {
      return Ajax[params.id ? 'put' : 'post'](`/salary/field?accountSetsId=` + accountSetsId, params)
    },
    delete(accountSetsId, id) {
      return Ajax.delete(`/salary/field/${id}?accountSetsId=` + accountSetsId)
    },
  },
  voucherTemplate: {
    save(accountSetsId, params) {
      return Ajax.post("/salary/voucher/template?accountSetsId=" + accountSetsId, params)
    },
    list(accountSetsId, type) {
      return Ajax.get("/salary/voucher/template?accountSetsId=" + accountSetsId, {type})
    },
    remove(accountSetsId, id) {
      return Ajax.delete("/salary/voucher/template/" + id + "?accountSetsId=" + accountSetsId)
    }
  },
  social: {
    save(accountSetsId, params) {
      return Ajax[params.id ? 'put' : 'post'](`/salary/social?accountSetsId=${accountSetsId}`, params)
    },
    list(accountSetsId) {
      return Ajax.get("/salary/social?accountSetsId=" + accountSetsId)
    },
    delete(accountSetsId, id) {
      return Ajax.delete(`/salary/social/delete/${id}?accountSetsId=` + accountSetsId)
    }
  }
}

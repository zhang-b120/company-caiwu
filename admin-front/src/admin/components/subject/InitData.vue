<template>
  <div class="modal-column !flex-row">
    <Tabs class="w-150px bg-gray3-color" class-name="h-tabs-custom" :datas="tabDatas" v-model="tab"></Tabs>
    <div class="flex-1 overflow-y w-0px h-full flex flex-column">
      <component :is="tab" :accountSetsTemplate="accountSetsTemplate"/>
    </div>
  </div>
</template>

<script>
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
import VoucherWord from "@admin/components/subject/VoucherWord.vue";
import Currency from "@admin/components/subject/Currency.vue";
import CashierIoType from "@admin/components/subject/CashierIoType.vue";
import CashierIoTypeTemplate from "@admin/components/subject/CashierIoTypeTemplate.vue";
import AssetsType from "@admin/components/subject/AssetsType.vue";
import InvoiceBusinessType from "@admin/components/subject/InvoiceBusinessType.vue";
import Department from "@admin/components/subject/Department.vue";
import CashFlow from "@admin/components/subject/CashFlow.vue";
import CashierAccount from "@admin/components/subject/CashierAccount.vue";
import CheckoutTemplate from "@admin/components/subject/CheckoutTemplate.vue";
import SettlementType from "@admin/components/subject/SettlementType.vue";
import Salary from "@admin/components/subject/Salary.vue";

export default {
  name: "InitData",
  props: {
    accountSetsTemplate: Object,
  },
  components: {
    VoucherWord,
    Currency,
    CashierIoType,
    CashierIoTypeTemplate,
    CheckoutTemplate,
    AssetsType,
    InvoiceBusinessType,
    CashFlow,
    Department,
    CashierAccount,
    Salary,
    SettlementType
  },
}
</script>

<script setup>
import {reactive, ref} from "vue";

const tab = ref('VoucherWord')
const tabDatas = reactive({
  VoucherWord: '凭证字',
  Currency: '币别',
  CashierIoType: '资金收支类别',
  CashierAccount: '资金账户',
  CashierIoTypeTemplate: '资金凭证模板',
  AssetsType: '固定资产类别',
  InvoiceBusinessType: '发票凭证模板',
  CheckoutTemplate: '结转模板',
  Department: '部门',
  CashFlow: '现金流',
  SettlementType: '结算方式',
  Salary: '工资',
});
</script>

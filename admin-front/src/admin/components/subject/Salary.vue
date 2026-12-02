<template>
  <Tabs :datas="tabs" class="px-20px bg-white-color" v-model="tab"/>
  <div class="px-16px pb-16px flex-1">
    <component :is="tab" :ast="accountSetsTemplate"/>
  </div>
</template>
<script>
import SocialSecurity from "@admin/components/subject/salary/SocialSecurity.vue";
import SalaryVoucherTemplate from "@admin/components/subject/salary/SalaryVoucherTemplate.vue";
import SalaryField from "@admin/components/subject/salary/SalaryField.vue";

export default {
  name: 'Salary',
  components: {
    SocialSecurity,
    SalaryField,
    SalaryVoucherTemplate
  }
}
</script>
<script setup>

import {reactive, ref, defineProps} from "vue";

defineProps(['accountSetsTemplate'])

const tabs = reactive({
  SocialSecurity: '社保配置',
  SalaryField: '工资表字段配置',
  SalaryVoucherTemplate: '工资凭证模板',
})
const tab = ref('SocialSecurity')
</script>
<style scoped lang="less">

</style>

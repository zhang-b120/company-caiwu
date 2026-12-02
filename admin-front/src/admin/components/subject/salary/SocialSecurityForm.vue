<template>
  <div class="modal-column">
    <div class="p-16px flex-1">
      <Form ref="form" :model="formData" :labelWidth="100" :rules="{}">
        <FormItem label="缴纳项目" prop="name" required>
          <Input type="text" v-model="formData.name"/>
        </FormItem>
        <FormItem label="缴存基数" prop="depositBase" required>
          <NumberInput v-model="formData.depositBase" :min="0"/>
        </FormItem>
        <FormItem label="公司比例" prop="companyRatio" required>
          <div class="h-input-group">
            <NumberInput v-model.number="formData.companyRatio" :min="0" :max="100"/>
            <span class="h-input-addon">%，应缴</span>
            <NumberInput v-model.number="formData.companyNum" :min="0"/>
            <div class="h-input-addon">元</div>
          </div>
        </FormItem>
        <FormItem label="个人比例" prop="personRatio" required>
          <div class="h-input-group">
            <NumberInput v-model.number="formData.personRatio" :min="0" :max="100"/>
            <span class="h-input-addon">%，应缴</span>
            <NumberInput v-model.number="formData.personNum" :min="0"/>
            <div class="h-input-addon">元</div>
          </div>
          <div></div>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn justify-between">
      <vxe-button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</vxe-button>
      <vxe-button :loading="loading" @click="onSave" status="primary" icon="fa fa-save">保 存</vxe-button>
    </div>
  </div>
</template>
<script>
export default {
  name: "SocialSecurityForm",
}
</script>
<script setup>
import {defineEmits, defineProps, reactive, toRefs, ref, watch} from "vue";
import {CopyObj} from "@js/utils";
import {message} from "heyui.ext";
import Salary from "@api/Salary";
import {divide, multiply} from "xe-utils";

const emit = defineEmits(['close', 'success'])
const props = defineProps(['entity', 'ast'])

const {entity} = toRefs(props)
const form = ref(null);
const loading = ref(false);
const disabled = ref(false);

const formData = reactive({
  id: null,
  name: null,
  companyRatio: 0,
  depositBase: 0,
  companyNum: 0,
  personRatio: 0,
  personNum: 0,
})

watch(() => formData.depositBase, (value) => {
  formData.companyNum = multiply(value, divide(formData.companyRatio, 100))
  formData.personNum = multiply(value, divide(formData.personRatio, 100))
})

watch(() => formData.companyRatio, (value) => {
  formData.companyNum = multiply(formData.depositBase, divide(value, 100))
})

watch(() => formData.personRatio, (value) => {
  formData.personNum = multiply(formData.depositBase, divide(value, 100))
})

watch(() => formData.personNum, (value) => {
  formData.personRatio = multiply(100, divide(value, formData.depositBase))
})

watch(() => formData.companyNum, (value) => {
  formData.companyRatio = multiply(100, divide(value, formData.depositBase))
})

const onSave = () => {
  const validResult = form.value.valid();
  if (validResult.result) {
    loading.value = true;
    Salary.social.save(props.ast.id, formData).then(() => {
      message("保存成功~")
      emit('success')
    }).finally(() => loading.value = false)
  }
}

CopyObj(formData, entity.value);
</script>

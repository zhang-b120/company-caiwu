<template>
  <div class="modal-column">
    <div class="flex-1 m-16px">
      <Form ref="formEl" :model="formData" :rules="{}" mode="block">
        <FormItem label="会计准则" required prop="accountStandard">
          <Select v-model="formData.accountStandard" dict="accountStandard"/>
        </FormItem>
        <FormItem label="增值税种类" required prop="vatType">
          <Select v-model="formData.vatType" dict="vatType"/>
        </FormItem>
        <FormItem label="模板名称" prop="title" required>
          <Input v-model="formData.title" required/>
        </FormItem>
        <FormItem label="科目编码规则" prop="encoding">
          <div class="h-input-group">
            <Select :datas="firstCoding" v-model="encoding[0]" :deletable="false"/>
            <span class="h-input-addon">-</span>
            <Select :datas="[2,3,4]" v-model="encoding[1]" :deletable="false"/>
            <span class="h-input-addon">-</span>
            <Select :datas="[2,3,4]" v-model="encoding[2]" :deletable="false"/>
            <span class="h-input-addon">-</span>
            <Select :datas="[2,3,4]" v-model="encoding[3]"/>
          </div>
        </FormItem>
        <FormItem label="科目类别" prop="subjectCategory" required>
          <Checkbox dict="subjectType" v-model="formData.subjectCategory"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <vxe-button :loading="loading" icon="fa fa-close" @click="$emit('close')">关闭</vxe-button>
      <vxe-button v-if="formData.id" :loading="loading" status="danger" icon="fa fa-trash" @click="doTrash">删除</vxe-button>
      <vxe-button :loading="loading" icon="fa fa-check" @click="doSave" status="primary">确认</vxe-button>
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
 * <li>Creation    : 2023年02月21日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "AstForm"
}
</script>


<script setup>
import {reactive, ref, defineEmits, defineProps, watch} from "vue";
import Ast from "@/api/AccountSetTemplate";
import {message, dictMapping, confirm} from "heyui.ext";
import {CopyObj} from "@/js/utils";

const emits = defineEmits(['success']);
const props = defineProps(['entity']);
const formEl = ref(null)
const loading = ref(false)
const firstCoding = ref([4])
const encoding = ref([4, 2, 2, 2])

const formData = reactive({
  id: null,
  title: null,
  vatType: null,
  isAccrual: false,
  accountStandard: null,
  encoding: [4, 2, 2, 2],
  subjectCategory: []
})

watch(() => [formData.accountStandard, formData.vatType], (val) => {
  const title = [dictMapping(val[0], 'accountStandard'), dictMapping(val[1], 'vatType')]
  formData.title = title.join(" - ");
  if (formData.accountStandard === 'FARMER') {
    firstCoding.value = [3]
    formData.encoding = [3, 2, 2, 2]
    encoding.value = formData.encoding;
  }
})
const doSave = () => {
  const validResult = formEl.value.valid();
  if (validResult.result) {
    loading.value = true;
    formData.encoding = encoding.value.filter(val => !!val);
    Ast.save(formData).then(() => {
      message("保存成功~")
      emits('success')
    }).finally(() => loading.value = false)
  }
}

const doTrash = () => {
  confirm({
    content: `确认删除模板：${props.entity.title}?`,
    async: true,
    onConfirm: (resolve) => {
      Ast.delete(props.entity.id).then(() => {
        resolve(true)
        emits('success')
      }).catch(() => resolve(false));
    }
  })
}

CopyObj(formData, props.entity);
if (formData.encoding) {
  encoding.value = formData.encoding;
}
</script>

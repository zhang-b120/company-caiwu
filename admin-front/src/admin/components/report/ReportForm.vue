<template>
  <div class="modal-column">
    <div class="flex-1 p-16px">
      <Form ref="form" mode="block" :model="formData" :rules="{}">
        <div class="inline-form-item">
          <FormItem label="报表名称" propr="name" required>
            <Input v-model.trim="formData.name"/>
          </FormItem>
          <FormItem label="报表标识" propr="templateKey" required>
            <Input v-model.trim="formData.templateKey" placeholder="请输入名称缩写英文字母，不和其他报表重复"/>
          </FormItem>
          <FormItem label="报表维度" propr="dimensions" required>
            <Checkbox :datas="{TERM: '期间', QUARTER: '季度'}" v-model="formData.dimensions"/>
          </FormItem>
        </div>
        <FormItem label="报表列" propr="reportCols" required>
          <div>
            <div class="h-input-group mb-8px" v-for="(col,idx) in formData.reportCols">
							<span class="px-8px">
								<i class="fa fa-caret-up mr-16px text-hover" @click="upGo(idx)"></i>
								<i class="fa fa-caret-down text-hover" @click="downGo(idx)"></i>
							</span>
              <span class="h-input-addon">列名</span>
              <Input v-model="col.title"/>
              <span class="h-input-addon">取数时间</span>
              <Select :datas="dateLines" :deletable="false" v-model="col.dateLine"/>
              <span class="h-input-addon">
								<i class="fa fa-plus-circle text-hover green-color mr-16px" @click="newCol(idx)"></i>
								<i class="fa fa-trash text-hover red-color" @click="delCol(idx)"></i>
							</span>
            </div>
          </div>
        </FormItem>
        <div class="inline-form-item">
          <FormItem label="显示排序" propr="pos">
            <NumberInput v-model="formData.pos"/>
          </FormItem>
        </div>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button :loading="loading" @click="$emit('close')">取消</Button>
      <Button color="primary" :loading="loading" @click="save">保存</Button>
    </div>
  </div>
</template>

<script>
/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年11月26日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "ReportForm"
}
</script>

<script setup>

import {reactive, ref} from "vue";
import {CopyObj} from "@/js/utils";
import {Template} from "@/api/Report";

const props = defineProps(['entity', 'accountSetsTemplate']);
const emits = defineEmits(['success', 'close']);
const form = ref(null);
const dateLines = ref(['本期', '本年', '年初']);

const formData = reactive({
  id: null,
  name: null,
  templateKey: null,
  accountStandard: props.accountSetsTemplate.accountStandard,
  vatType: props.accountSetsTemplate.vatType,
  pos: 1,
  isDefault: false,
  reportCols: [],
  dimensions: [],
})

CopyObj(formData, props.entity)

if (!props.entity) {
  formData.reportCols.push({
    title: null,
    dateLine: '本期',
  })
}

const loading = ref(false);

const save = () => {
  let validResult = form.value.valid();
  if (validResult.result) {
    loading.value = true;
    Template[formData.id ? 'update' : 'save'](props.accountSetsTemplate.id, formData).then(() => {
      emits("success");
    }).finally(() => {
      loading.value = false;
    });
  }
}

const upGo = (index) => {
  if (index !== 0) {
    formData.reportCols[index] = formData.reportCols.splice(index - 1, 1, formData.reportCols[index])[0];
  } else {
    formData.reportCols.push(formData.reportCols.shift());
  }
}

const downGo = (index) => {
  if (index !== formData.reportCols.length - 1) {
    formData.reportCols[index] = formData.reportCols.splice(index + 1, 1, formData.reportCols[index])[0];
  } else {
    formData.reportCols.unshift(formData.reportCols.splice(index, 1)[0]);
  }
}

const newCol = (idx) => {
  formData.reportCols.splice(idx + 1, 0, {
    title: null,
    dateLine: '本期',
  });
}
const delCol = (idx) => {
  if (formData.reportCols.length > 1) {
    formData.reportCols.splice(idx, 1)
  }
}
</script>

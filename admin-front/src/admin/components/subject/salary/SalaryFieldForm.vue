<template>
  <div class="modal-column">
    <div class="flex-1 overflow-y m-16px">
      <Codemirror :extensions="extensions" :style="{ height: '250px' }" language="java" v-model="formula" placeholder="请输入计算公式"></Codemirror>
      <div class="mt-8px">
        <template v-if="fieldList.length">
          <div class="my-8px">可选自定义字段：<span class="text-12px">(点击名称快速复制)</span></div>
          <div>
            <span v-for="items in fieldList" @click="copy(items.fieldName)" class="h-tag text-hover mb-8px">{{ items.fieldName }}</span>
          </div>
          <div class="mt-16px">
            <template v-for="s in socialList">
              <span @click="copy('个人' + s.name)" class="h-tag text-hover mb-8px">{{ '个人' + s.name }}</span>
              <span @click="copy('企业' + s.name)" class="h-tag text-hover mb-8px">{{ '企业' + s.name }}</span>
            </template>
          </div>
        </template>
      </div>
    </div>
    <div class="modal-column-btn !justify-between">
      <vxe-button @click="$emit('close')">取消</vxe-button>
      <div>
        <vxe-button status="primary" @click="submit">确定</vxe-button>
      </div>
    </div>
  </div>
</template>
<script setup>
import {defineEmits, defineProps, ref} from "vue";
import {clipboard} from "heyui.ext";
import {java} from '@codemirror/lang-java'
import {Codemirror} from 'vue-codemirror';
import Salary from "@api/Salary";

const emit = defineEmits(['close', 'success'])
const props = defineProps(['entity', 'fieldList', 'ast'])

const formula = ref(props.entity.formula);
const extensions = ref([java()]);
const socialList = ref([])

Salary.social.list(props.ast.id).then(({data}) => {
  socialList.value = data;
})

const submit = () => {
  emit('success', formula.value)
}

const copy = (field) => {
  clipboard({
    text: field
  });
}
</script>

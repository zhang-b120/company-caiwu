<template>
  <div class="modal-column">
    <div class="p-16px flex-1 overflow-y">
      <Form ref="formRef" mode="block" :model="form" :rules="{}">
        <FormItem label="名称" required prop="name">
          <Input v-model="form.name"/>
        </FormItem>
        <div class="inline-form-item">
          <FormItem label="标识" required prop="identify">
            <Input v-model="form.identify"/>
          </FormItem>
          <FormItem label="权限码">
            <Input :value="(parent?parent.key+'-':'')+(form.identify||'')" readonly/>
          </FormItem>
        </div>
        <FormItem label="显示位置" required prop="pos">
          <Input v-model="form.pos"/>
        </FormItem>
        <FormItem label="前置权限" prop="relate">
          <Select filterable :datas="dataList" keyName="id" multiple titleName="fullName" v-model="form.relate"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn justify-between">
      <Button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</Button>
      <Button :loading="loading" @click="onSave" color="primary" icon="fa fa-save">保 存</Button>
    </div>
  </div>
</template>

<script setup>
import {reactive, ref} from "vue";
import Permissions from "@api/Permissions";
import {CopyObj} from "@js/utils";

const props = defineProps(['root', 'entity', 'parent', 'dataList']);
const emits = defineEmits(['close', 'success']);

const loading = ref(false)
const formRef = ref(null)

const form = reactive({
  id: null,
  level: 1,
  pos: 1,
  name: null,
  fullName: null,
  identify: null,
  parentId: null,
  key: null,
  relate: [],
})

if (props.parent) {
  form.parentId = props.parent.id;
  form.level = props.parent.level + 1;
}

const onSave = () => {
  const validResult = formRef.value.valid();
  if (validResult.result) {
    loading.value = true;
    Permissions.save(form).then(() => {
      emits('success');
    }).finally(() => loading.value = false)
  }
}

CopyObj(form, props.entity);
</script>

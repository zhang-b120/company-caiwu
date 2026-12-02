<template>
  <div class="modal-column">
    <div class="p-16px flex-1">
      <Form ref="form" mode="block" :model="formData" :rules="{mobile:['telephone']}">
        <FormItem label="姓名" prop="name" required>
          <Input type="text" v-model="formData.name"/>
        </FormItem>
        <FormItem label="手机号" prop="telephone" required>
          <Input type="text" v-model="formData.telephone"/>
        </FormItem>
      </Form>
      <div class="text-center text-13px red-color">用户默认登录密码为手机号后6位</div>
    </div>
    <div class="modal-column-btn" :class="{'!justify-between':!!formData.id && (entity&&!entity.master)}">
      <div>
        <Poptip content="确认删除?" @confirm="onTrash" v-if="formData.id && (entity&&!entity.master)">
          <Button :loading="loading" color="red" icon="fa fa-trash">删 除</Button>
        </Poptip>
      </div>
      <div>
        <Button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</Button>
        <Button :loading="loading" @click="onSave" color="primary" icon="fa fa-save">保 存</Button>
      </div>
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
 * <li>Creation    : 2022年09月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "AdminForm"
}
</script>

<script setup>
import {reactive, ref, defineEmits, defineProps, toRefs} from "vue";
import Admin from "@/api/Admin";
import {message} from "heyui.ext";
import {CopyObj} from "@/js/utils";

const emit = defineEmits(['close', 'success'])
const props = defineProps(['entity'])

const {entity} = toRefs(props)
const loading = ref(false);
const form = ref(null);

const formData = reactive({
  id: null,
  name: null,
  telephone: null,
})

const onSave = () => {
  const validResult = form.value.valid();
  if (validResult.result) {
    loading.value = true;
    Admin.save(formData).then(() => {
      message("保存成功~")
      emit('success')
    }).finally(() => loading.value = false)
  }
}

const onTrash = () => {
  loading.value = true;
  Admin.delete(entity.value.id).then(() => {
    message("删除成功~")
    emit('success')
  }).finally(() => loading.value = false)
}

CopyObj(formData, entity.value);
</script>

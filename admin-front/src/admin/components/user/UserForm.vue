<template>
  <div class="modal-column">
    <div class="p-16px flex-1">
      <Form ref="form" mode="block" :model="formData" :rules="{mobile:['mobile']}">
        <FormItem label="姓名" prop="realName" required>
          <Input type="text" v-model="formData.realName"/>
        </FormItem>
        <FormItem label="手机号" prop="mobile" required>
          <Input type="text" v-model="formData.mobile"/>
        </FormItem>
        <FormItem label="授权账套数" prop="accountSetsNum" required>
          <Input type="text" v-model="formData.accountSetsNum"/>
        </FormItem>
        <FormItem label="授权用户数" prop="userNum" required>
          <Input type="text" v-model="formData.userNum"/>
        </FormItem>
      </Form>
      <div class="text-center text-13px red-color">登录账号为手机号，默认登录密码为手机号后6位</div>
    </div>
    <div class="modal-column-btn justify-between">
      <Button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</Button>
      <Button :loading="loading" @click="onSave" color="primary" icon="fa fa-save">保 存</Button>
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
  name: "UserForm"
}
</script>

<script setup>
import {reactive, ref, defineEmits, defineProps, toRefs} from "vue";
import {message} from "heyui.ext";
import {CopyObj} from "@/js/utils";
import User from "@/api/User";

const emit = defineEmits(['close', 'success'])
const props = defineProps(['entity'])

const {entity} = toRefs(props)
const loading = ref(false);
const form = ref(null);

const formData = reactive({
  id: null,
  realName: null,
  mobile: null,
  accountSetsNum: 2,
  userNum: 2,
})

const onSave = () => {
  const validResult = form.value.valid();
  if (validResult.result) {
    loading.value = true;
    User.save(formData).then(() => {
      message("保存成功~")
      emit('success')
    }).finally(() => loading.value = false)
  }
}

CopyObj(formData, entity.value);
</script>

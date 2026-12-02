<template>
  <div class="modal-column">
    <div class="p-26px">
      <Form ref="form" mode="block" :model="form" :rules="{}">
        <FormItem label="原密码" required prop="oldPassword">
          <Input type="password" v-model.trim="form.oldPassword"/>
        </FormItem>
        <FormItem label="新密码" required prop="password">
          <Input type="password" v-model.trim="form.password" placeholder="密码长度不小于6位"/>
        </FormItem>
        <FormItem label="确认密码" required prop="newPassword">
          <Input type="password" v-model.trim="form.newPassword"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <vxe-button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</vxe-button>
      <vxe-button status="primary" :loading="loading" @click="onSave" color="primary" icon="fa fa-save">保 存</vxe-button>
    </div>
  </div>
</template>

<script>
import Common from "@/api/Common";
import {message} from "heyui.ext";

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年07月25日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "UpdatePassword",
  data() {
    return {
      loading: false,
      form: {
        oldPassword: "",
        password: "",
        newPassword: "",
      }
    }
  },
  methods: {
    onSave() {
      const validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        Common.updatePassword(this.form).then(() => {
          message.success("密码修改成功~")
          this.$emit('success');
        }).finally(() => this.loading = false)
      }
    }
  },
}
</script>

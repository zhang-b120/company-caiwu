<template>
  <div class="modal-column">
    <div class="flex-1 px-26px">
      <Form ref="form" mode="block" :model="data">
        <FormItem label="可创建账套" prop="">
          <div class="h-input-group">
            <NumberInput type="text" v-model.number="data.accountSetsNum" :min="1"/>
            <span class="h-input-addon">套</span>
          </div>
        </FormItem>
        <FormItem label="可关联用户" prop="">
          <div class="h-input-group">
            <NumberInput type="text" v-model.number="data.userNum" :min="1"/>
            <span class="h-input-addon">个</span>
          </div>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button :loading="loading" @click="$emit('close')">取消</Button>
      <Button color="primary" :loading="loading" @click="submit">提交</Button>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import User from "@/api/User";
import {message} from "heyui.ext";

export default {
  name: "AuthUserAccountSets",
  props: {
    user: Object
  },
  data() {
    return {
      loading: false,
      format: 'YYYY-MM-DD',
      data: {
        accountSetsNum: 1,
        userNum: 2,
      }
    }
  },
  methods: {
    submit() {
      this.loading = true;
      User.authAccountSets(this.user.id, this.data).then(({data}) => {
        message("保存成功~")
        this.$emit('success')
      }).finally(() => this.loading = false)
    }
  },
  created() {
    this.data.accountSetsNum = this.user.accountSetsNum;
    this.data.userNum = this.user.userNum;
  }
}
</script>

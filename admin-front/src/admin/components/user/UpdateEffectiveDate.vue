<template>
  <div class="modal-column">
    <div class="p-16px flex-1">
      <Form mode="block">
        <FormItem label="有效日期">
          <DatePicker v-model="effectiveDate" :clearable="false"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</Button>
      <Button :loading="loading" @click="onSave" color="primary" icon="fa fa-save">设 置</Button>
    </div>
  </div>
</template>

<script>
import User from "@/api/User";
import {message} from "heyui.ext";

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年07月26日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "UpdateEffectiveDate",
  props: {
    accountSets: Object,
  },
  data() {
    return {
      loading: false,
      effectiveDate: null,
    }
  },
  methods: {
    onSave() {
      this.loading = true;
      User.updateEffectiveDate(this.accountSets.id, this.effectiveDate).then(() => {
        message("设置成功~");
        this.$emit('success')
      }).finally(() => this.loading = false)
    }
  },
  created() {
    this.effectiveDate = this.accountSets.effectiveDate;
  },
}
</script>

<style scoped>

</style>

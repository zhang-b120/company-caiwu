<template>
  <div class="modal-column">
    <div class="flex-1 p-20px">
      <Form ref="form" :model="form" :rules="{}" mode="block">
        <FormItem label="编码" prop="code" required>
          <Input type="text" v-model="form.code"/>
        </FormItem>
        <FormItem label="类别" prop="category">
          <Select :datas="['经营活动产生的现金流量','投资活动产生的现金流量','筹资活动产生的现金流量']" v-model="form.category"/>
        </FormItem>
        <FormItem label="名称" prop="name" required>
          <Input type="text" v-model.trim="form.name"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button @click="$emit('close')">取消</Button>
      <Button color="primary" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</Button>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月26日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {CashFlow} from "@/api/InitData";
import {CopyObj} from "@/js/utils";

export default {
  name: "CashFlowForm",
  props: {
    type: String,
    nextCode: String,
    entity: Object,
    accountSetsTemplate: Object,
  },
  data() {
    return {
      loading: false,
      form: {
        id: null,
        code: null,
        category: null,
        name: null,
        accountSetsId: this.accountSetsTemplate.id
      }
    }
  },
  methods: {
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        CashFlow.save(this.form).then(() => {
          this.$emit('success');
        }).finally(() => {
          this.loading = false;
        })
      }
    }
  },
  created() {
    CopyObj(this.form, this.entity);
    if (!this.entity) {
      this.form.code = this.nextCode;
    }
  }
}
</script>

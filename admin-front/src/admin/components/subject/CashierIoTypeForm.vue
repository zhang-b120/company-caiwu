<template>
  <div class="modal-column">
    <div class="flex-1 p-20px">
      <Form ref="form" :model="form" :rules="{}" mode="block">
        <FormItem label="类别" prop="type" required>
          <Radio :datas="{'收':'收入','支':'支出'}" v-model="form.type"/>
        </FormItem>
        <FormItem label="编码" prop="code" required>
          <Input type="text" v-model="form.code"/>
        </FormItem>
        <FormItem label="名称" prop="name" required>
          <Input type="text" v-model="form.name"/>
        </FormItem>
        <FormItem label="智能匹配摘要关键字" prop="matchWords">
          <Textarea v-model="form.matchWords"/>
          <div class="text-gray-500 pt-5px text-13px" style="line-height: 1.3">
            1.当日记账的摘要中有对应关键字时，可以自动匹配带出收支类别 <br>
            2.不同关键字之间用逗号隔开
          </div>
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
import {CashierIoType} from "@/api/InitData";
import {CopyObj} from "@/js/utils";
import {isArray} from "xe-utils";

export default {
  name: "CashierIoTypeForm",
  props: {
    entity: Object,
    accountSetsId: String,
    tab: String,
  },
  data() {
    return {
      loading: false,
      form: {
        id: null,
        code: null,
        name: null,
        matchWords: [],
        accountSetsId: this.accountSetsId,
        type: null,
      },
    }
  },
  methods: {
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        if (!isArray(this.form.matchWords)) {
          this.form.matchWords = this.form.matchWords.split(",");
        }
        CashierIoType.save(this.form).then(() => {
          this.$emit('success');
        }).finally(() => {
          this.loading = false;
        })
      }
    }
  },
  created() {
    this.form.type = this.tab;
    CopyObj(this.form, this.entity);
    if (!this.entity) {
      this.form.code = this.nextCode;
    }
  }
}
</script>

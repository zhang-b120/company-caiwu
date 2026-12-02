<template>
  <div class="modal-column">
    <div class="flex-1 p-16px">
      <Form ref="form" mode="twocolumn" :labelWidth="150" :model="form" :rules="validationRules">
        <FormItem label="科目编码" prop="code" required>
          <div class="h-input-group" v-if="!form.id && parent">
            <span class="h-input-addon bg-white-color" style="padding-right: 0;border-right: none;line-height: 32px;;color: #001529;">{{ parent.code }}</span>
            <Input style="padding-left: 0;border-left: none;" type="text" v-model="form.code" :maxlength="len" :placeholder="'请输入'+len+'位长度的编码'"/>
          </div>
          <Input v-else-if="!form.id && !parent" type="text" v-model="form.code" :maxlength="len" :placeholder="'请输入'+len+'位长度的编码'"/>
          <Input v-else type="text" v-model="form.code" disabled/>
        </FormItem>
        <FormItem label="科目名称" prop="name" required>
          <Input type="text" v-model="form.name"/>
        </FormItem>
        <FormItem label="上级科目">
          <Input type="text" :value="parent?parent.name:''" disabled/>
        </FormItem>
        <FormItem label="余额方向" required>
          <Radio v-model="form.balanceDirection" :datas="['借','贷']"/>
        </FormItem>
        <FormItem label="现金及现金等价物">
          <Checkbox v-model="form.cash" :disabled="!!parent"/>
        </FormItem>
        <FormItem label="状态">
          <Radio v-model="form.status" dict="statusRadios"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button @click="$emit('close')" :loading="loading">取消</Button>
      <Button color="green" @click="submit" :loading="loading">保 存</Button>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月23日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {padStart} from "xe-utils";
import SubjectTemplate from "@/api/AccountSetTemplate";

export default {
  name: "SubjectForm",
  props: {
    type: String,
    maxCode: String,
    encoding: Array,
    subject: Object,
    parent: Object,
    template: Object,
  },
  data() {
    return {
      loading: false,
      lastCode: null,
      form: {
        "id": null,
        "parentId": null,
        "code": null,
        "name": null,
        "accountSetsId": this.template.id,
        "mnemonicCode": null,
        "balanceDirection": "借",
        "cash": false,
        "level": 1,
        "type": this.type,
        "status": true
      },
      validationRules: {
        rules: {
          code: {
            valid: (prop) => {
              if (!this.form.id && (!prop || prop.length !== Number(this.len))) {
                return '长度必须是' + this.len + "位";
              }
              return true;
            }
          }
        }
      },
      len: 2
    }
  },
  methods: {
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        let newForm = Object.assign({}, this.form);
        if (this.parent && !this.form.id) {
          newForm.code = this.parent.code + newForm.code;
        }
        SubjectTemplate.saveItem(newForm).then(() => {
          this.$emit('success', newForm.code)
        }).finally(() => this.loading = false);
      }
    }
  },
  created() {
    this.len = this.encoding[0];
    this.lastCode = this.maxCode ? String(Number(this.maxCode) + 1) : null;
    const reg = new RegExp(this.encoding.map(val => '(\\d{' + val + '})?').join(""))

    if (this.parent) {
      this.len = this.encoding[this.parent.level];
      if (this.parent.children.length) {
        this.lastCode = reg.exec(String(Number(this.parent.children[this.parent.children.length - 1].code) + 1))[this.parent.level + 1];
      } else {
        this.lastCode = padStart("1", this.len, "0");
      }

      this.form.parentId = this.parent.id;
      this.form.cash = this.parent.cash;
      this.form.level = this.parent.level + 1;
      this.form.balanceDirection = this.parent.balanceDirection;
    }

    if (this.subject) {
      Object.keys(this.form).forEach(key => {
        this.form[key] = this.subject[key];
      })
    } else {
      this.form.code = this.lastCode;
    }
  }
}
</script>

<template>
  <div class="modal-column">
    <div class="flex-1 p-20px" style="overflow-y: auto">
      <Form ref="form" :model="form" :rules="{}" mode="block">
        <div class="inline-form-item">
          <FormItem label="名称" prop="title" required>
            <Input type="text" v-model="form.title"/>
          </FormItem>
          <FormItem label="凭证字" prop="voucherWordId" required>
            <Select :datas="voucherWordList" keyName="id" titleName="word" v-model="form.voucherWordId" :deletable="false"/>
          </FormItem>
        </div>
        <FormItem label="凭证项">
          <vxe-table ref="itemsTable" :data="form.items" border highlight-current-row @current-change="onCurrentChange">
            <vxe-column width="80" align="center">
              <template #default="{row,rowIndex}">
                <span @click="pushItem(row)" class="fa fa-plus mr-16px text-hover"/>
                <span @click="popItem(row)" class="fa fa-minus red-color text-hover"/>
              </template>
            </vxe-column>
            <vxe-column field="summary" title="摘要">
              <template #default="{row}">
                <vxe-input v-model="row.summary"/>
              </template>
            </vxe-column>
            <vxe-column field="subjectId" title="科目">
              <template #default="{row}">
                <vxe-select v-model="row.subjectId" :options="subjectList" filterable transfer/>
              </template>
            </vxe-column>
            <vxe-column width="100" field="valueType" title="取值">
              <template #default="{row}">
                <vxe-select v-model="row.valueType" :options="[{label:'按公式取值',value:'按公式取值'},{label:'自动平衡',value:'自动平衡'}]" transfer/>
              </template>
            </vxe-column>
            <vxe-column width="100" field="eqRate" title="平衡比率(%)">
              <template #default="{row}">
                <vxe-input :disabled="row.valueType==='按公式取值'" type="float" v-model.number="row.eqRate" max="100" min="0"/>
              </template>
            </vxe-column>
            <vxe-column width="100" field="balanceDirection" title="方向">
              <template #default="{row}">
                <vxe-select v-model="row.balanceDirection" :options="[{label:'借',value:'借'},{label:'贷',value:'贷'}]" transfer/>
              </template>
            </vxe-column>
          </vxe-table>
        </FormItem>
        <FormItem v-if="currentRow && currentRow.valueType==='按公式取值'">
          <template #label>
            按公式取值 <i class="fa fa-plus-circle primary-color text-hover" @click="pushRule()"></i>
          </template>
          <vxe-table ref="rulesTable" :data="currentRow.rules" border>
            <vxe-column width="80" align="center">
              <template #default="{row,rowIndex}">
                <span @click="pushRuleItem(row)" class="fa fa-plus mr-16px text-hover"/>
                <span @click="popRuleItem(row,rowIndex)" class="fa fa-minus red-color text-hover"/>
              </template>
            </vxe-column>
            <vxe-column field="subjectId" title="科目">
              <template #default="{row}">
                <vxe-select v-model="row.subjectId" :options="subjectList" filterable transfer/>
              </template>
            </vxe-column>
            <vxe-column width="100" field="operator" title="运算符">
              <template #default="{row}">
                <vxe-select v-model="row.operator" :options="[{label:'+',value:'+'},{label:'-',value:'-'}]" transfer/>
              </template>
            </vxe-column>
            <vxe-column width="100" field="valueType" title="取数规则">
              <template #default="{row}">
                <vxe-select v-model="row.valueType" :options="[{label:'余额',value:'余额'}]" transfer/>
              </template>
            </vxe-column>
            <vxe-column width="100" field="rate" title="取值比率(%)">
              <template #default="{row}">
                <vxe-input type="float" v-model.number="row.rate" max="100" min="0"/>
              </template>
            </vxe-column>
          </vxe-table>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <vxe-button @click="$emit('close')">取消</vxe-button>
      <vxe-button status="primary" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</vxe-button>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年4月19日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {CheckoutTemplate} from "@/api/InitData";
import {CopyObj} from "@/js/utils";
import {message} from "heyui.ext";

export default {
  name: "CheckoutTemplateForm",
  props: {
    entity: Object,
    subjectList: Array,
    voucherWordList: Array,
    accountSetsId: String,
  },
  data() {
    return {
      loading: false,
      currentRow: null,
      form: {
        id: null,
        title: null,
        voucherWordId: null,
        accountSetsId: this.accountSetsId,
        items: [
          {subjectId: null, balanceDirection: '借', valueType: "按公式取值", summary: "", eqRate: null, rules: []},
          {subjectId: null, balanceDirection: '贷', valueType: "按公式取值", summary: "", eqRate: null, rules: []},
        ],
      }
    }
  },
  methods: {
    pushItem(row) {
      this.$refs.itemsTable.insertAt({subjectId: null, balanceDirection: '贷', valueType: "按公式取值", summary: "", eqRate: null, rules: []}, row);
    },
    popItem(row) {
      let {fullData} = this.$refs.itemsTable.getTableData();
      if (fullData.length > 2) {
        this.$refs.itemsTable.remove(row);
      }
    },
    pushRuleItem(row) {
      this.pushRule(row);
    },
    popRuleItem(row, rowIndex) {
      this.$refs.rulesTable.remove(row);
      this.currentRow.rules.splice(rowIndex, 1);
    },
    pushRule(row = -1) {
      this.currentRow.rules.push({subjectId: null, operator: '+', valueType: "余额", rate: 100});
      this.$refs.rulesTable.insertAt({subjectId: null, operator: '+', valueType: "余额", rate: 100}, row);
    },
    submit() {
      let validResult = this.$refs.form.valid();
      let {fullData} = this.$refs.itemsTable.getTableData();
      if (validResult.result && fullData.every(val => !!val.subjectId)) {
        let filter = fullData.filter(val => val.valueType === '自动平衡');
        if (filter.length > 0) {
          if (filter.reduce((total, item) => total + (item.eqRate || 0), 0) !== 100) {
            message.error("各项自动平衡合计必须为100%~");
            return
          }
        }
        this.loading = true;
        CheckoutTemplate.save(Object.assign(this.form, {items: fullData})).then(() => {
          this.$emit('success');
        }).finally(() => {
          this.loading = false;
        })
      }
    },
    onCurrentChange({newValue}) {
      this.currentRow = newValue;
    }
  },
  created() {
    this.form.voucherWordId = this.voucherWordList[0].id;
    CopyObj(this.form, this.entity);
  }
}
</script>

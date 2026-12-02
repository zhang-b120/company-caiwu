<template>
  <div class="modal-column">
    <div class="flex-1 p-20px" style="overflow-y: auto">
      <Form ref="form" :model="form" :rules="{}" mode="block">
        <div class="inline-form-item">
          <FormItem label="模板类型" prop="invoiceType" required>
            <Radio :datas="{'OUT':'销售模板','IN':'采购模板'}" v-model="form.invoiceType"/>
          </FormItem>
          <FormItem label="名称" prop="title" required>
            <Input type="text" v-model="form.title"/>
          </FormItem>
          <FormItem label="凭证字" prop="voucherWord" required>
            <Select :datas="voucherWordList" keyName="id" titleName="word" v-model="form.voucherWord"/>
          </FormItem>
        </div>
        <FormItem label="凭证项">
          <vxe-table ref="itemsTable" :data="form.items" border :edit-config="{trigger:'click',mode:'row'}" :edit-rules="validConfig">
            <vxe-column width="80" align="center">
              <template #default="{row,rowIndex}">
                <span @click="pushItem(row)" class="fa fa-plus mr-16px text-hover"/>
                <span @click="popItem(row)" class="fa fa-minus red-color text-hover"/>
              </template>
            </vxe-column>
            <vxe-column field="subjectId" title="科目" :edit-render="{name:'$select',options:subjectList,props:{filterable:true}}">
              <template #default="{row}">
                {{ subjectMap[row.subjectId] }}
              </template>
            </vxe-column>
            <vxe-column width="100" field="direction" title="方向" :edit-render="{name:'$select',options:[{label:'借',value:'借'},{label:'贷',value:'贷'}]}"/>
            <vxe-column width="140" field="valueField" title="取值" :edit-render="{name:'$select',options:[{label:'不含税金额',value:'taxAmountExcluded'},{label:'税额',value:'taxAmount'},{label:'价税合计',value:'amount'}]}"/>
          </vxe-table>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button @click="$emit('close')">取消</Button>
      <Button color="green" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</Button>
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
import {InvoiceBusinessType, VoucherWord} from "@/api/InitData";
import {CopyObj} from "@/js/utils";
import SubjectTemplate from "@/api/AccountSetTemplate";

export default {
  name: "CashierIoTypeForm",
  props: {
    entity: Object,
    accountSetsId: String,
  },
  data() {
    return {
      loading: false,
      form: {
        id: null,
        title: null,
        voucherWord: null,
        accountSetsId: this.accountSetsId,
        invoiceType: null,
        items: [
          {subjectId: null, subjectTitle: null, direction: '借', valueField: "taxAmountExcluded"},
          {subjectId: null, subjectTitle: null, direction: '借', valueField: "taxAmountExcluded"},
          {subjectId: null, subjectTitle: null, direction: '借', valueField: "taxAmountExcluded"},
        ],
      },
      voucherWordList: [],
      subjectList: [],
      subjectMap: {},
      validConfig: {
        subjectCode: [{required: true, message: "请选择科目"}]
      }
    }
  },
  methods: {
    pushItem(row) {
      this.$refs.itemsTable.insertAt({subjectId: null, subjectTitle: null, direction: '借', valueField: "taxAmountExcluded"}, row);
    },
    popItem(row) {
      let {fullData} = this.$refs.itemsTable.getTableData();
      if (fullData.length > 2) {
        this.$refs.itemsTable.remove(row);
      }
    },
    submit() {
      let validResult = this.$refs.form.valid();
      let {fullData} = this.$refs.itemsTable.getTableData();
      if (validResult.result && fullData.every(val => !!val.subjectId)) {
        fullData = fullData.map(val => {
          val.subjectTitle = this.subjectMap[val.subjectId]
          return val;
        })
        this.loading = true;
        InvoiceBusinessType.save(Object.assign({}, this.form, {items: fullData})).then(() => {
          this.$emit('success');
        }).finally(() => {
          this.loading = false;
        })
      }
    }
  },
  created() {
    SubjectTemplate.items(this.accountSetsId).then(({data}) => {
      this.subjectList = data.map(val => {
        this.subjectMap[val.id] = val.code + "-" + val.fullName;
        return {
          value: val.id,
          label: val.code + "-" + val.fullName,
        }
      })
    })
    VoucherWord.list(this.accountSetsId).then(({data}) => {
      this.voucherWordList = data || [];
    })
    CopyObj(this.form, this.entity);
    if (!this.entity) {
      this.form.code = this.nextCode;
    }
  }
}
</script>

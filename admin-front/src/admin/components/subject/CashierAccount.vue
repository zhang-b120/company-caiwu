<template>
  <Tabs :datas="['现金','银行存款']" class="px-20px bg-white-color" v-model="tab"/>
  <div class="flex p-16px justify-between bg-white-color">
    <Button @click="showForm()" color="primary" icon="fa fa-plus">新增{{ tab }}账户</Button>
  </div>
  <div class="flex-1 px-16px pb-16px">
    <vxe-table height="auto" ref="xTable" :loading="loading" show-overflow stripe :data="typeData">
      <vxe-column title="编码" field="code"/>
      <vxe-column title="账户名称" field="name"/>
      <vxe-column title="币别" field="currencyName"/>
      <vxe-column title="操作" :width="150" align="center">
        <template #default="{row}">
          <div class="actions">
            <span @click="showForm(row)">编辑</span>
            <span @click="remove(row)">删除</span>
          </div>
        </template>
      </vxe-column>
    </vxe-table>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月25日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {CashierAccount} from "@/api/InitData";
import {layer} from "@layui/layer-vue";
import {h} from "vue";
import CashierAccountForm from "@/admin/components/subject/CashierAccountForm";
import {padStart} from "xe-utils";
import {confirm} from "heyui.ext";

export default {
  name: "CashierAccount",
  props: {
    accountSetsTemplate: Object,
  },
  data() {
    return {
      filterVal: null,
      tab: "现金",
      loading: false,
      dataList: []
    }
  },
  computed: {
    showCardNum() {
      return this.tab === '银行存款';
    },
    typeData() {
      return this.dataList.filter(val => val.type === this.tab)
    },
    nextCode() {
      return padStart((this.typeData.length + 1) + "", 3, '0')
    }
  },
  watch: {
    tab() {
      this.$refs.xTable.resetColumn(true);
    }
  },
  methods: {
    loadList() {
      this.loading = true
      CashierAccount.list(this.accountSetsTemplate.id).then(({data}) => {
        this.dataList = data || [];
      }).finally(() => this.loading = false)
    },
    showForm(entity = null) {
      let layerId = layer.open({
        title: this.tab + "账户信息",
        shadeClose: false,
        closeBtn: false,
        zIndex: 1000,
        area: ['400px', 'auto'],
        content: h(CashierAccountForm, {
          entity,
          accountSetsTemplate: this.accountSetsTemplate,
          type: this.tab,
          nextCode: this.nextCode,
          onClose: () => {
            layer.close(layerId);
          },
          onSuccess: () => {
            this.loadList();
            layer.close(layerId);
          }
        })
      });
    },
    remove(row) {
      confirm({
        content: "确认删除?",
        onConfirm: () => {
          CashierAccount.delete(this.accountSetsTemplate.id, row.id).then(() => {
            this.loadList();
          })
        }
      })
    }
  },
  created() {
    this.loadList();
  }
}
</script>

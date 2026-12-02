<template>
  <div class="mx-20px mt-20px">
    <Button @click="showForm()" color="primary" icon="fa fa-plus">新增现金流</Button>
  </div>
  <div class="flex-1 h-panel-body">
    <vxe-table height="auto" ref="xTable" :loading="loading" show-overflow stripe :data="typeData">
      <vxe-column title="编码" field="code" width="50"/>
      <vxe-column title="名称" field="name" width="250"/>
      <vxe-column title="类别" field="category" width="200"/>
      <vxe-column title="助记码" field="mnemonics" width="200"/>
      <vxe-column title="操作">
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
import {layer} from "@layui/layer-vue";
import {h} from "vue";
import CashFlowForm from "@/admin/components/subject/CashFlowForm.vue";
import {CashFlow} from "@/api/InitData";
import {confirm} from "heyui.ext";

export default {
  name: "CashFlow",
  props: {
    accountSetsTemplate: Object,
  },
  data() {
    return {
      filterVal: null,
      loading: false,
      dataList: []
    }
  },
  computed: {
    typeData() {
      return this.dataList.filter(val => val.type === this.tab)
    },
    nextCode() {
      return this.typeData.length + 1;
    }
  },
  methods: {
    loadList() {
      this.loading = true
      CashFlow.list(this.accountSetsTemplate.id).then(({data}) => {
        this.dataList = data || [];
      }).finally(() => this.loading = false)
    },
    showForm(entity = null) {
      let layerId = layer.open({
        title: "固定资产类别信息",
        shadeClose: false,
        closeBtn: false,
        zIndex: 1000,
        area: ['400px', 'auto'],
        content: h(CashFlowForm, {
          accountSetsTemplate: this.accountSetsTemplate,
          entity,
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
    remove(data) {
      confirm({
        content: "确认删除?",
        onConfirm: () => {
          CashFlow.delete(this.accountSetsTemplate.id, data.id).then(() => {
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

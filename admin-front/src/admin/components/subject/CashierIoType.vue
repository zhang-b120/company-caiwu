<template>
  <div class="mx-20px mt-50px flex justify-between">
    <SwitchList v-model="tab" :datas="['收','支']"></SwitchList>
    <Button color="primary" @click="showForm()">新增资金收支类别</Button>
  </div>
  <div class="h-panel-body flex-1">
    <vxe-table ref="xTable" height="auto" :loading="loading" show-overflow :data="fDataList">
      <vxe-column title="方向" field="type" width="100"/>
      <vxe-column title="编码" field="code" width="100"/>
      <vxe-column title="名称" field="name"/>
      <vxe-column title="智能匹配摘要关键字" field="matchWords"/>
      <vxe-column title="操作" :width="150" align="center" width="200">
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
import CashierIoTypeForm from "@/admin/components/subject/CashierIoTypeForm.vue";
import {CashierIoType} from "@/api/InitData";
import {confirm} from "heyui.ext";

export default {
  name: "CashierIoType",
  props: {
    accountSetsTemplate: Object,
  },
  data() {
    return {
      tab: "收",
      loading: false,
      dataList: []
    }
  },
  computed: {
    fDataList() {
      return this.dataList.filter(it => it.type === this.tab)
    }
  },
  methods: {
    loadList() {
      this.loading = true
      CashierIoType.list(this.accountSetsTemplate.id).then(({data}) => {
        this.dataList = data || [];
      }).finally(() => this.loading = false)
    },
    showForm(entity = null) {
      let layerId = layer.open({
        title: "类别信息",
        shadeClose: false,
        closeBtn: false,
        zIndex: 1000,
        area: ['600px', 'auto'],
        content: h(CashierIoTypeForm, {
          entity,
          tab: this.tab,
          accountSetsId: this.accountSetsTemplate.id,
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
          CashierIoType.delete(this.accountSetsTemplate.id, data.id).then(() => {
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

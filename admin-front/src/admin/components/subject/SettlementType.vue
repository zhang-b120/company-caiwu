<template>
  <div class="mx-20px mt-20px">
    <Button color="primary" @click="showForm()">新增结算方式</Button>
  </div>
  <div class="h-panel-body flex-1">
    <vxe-table ref="xTable" height="auto" :loading="loading" show-overflow :data="dataList">
      <vxe-column title="名称" field="title" width="300"/>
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

<script>
import {SettlementType} from "@/api/InitData";
import {layer} from "@layui/layer-vue";
import {h} from "vue";
import SettlementTypeForm from "@admin/components/subject/SettlementTypeForm.vue";
import {confirm} from "heyui.ext";

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : 结算方式</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年08月08日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "SettlementType",
  props: {
    accountSetsTemplate: Object,
  },
  data() {
    return {
      loading: false,
      dataList: []
    }
  },
  methods: {
    loadList() {
      this.loading = true
      SettlementType.list(this.accountSetsTemplate.id).then(({data}) => {
        this.dataList = data || [];
      }).finally(() => this.loading = false)
    },
    showForm(entity = null) {
      let layerId = layer.open({
        title: "结算方式信息",
        shadeClose: false,
        closeBtn: false,
        zIndex: 1000,
        area: ['400px', 'auto'],
        content: h(SettlementTypeForm, {
          entity,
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
          SettlementType.delete(this.accountSetsTemplate.id, data.id).then(() => {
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

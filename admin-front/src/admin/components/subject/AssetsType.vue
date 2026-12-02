<template>
  <div class="mx-20px mt-20px">
    <Button @click="showForm()" color="primary" icon="fa fa-plus">新增固定资产类别</Button>
  </div>
  <div class="flex-1 h-panel-body">
    <vxe-table height="auto" ref="xTable" :loading="loading" show-overflow stripe :data="typeData">
      <vxe-column title="资产类别编码" field="code" width="100"/>
      <vxe-column title="资产类别名称" field="name" width="120"/>
      <vxe-column title="折旧方法" field="depreciationMethod" width="120"/>
      <vxe-column title="使用期限" field="useMonth" width="120"/>
      <vxe-column title="残值率" field="residualRate" width="120">
        <template #default="{row}">
          {{ row.residualRate }} %
        </template>
      </vxe-column>
      <vxe-column title="固定资产科目" field="costName" width="120"/>
      <vxe-column title="累计折旧科目" field="depreciationName" width="120"/>
      <vxe-column title="备注" field="remark" width="120"/>
      <vxe-column title="操作" :width="150" align="center" width="200" fixed="right">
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
import {padStart} from "xe-utils";
import AssetsTypeForm from "@/admin/components/subject/AssetsTypeForm.vue";
import {AssetsType} from "@/api/InitData";
import {confirm} from "heyui.ext";

export default {
  name: "AssetsType",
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
      return padStart((this.typeData.length + 1) + "", 3, '0')
    }
  },
  methods: {
    loadList() {
      this.loading = true
      AssetsType.list(this.accountSetsTemplate.id).then(({data}) => {
        this.dataList = data || [];
      }).finally(() => this.loading = false)
    },
    showForm(entity = null) {
      let layerId = layer.open({
        title: "固定资产类别信息",
        shadeClose: false,
        closeBtn: false,
        zIndex: 1000,
        area: ['800px', 'auto'],
        content: h(AssetsTypeForm, {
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
          AssetsType.delete(this.accountSetsTemplate.id, data.id).then(() => {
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

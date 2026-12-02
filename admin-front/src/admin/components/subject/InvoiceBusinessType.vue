<template>
  <div class="mx-20px mt-20px">
    <Button color="primary" @click="showForm()">新增发票凭证模板</Button>
  </div>
  <div class="h-panel-body flex-1">
    <div>
      <div v-for="item in dataList" class="border p-8px mb-16px">
        <div class="font-bold mb-8px flex justify-between items-center">
          <span>{{ item.title }}</span>
          <div>
            <vxe-button @click="showForm(item)" type="text" icon="fa fa-edit">编辑</vxe-button>
            <vxe-button @click="remove(item)" type="text" icon="fa fa-trash">删除</vxe-button>
          </div>
        </div>
        <div class="pl-16px">
          <div v-for="vi in item.items">
            {{ vi.direction }}： {{ vi.subjectTitle }}
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年4月4日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {layer} from "@layui/layer-vue";
import {h} from "vue";
import InvoiceBusinessTypeForm from "@/admin/components/subject/InvoiceBusinessTypeForm.vue";
import {InvoiceBusinessType} from "@/api/InitData";
import {confirm} from "heyui.ext";

export default {
  name: "InvoiceBusinessType",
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
  methods: {
    loadList() {
      this.loading = true
      InvoiceBusinessType.list(this.accountSetsTemplate.id).then(({data}) => {
        this.dataList = data || [];
      }).finally(() => this.loading = false)
    },
    showForm(entity = null) {
      let layerId = layer.open({
        title: "模板信息",
        shadeClose: false,
        closeBtn: false,
        zIndex: 1000,
        area: ['800px', '600px'],
        content: h(InvoiceBusinessTypeForm, {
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
          InvoiceBusinessType.delete(this.accountSetsTemplate.id, data.id).then(() => {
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

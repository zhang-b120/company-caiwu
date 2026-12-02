<template>
  <div class="table-page">
    <vxe-toolbar class="!px-16px" :loading="loading">
      <template #buttons>
        <Radio v-model="query.type" :datas="[{key:null,title:'全部'},{key:'astNum',title:'账套数'},{key:'astMonth',title:'账套期限'}]"/>
        <Radio class="mx-16px" v-model="query.used" :datas="[{key:null,title:'全部'},{key:true,title:'已使用'},{key:false,title:'未使用'}]"/>
        <Input v-model="query.code" placeholder="续订码"/>
        <Input class="ml-16px" v-model="query.channel" placeholder="投放渠道"/>
        <vxe-button @click="loadList" :loading="loading" class="ml-16px" status="primary" icon="fa fa-search" content="检索"/>
      </template>
      <template #tools>
        <vxe-button @click="download" icon="fa fa-download" content="导出"/>
        <vxe-button @click="newCode" status="primary" content="生成续订码"/>
      </template>
    </vxe-toolbar>
    <div class="flex-1">
      <vxe-table :loading="loading" :data="dataList" height="auto" border show-overflow>
        <vxe-column field="type" title="码类型" width="100">
          <template #default="{row}">
            {{ row.type === 'astMonth' ? '账套期限' : '账套数' }}
          </template>
        </vxe-column>
        <vxe-column field="channel" title="投放渠道" width="150"/>
        <vxe-column field="code" title="订购码" width="150"/>
        <vxe-column field="month" title="订购数" width="100" align="right">
          <template #default="{row}">
            {{ row.month }} {{ row.type === 'astMonth' ? '个月' : '套' }}
          </template>
        </vxe-column>
        <vxe-column field="userName" title="使用用户" width="150"/>
        <vxe-column field="userMobile" title="用户电话" width="120"/>
        <vxe-column field="astName" title="应用账套" width="250"/>
        <vxe-column field="useTime" title="使用时间" width="150"/>
        <vxe-column field="id" title="操作">
          <template #default="{row}">
            <span v-if="!row.userId" @click="onTrash(row.id)" class="text-hover primary-color"> <i class="fa fa-trash"></i> 删除</span>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
    <vxe-pager
        @page-change="loadList"
        v-model:current-page="page.page"
        v-model:page-size="page.pageSize"
        :total="total"
        :layouts="['PrevJump', 'PrevPage', 'Number', 'NextPage', 'NextJump', 'Sizes', 'FullJump', 'Total']">
    </vxe-pager>
  </div>
</template>

<script>
/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年12月05日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "RenewalCode",
  router: {
    icon: "fa fa-list",
    title: "续订代码",
    pos: 199,
    public: true
  }
}
</script>

<script setup>
import Renewal from "@/api/Renewal";
import {ref, h, watch, reactive} from "vue";
import RenewalCodeForm from "@admin/components/user/RenewalCodeForm";
import {layer} from "@layui/layer-vue";
import {message} from "heyui.ext";
import {downloadBlob} from "download.js";

const dataList = ref([])
const total = ref(0)
const loading = ref(false)

const page = ref({
  page: 1,
  pageSize: 20
})

const query = reactive({
  type: null,
  code: null,
  used: null,
  channel: null,
})

watch(() => [query.type, query.used], () => {
  loadList();
})


const loadList = () => {
  loading.value = true;
  Renewal.list(Object.assign({}, page.value, query)).then(({data}) => {
    dataList.value = data.results;
    total.value = data.total;
  }).finally(() => loading.value = false)
}
loadList();

const newCode = () => {
  let layerId = layer.open({
    title: "生成续订码",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['500px', 'auto'],
    content: h(RenewalCodeForm, {
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
        loadList();
      }
    })
  });
}

const onTrash = (id) => {
  loading.value = true;
  Renewal.remove(id).then(() => {
    message("删除成功~")
    loadList();
  }).finally(() => loading.value = false)
}

const download = () => {
  loading.value = true;
  Renewal.download(Object.assign({}, query, {used: false})).then((data) => {
    downloadBlob("财税系统续订码.xlsx", data);
  }).finally(() => loading.value = false)
}

</script>

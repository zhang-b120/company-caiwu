<template>
  <div class="table-page">
    <vxe-toolbar ref="xToolbar" class="!px-0.6em">
      <template #buttons>
        <vxe-input v-model="filterVal" placeholder="输入单位名称或创建人电话"/>
        <vxe-button icon="fa fa-search" @click="doSearch()" content="查询" status="primary"/>
      </template>
    </vxe-toolbar>
    <div class="vxe-table">
      <vxe-table :loading="loading" :data="dataList" border ref="xTable" height="auto" show-overflow>
        <vxe-column field="id" width="160" title="账套ID"/>
        <vxe-column title="单位名称" field="companyName" min-width="200"/>
        <vxe-column title="企业代码" field="creditCode" width="150"/>
        <vxe-column title="当前记账年月" field="currentAccountDate" :width="120" :formatter="dateFormat" align="center"/>
        <vxe-column title="账套启用年月" field="enableDate" :width="120" :formatter="dateFormat" align="center"/>
        <vxe-column title="会计准则" field="accountStandard" :formatter="({cellValue})=>dictMapping(cellValue,'accountingStandards')" :width="120" align="center"/>
        <vxe-column title="增值税种类" field="vatType" :formatter="({cellValue})=>dictMapping(cellValue,'vatRadios')" :width="100" align="center"/>
        <vxe-column title="凭证审核" field="voucherReviewed" :formatter="({cellValue})=>dictMapping(cellValue,'enableRadios')" :width="100" align="center"></vxe-column>
        <vxe-column title="科目编码规则" field="encoding" :width="100"></vxe-column>
        <vxe-column title="凭证数" field="voucherCount" :width="100" align="right"></vxe-column>
        <vxe-column title="创建时间" field="createDate" :width="150"></vxe-column>
        <vxe-column title="创建人ID" field="creatorId" :width="160"></vxe-column>
        <vxe-column title="创建人姓名" field="creatorName" :width="160"></vxe-column>
        <vxe-column title="创建人电话" field="creatorMobile" :width="160"></vxe-column>
        <vxe-column title="有效期" field="effectiveDate" :width="120" fixed="right" align="center">
          <template #default="{row}">
            <span class="text-hover" @click="updateEffectiveDate(row)">
              <i class="fa fa-calendar"></i>
              {{ row.effectiveDate || '更新有效期' }}
            </span>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
    <vxe-pager
        @page-change="onPageChange"
        v-model:current-page="page.page"
        v-model:page-size="page.pageSize"
        :total="total"
        :layouts="['PrevJump', 'PrevPage', 'Number', 'NextPage', 'NextJump', 'Sizes', 'FullJump', 'Total']">
      <template #left>
        <vxe-button @click="loadDataList()" type="text" circle icon="fa fa-refresh"></vxe-button>
      </template>
    </vxe-pager>
  </div>
</template>

<script setup>
import {h, ref} from "vue";
import manba from "manba";
import AccountSet from "@api/AccountSet";
import {dictMapping} from "heyui.ext";
import {layer} from "@layui/layer-vue";
import UpdateEffectiveDate from "@admin/components/user/UpdateEffectiveDate.vue";

defineOptions({
  name: "AccountSets",
  router: {
    icon: "fa fa-book",
    title: "账套管理",
    pos: 96,
    public: true
  }
})

const xTable = ref(null)
const xToolbar = ref(null)
const loading = ref(false)
const filterVal = ref(null)
const total = ref(0)
const page = ref({
  page: 1,
  pageSize: 20
})

const params = ref({
  mobile: null,
})

const sort = ref({
  property: null,
  order: null,
})

const dataList = ref([])

const loadDataList = () => {
  loading.value = true;
  AccountSet.list(Object.assign(page.value, params.value, sort.value, {filterVal: filterVal.value})).then(({data}) => {
    dataList.value = data.results;
    total.value = data.total;
  }).finally(() => loading.value = false)
}

loadDataList();

const onPageChange = ({currentPage, pageSize}) => {
  page.value.page = currentPage;
  page.value.pageSize = pageSize;
  loadDataList();
}
const dateFormat = ({cellValue}) => {
  return cellValue ? manba(cellValue).format("YYYY年MM月") : '';
}

const doSearch = () => {
  page.value.page = 1;
  loadDataList();
}

const updateEffectiveDate = (accountSets) => {
  let layerId = layer.open({
    title: accountSets.companyName,
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['400px', 'auto'],
    content: h(UpdateEffectiveDate, {
      accountSets,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
        loadDataList();
      }
    })
  });
}
</script>

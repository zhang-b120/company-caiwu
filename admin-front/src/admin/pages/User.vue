<template>
  <div class="table-page">
    <vxe-toolbar ref="xToolbar" class="!px-0.6em">
      <template #buttons>
        <vxe-input placeholder="请输入手机号或名称检索" v-model="params.mobile"/>
        <vxe-button icon="fa fa-search" @click="loadUserList()" status="primary" content="查询"/>
      </template>
      <template #tools>
        <vxe-button icon="fa fa-plus" @click="showForm()" status="primary" content="新建用户"/>
      </template>
    </vxe-toolbar>
    <div class="vxe-table">
      <vxe-table :loading="loading" :data="userList" border ref="xTable"
                 :sort-config="{remote: true}"
                 :row-config="{isCurrent: true, isHover: true}"
                 @sort-change="sortChangeEvent"
                 height="auto" show-overflow>
        <vxe-column title="ID" field="id" width="180"/>
        <vxe-column title="用户名称" field="nickname" width="120">
          <template #default="{row}">
            {{ row.realName || (row.nickname || '未设置') }}
          </template>
        </vxe-column>
        <vxe-column title="手机号" field="mobile" width="120"/>
        <vxe-column title="邮箱" field="email" min-width="200"/>
        <vxe-column title="注册时间" field="createDate" width="160" sortable align="center"/>
        <vxe-column title="最近活跃" field="lastUpdate" width="160" sortable align="center"/>
        <vxe-column title="账套数" field="totalAccounts" width="100" align="right">
          <template #default="{row}">
            <span @click="showUserAccountSets(row)" class="text-hover primary-color">{{ row.totalAccounts }}</span>
          </template>
        </vxe-column>
        <vxe-column title="授权账套数" field="accountSetsNum" width="100" align="right"/>
        <vxe-column title="授权用户数" field="userNum" width="100" align="right"/>
        <vxe-column title="操作" field="oper" width="80" align="center">
          <template #default="{row}">
            <span @click="authUserAccountSets(row)" class="text-hover primary-color">授权</span>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
    <vxe-pager
      perfect
      @page-change="onPageChange"
      v-model:current-page="page.page"
      v-model:page-size="page.pageSize"
      :total="total"
      :layouts="['PrevJump', 'PrevPage', 'Number', 'NextPage', 'NextJump', 'Sizes', 'FullJump', 'Total']">
      <template #left>
        <vxe-button @click="loadUserList()" type="text" circle icon="fa fa-refresh"></vxe-button>
      </template>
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
 * <li>Creation    : 2022年10月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "User",
  router: {
    icon: "fa fa-users",
    title: "用户管理",
    pos: 97,
    public: true
  }
}
</script>
<script setup>
import {ref, nextTick, h} from 'vue'
import {layer} from "@layui/layer-vue";
import UserAccountSets from "@admin/components/user/UserAccountSets.vue";
import AuthUserAccountSets from "@admin/components/user/AuthUserAccountSets.vue";
import User from "@/api/User";
import UserForm from "@admin/components/user/UserForm.vue";

const xTable = ref(null)
const xToolbar = ref(null)
const loading = ref(false)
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

nextTick(() => {
  // 将表格和工具栏进行关联
  const $table = xTable.value
  const $toolbar = xToolbar.value
  $table.connect($toolbar)
})

const userList = ref([])

const loadUserList = () => {
  loading.value = true;
  User.list(Object.assign(page.value, params.value, sort.value)).then(({data}) => {
    userList.value = data.results;
    total.value = data.total;
  }).finally(() => loading.value = false)
}

const showUserAccountSets = (user = null) => {
  layer.drawer({
    title: "用户账套列表",
    shadeClose: false,
    zIndex: 99,
    area: ['80vw', '100vh'],
    content: h(UserAccountSets, {
      user,
    })
  });
}

const authUserAccountSets = (user = null) => {
  const layerId = layer.open({
    title: user.realName + "用户授权",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['400px', 'auto'],
    content: h(AuthUserAccountSets, {
      user,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        loadUserList();
        layer.close(layerId);
      }
    })
  });
}

const onPageChange = ({currentPage, pageSize}) => {
  page.value.page = currentPage;
  page.value.pageSize = pageSize;
  loadUserList();
}

loadUserList()

const sortChangeEvent = ({field, order}) => {
  sort.value.property = field;
  sort.value.order = order;
  loadUserList();
}

const showForm = () => {
  let layerId = layer.open({
    title: "用户信息",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['500px', 'auto'],
    content: h(UserForm, {
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
        loadUserList()
      }
    })
  });
}
</script>

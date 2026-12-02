<template>
  <div class="table-page">
    <vxe-toolbar ref="xToolbar" class="!px-0.6em" custom>
      <template #buttons>
        <vxe-button @click="showForm()" status="primary" icon="fa fa-plus-circle" content="新增管理员"></vxe-button>
      </template>
      <template #tools>
        <vxe-button @click="loadAdminList()" circle icon="fa fa-refresh"></vxe-button>
      </template>
    </vxe-toolbar>
    <div class="vxe-table">
      <vxe-table :loading="loading" :data="adminList" border ref="xTable" height="auto">
        <vxe-column title="ID" field="id" width="180"/>
        <vxe-column title="名称" field="name">
          <template #default="{row}">
            <span @click="showForm(row)" class="text-hover primary-color"><i class="fa fa-edit"></i> {{ row.name }}</span>
          </template>
        </vxe-column>
        <vxe-column title="电话" field="telephone"/>
        <vxe-column title="创建时间" field="createTime"/>
        <vxe-column title="最后登录时间" field="lastLoginTime"/>
        <vxe-column title="最后登录IP" field="lastIp"/>
        <vxe-column title="操作" align="center" width="100">
          <template #default="{row}">
            <span @click="resetPassword(row)" class="text-hover primary-color"><i class="fa fa-lock"></i> 重置密码</span>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
  </div>
</template>

<script>
/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年09月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "Admin",
  router: {
    icon: "fa fa-user",
    title: "管理账号",
    pos: 100
  }
}
</script>
<script setup>
import {ref, nextTick, h} from 'vue'
import {layer} from "@layui/layer-vue";
import {confirm, message} from "heyui.ext";
import AdminForm from "@admin/components/admin/AdminForm.vue";
import Admin from "@/api/Admin";
import Log from "@admin/components/admin/Log";

const xTable = ref(null)
const xToolbar = ref(null)
const loading = ref(false)

nextTick(() => {
  // 将表格和工具栏进行关联
  const $table = xTable.value
  const $toolbar = xToolbar.value
  $table.connect($toolbar)
})

const adminList = ref([])

const loadAdminList = () => {
  loading.value = true;
  Admin.list().then(({data}) => {
    adminList.value = data;
  }).finally(() => loading.value = false)
}

const showForm = (entity = null) => {
  let layerId = layer.open({
    title: "管理员信息",
    shadeClose: false,
    closeBtn: false,
    area: ['500px', 'auto'],
    content: h(AdminForm, {
      entity,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        loadAdminList();
        layer.close(layerId);
      }
    })
  });
}

const resetPassword = (admin) => {
  confirm({
    content: `确认需要重置${admin.name}的登录密吗？`,
    onConfirm: () => {
      loading.value = true;
      Admin.resetPassword(admin.id).then(({data}) => {
        message("重置成功~")
      }).finally(() => loading.value = false)
    }
  })
}

loadAdminList()
</script>

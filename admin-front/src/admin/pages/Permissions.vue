<template>
  <div class="table-page">
    <vxe-toolbar ref="xToolbar" class="!px-0.6em">
      <template #buttons>
        <vxe-button v-if="!isProd" icon="fa fa-plus" @click="showForm(true)" content="添加根菜单"/>
        <vxe-button icon="fa fa-users" @click="showRole()" status="primary" content="默认账套角色"/>
      </template>
      <template #tools>
        <vxe-button @click="initRole">初始化用户角色</vxe-button>
        <vxe-button @click="loadList" circle icon="fa fa-refresh"></vxe-button>
      </template>
    </vxe-toolbar>
    <div class="vxe-table">
      <vxe-table ref="xTable" :loading="loading"
                 border
                 show-overflow
                 :data="dataList"
                 :tree-config="{transform: true, rowField: 'id', parentField: 'parentId'}"
                 height="auto">
        <vxe-column field="name" tree-node title="名称" width="200"/>
        <vxe-column field="identify" title="标识" width="200"/>
        <vxe-column field="key" title="权限码" width="300"/>
        <vxe-column field="pos" title="显示位置" width="80" align="right"/>
        <vxe-column field="relate" title="前置权限">
          <template #default="{row}">
            <span v-if="row.relate">
              {{ row?.relate.map(v => permissionsMap[v]?.fullName).join(" / ") }}
            </span>
          </template>
        </vxe-column>
        <vxe-column v-if="!isProd" width="200">
          <template #default="{row}">
            <span v-if="row.level<3" class="text-hover green-color fa fa-plus mr-16px" @click="showForm(false,null,row)"> 子节点</span>
            <span class="text-hover fa fa-edit mr-16px" @click="showForm(false,row,null)"> 编辑</span>
            <span class="text-hover fa fa-trash" @click="doTrash(row)"> 删除</span>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
  </div>
</template>

<script setup>
import {layer} from "@layui/layer-vue";
import {h, nextTick, ref} from "vue";
import PermissionsForm from "@admin/components/permissions/PermissionsForm.vue";
import Permissions from "@api/Permissions";
import {confirm, message} from "heyui.ext";
import RoleList from "@admin/components/permissions/RoleList.vue";
import {ArrToObj} from "@js/utils";

defineOptions({
  name: "Permissions",
  router: {
    icon: "fa fa-list",
    title: "权限管理",
    pos: 200
  }
})


const permissionsMap = ref({})
const dataList = ref([])
const xTable = ref(null)
const loading = ref(false)
const isProd = process.env.NODE_ENV === 'production'

const loadList = () => {
  loading.value = true;
  Permissions.list().then(({data}) => {
    permissionsMap.value = ArrToObj(data, item => String(item.id));
    dataList.value = data;
    nextTick(() => {
      xTable.value.setAllTreeExpand(true)
    })
  }).finally(() => loading.value = false)
}
loadList();

const showForm = (root, entity = null, parent = null) => {
  if (entity && entity.parentId) {
    parent = dataList.value.find(val => val.id === entity.parentId)
  }
  let layerId = layer.open({
    title: "权限信息" + (parent ? "，上级：" + parent.name : ""),
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['500px', 'auto'],
    content: h(PermissionsForm, {
      entity, parent, root, dataList: dataList.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
      }
    })
  });
}

const showRole = () => {
  let layerId = layer.drawer({
    title: "账套默认角色",
    zIndex: 1000,
    area: ['800px', '100vh'],
    content: h(RoleList, {
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
      }
    })
  });
}

const doTrash = (row) => {
  confirm({
    content: `确认删除 ${row.name} 吗？`,
    async: true,
    onConfirm: (resolve) => {
      Permissions.delete(row.id).then(() => {
        message("删除成功~")
        resolve(true)
        loadList();
      }).catch(() => resolve(false))
    }
  })
}

const initRole = () => {
  confirm({
    content: `请确认是升级后首次初始化，无需重复？`,
    async: true,
    onConfirm: (resolve) => {
      Permissions.initRole().then(() => {
        message("初始化成功~")
        resolve(true)
      }).catch(() => resolve(false))
    }
  })

}
</script>

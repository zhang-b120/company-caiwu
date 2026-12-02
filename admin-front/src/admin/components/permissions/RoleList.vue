<template>
  <div class="modal-column">
    <div class="modal-column-body">
      <div v-for="role in roleList" class="mb-16px">
        <b>{{ role.name }}</b>
        <i @click.stop="showForm(role)" class="fa fa-edit primary-color text-hover !text-12px ml-16px"> 编辑</i>
        <i @click.stop="doTrash(role)" class="fa fa-trash primary-color text-hover !text-12px ml-8px"> 删除</i>
        <div class="text-12px gray-400 leading-relaxed">{{ role.describe }}</div>
      </div>
      <vxe-button @click="showForm()" icon="fa fa-plus" content="新增角色"/>
    </div>
  </div>
</template>

<script setup>
import Permissions from "@api/Permissions";
import {h, ref} from "vue";
import {layer} from "@layui/layer-vue";
import {confirm, message} from "heyui.ext";
import RoleForm from "@admin/components/permissions/RoleForm.vue";

const roleList = ref([])
const roleVal = ref(null)

const loadList = () => {
  Permissions.roleList().then(({data}) => {
    roleList.value = data;
    roleVal.value = data[0].id;
  })
}

const showForm = (entity = null) => {
  let layerId = layer.drawer({
    title: "角色信息",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['1200px', '100vh'],
    content: h(RoleForm, {
      entity,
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

loadList();

const doTrash = (role) => {
  confirm({
    content: `确认删除角色 ${role.name} 吗？`,
    async: true,
    onConfirm: (resolve) => {
      Permissions.deleteRole(role.id).then(() => {
        message("删除成功~")
        resolve(true)
        loadList();
      }).catch(() => resolve(false))
    }
  })
}
</script>

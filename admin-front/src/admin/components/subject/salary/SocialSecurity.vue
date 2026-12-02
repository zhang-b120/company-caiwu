<template>
  <div class="flex flex-column h-full">
    <vxe-toolbar>
      <template #buttons>
        <vxe-button status="primary" icon="fa fa-plus-circle" content="新增" @click="showForm"></vxe-button>
      </template>
    </vxe-toolbar>
    <div class="flex-1">
      <vxe-table height="auto" :loading="loading" :data="SocialList" border ref="xTable">
        <vxe-column title="项目" field="name" width="200"/>
        <vxe-column title="缴存基数" field="depositBase" width="100" align="right"/>
        <vxe-column title="公司比例" field="companyRatio" width="100" align="right"/>
        <vxe-column title="公司金额" field="companyNum" width="100" align="right"/>
        <vxe-column title="个人比例" field="personRatio" width="100" align="right"/>
        <vxe-column title="个人金额" field="personNum" width="100" align="right"/>
        <vxe-column title="操作" align="center">
          <template #default="{row}">
            <div class="actions">
              <span @click="showForm(row)">编辑</span>
              <span @click="delForm(row)">删除</span>
            </div>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
  </div>
</template>

<script>
export default {
  name: "SocialSecurity",
}
</script>

<script setup>
import {h, ref} from "vue";
import SocialSecurityForm from "@/admin/components/subject/salary/SocialSecurityForm";
import {layer} from "@layui/layer-vue";
import Salary from "@api/Salary";
import {confirm} from "heyui.ext";

const loading = ref(false)
const xTable = ref(null)
const props = defineProps(['ast']);
const SocialList = ref([])


const loadSocialsList = () => {
  loading.value = true;
  Salary.social.list(props.ast.id).then(({data}) => {
    SocialList.value = data;
  }).finally(() => loading.value = false)
}
loadSocialsList()

const delForm = (entity = null) => {
  confirm({
    content: `确认删除此字段--` + entity.name,
    onConfirm: () => {
      loading.value = true;
      Salary.social.delete(props.ast.id, entity.id).then(() => {
        loadSocialsList()
      }).finally(() => loading.value = false)
    }
  })
}

const showForm = (entity = null) => {
  let layerId = layer.open({
    title: "社保信息",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['500px', 'auto'],
    content: h(SocialSecurityForm, {
      entity,
      ast: props.ast,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
        loadSocialsList()
      }
    })
  });
}
</script>

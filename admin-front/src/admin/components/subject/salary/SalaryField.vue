<template>
  <div class="h-full flex flex-column">
    <div class="flex-1 mt-10px">
      <vxe-table height="auto" :data="fieldList" :loading="loading">
        <vxe-column field="id" align="center" width="40">
          <template #default="{row,rowIndex}">
            <i class="fa fa-minus-circle red-color text-hover" @click="rmRow(row,rowIndex)"></i>
          </template>
          <template #header="{row}">
            <i class="fa fa-plus-circle green-color text-hover" @click="addRow"></i>
          </template>
        </vxe-column>
        <vxe-column field="fieldType" title="项目类型" width="150">
          <template #default="{row}">
            <vxe-select v-model="row.fieldType" transfer @change="fieldTypeChange(row)">
              <vxe-option value="自定义项目" label="自定义项目"/>
              <vxe-option value="系统项目" label="系统项目"/>
            </vxe-select>
          </template>
        </vxe-column>
        <vxe-column field="dataType" title="数据类型" width="150" :title-help="{content:'计算类型支持复杂公式'}">
          <template #default="{row}">
            <vxe-select v-model="row.dataType" transfer :disabled="row.fieldType==='系统项目'" @change="dataTypeChange(row)">
              <vxe-option value="数值" label="数值"/>
              <vxe-option value="字符" label="字符"/>
              <vxe-option value="计算" label="计算"/>
            </vxe-select>
          </template>
        </vxe-column>
        <vxe-column field="fieldName" title="项目名称">
          <template #default="{row}">
            <div class="flex">
              <template v-if="row.fieldType==='系统项目'">
                <vxe-select class-name="!w-150px mr-8px" v-model="row.socialFieldId" transfer>
                  <vxe-option v-for="s in socialList" :value="s.id" :label="s.name"/>
                </vxe-select>
                <vxe-select class-name="!w-150px mr-16px" v-model="row.socialFieldType" transfer>
                  <vxe-option value="个人" label="个人"/>
                  <vxe-option value="企业" label="企业"/>
                </vxe-select>
              </template>
              <template v-if="row.dataType==='计算'">
                <vxe-input @prefix-click="showFormula(row)" @click="showFormula(row)" readonly class-name="!w-250px mr-16px calculator-icon" v-model="row.formula" placeholder="计算类型支持复杂公式">
                  <template #prefix>
                    <i class="fa fa-calculator primary-color text-hover"></i>
                  </template>
                </vxe-input>
              </template>
              <vxe-input v-model="row.fieldName" placeholder="薪资列头显示名称"/>
            </div>
          </template>
        </vxe-column>
        <vxe-column field="weight" title="序号" align="center" width="120" :title-help="{content:'序号越小越靠前'}">
          <template #default="{row}">
            <vxe-input type="number" v-model="row.weight" align="center" :controls="false"/>
          </template>
        </vxe-column>
        <vxe-column field="edit" title="是否可编辑" align="center" width="120">
          <template #default="{row}">
            <h-switch v-model="row.edit" small :disabled="row.fieldType==='系统项目' || row.dataType === '计算'"></h-switch>
          </template>
        </vxe-column>
        <vxe-column field="enabled" title="状态" align="center" width="120">
          <template #default="{row}">
            <h-switch v-model="row.enabled" small></h-switch>
          </template>
        </vxe-column>
        <template #empty>
          <vxe-button content="添加项目" status="primary" @click="addRow"/>
        </template>
      </vxe-table>
    </div>
    <vxe-toolbar ref="xToolbar">
      <template #tools>
        <vxe-button status="primary" content="保存项目配置" @click="saveData" :loading="loading"/>
      </template>
    </vxe-toolbar>
  </div>
</template>

<script setup>
import {layer} from "@layui/layer-vue";
import {h, onMounted, ref} from "vue";
import Salary from "@/api/Salary";
import {confirm, message} from "heyui.ext";
import SalaryFieldForm from "@admin/components/subject/salary/SalaryFieldForm.vue";

const fieldList = ref([])
const socialList = ref([])
const loading = ref(false)
const props = defineProps(['ast']);

const loadList = () => {
  loading.value = true
  Salary.field.list(props.ast.id).then(({data}) => {
    fieldList.value = data
  }).finally(() => loading.value = false)
}
loadList()


const fieldTypeChange = (row) => {
  if (row.fieldType === '系统项目') {
    row.dataType = '数值';
    row.edit = false;
  } else {
    row.edit = true;
  }
}

const dataTypeChange = (row) => {
  if (row.dataType === '计算') {
    row.edit = false;
  } else {
    row.edit = true;
  }
}

const saveData = () => {
  loading.value = true
  console.log(fieldList.value)
  Salary.field.save(props.ast.id, fieldList.value).then(({data}) => {
    message('保存成功~');
    loadList()
  }).finally(() => loading.value = false)
}

const rmRow = (row, rowIndex) => {
  confirm({
    title: "操作提示",
    content: `确认删除？`,
    async: true,
    onConfirm: (resolve) => {
      if (row.id) {
        Salary.field.delete(props.ast.id, row.id).then(() => {
          fieldList.value.splice(rowIndex, 1);
          resolve(true);
        }).catch(() => resolve(false))
      } else {
        fieldList.value.splice(rowIndex, 1);
        resolve(true);
      }
    }
  })
}

const showFormula = (row) => {
  let layerId = layer.open({
    title: "公式配置",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['900px', '80vh'],
    content: h(SalaryFieldForm, {
      entity: row,
      ast: props.ast,
      fieldList: fieldList.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: (formula) => {
        layer.close(layerId);
        row.formula = formula;
      }
    })
  });
}

const addRow = () => {
  fieldList.value.push({
    "fieldName": "",
    "fieldId": null,
    "enabled": true,
    "formula": "",
    "fieldType": "自定义项目",
    "dataType": "数值",
    "weight": fieldList.value.length + 1,
    "edit": true,
  })
}

onMounted(() => {
  Salary.social.list(props.ast.id).then(({data}) => {
    socialList.value = data;
  })
})
</script>
<style scoped lang="less">
.calculator-icon:deep(.vxe-input--inner) {
  padding-left: 20px !important;
}
</style>

<template>
  <div class="modal-column">
    <div class="flex-1 overflow-y p-16px">
      <Form mode="block" :rules="{}">
        <FormItem single label="是否计提(注：计提模板科目需与员工工资计提科目相对应)" required prop="name">
          <Radio v-model="formData.isAccrual" dict="defaultRadios"></Radio>
        </FormItem>
        <div class="inline-form-item">
          <FormItem label="模板名称" required prop="name">
            <Input v-model="formData.title"/>
          </FormItem>
          <FormItem label="凭证字">
            <Select v-model="formData.voucherWord" :datas="voucherWordList" :deletable="false"/>
          </FormItem>
        </div>
        <FormItem label="凭证项">
          <vxe-table height="200" ref="itemsTable" :data="items" border :edit-config="{trigger:'click',mode:'row'}" :edit-rules="validConfig">
            <vxe-column width="80" align="center">
              <template #default="{row,rowIndex}">
                <span @click="pushItem(row)" class="fa fa-plus mr-16px text-hover"/>
                <span @click="popItem(row)" class="fa fa-minus red-color text-hover"/>
              </template>
            </vxe-column>
            <vxe-column field="subjectId" title="科目" :edit-render="{name:'$select',options:subjectList,props:{filterable:true}}">
              <template #default="{row,rowIndex}">
                {{ subjectMap[row.subjectId] }}
              </template>
            </vxe-column>
            <vxe-column width="100" field="direction" title="方向" :edit-render="{name:'$select',options:[{label:'借',value:'借'},{label:'贷',value:'贷'}]}"/>
            <vxe-column field="salaryFieldId" title="取值" :edit-render="{name:'$select',options:filedList,props:{filterable:true}}">
              <template #default="{row,rowIndex}">
                {{ filedMap[row.salaryFieldId] }}
              </template>
            </vxe-column>
          </vxe-table>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <vxe-button :loading="loading" @click="$emit('close')" icon="fa fa-close">取消</vxe-button>
      <vxe-button :loading="loading" :disabled="!formData.title" @click="doSubmit()" status="primary" icon="fa fa-check">保存</vxe-button>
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
 * <li>Creation    : 2022年12月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "SalaryVoucherTemplateForm"
}
</script>

<script setup>
import {reactive, ref, toRefs} from "vue";
import salary from "@api/Salary";
import {VoucherWord} from "@/api/InitData";
import SubjectTemplate from "@/api/AccountSetTemplate";

const emits = defineEmits(['close', 'success']);
const props = defineProps(['type', 'entity', 'ast']);
const {type, entity} = toRefs(props);
const loading = ref(false)
const itemsTable = ref(null)
const formData = reactive(entity.value ? entity.value : {
  id: null,
  title: null,
  invoiceType: type.value,
  voucherWord: null,
  items: []
})

const validConfig = reactive({
  subjectId: [{required: true, message: "请选择科目"}]
});

const items = reactive(entity.value && entity.value.items && entity.value.items.length > 0 ? entity.value.items : [
  {subjectId: null, subjectTitle: null, direction: '借', salaryFieldId: "", salaryFieldTitle: ""},
  {subjectId: null, subjectTitle: null, direction: '借', salaryFieldId: "", salaryFieldTitle: ""},
])

const doSubmit = () => {
  itemsTable.value.fullValidate(true, () => {
    let {fullData} = itemsTable.value.getTableData();
    fullData.forEach(row => {
      console.log(filedMap[row.salaryFieldId])
      row.subjectTitle = subjectMap[row.subjectId];
      row.salaryFieldTitle = filedMap[row.salaryFieldId];
    })
    loading.value = true;
    salary.voucherTemplate.save(props.ast.id, Object.assign({}, formData, {items: fullData})).then(() => {
      emits('success')
    }).finally(() => loading.value = false)
  })
}

const pushItem = (row) => {
  itemsTable.value.insertAt({subjectId: null, subjectTitle: null, direction: '借', valueField: ""}, row);
}

const popItem = (row) => {
  let {fullData} = itemsTable.value.getTableData();
  if (fullData.length > 2) {
    itemsTable.value.remove(row);
  }
}

const voucherWordList = ref([]);
VoucherWord.list(props.ast.id).then(({data}) => {
  formData.voucherWord = data[0].id;
  voucherWordList.value = data.map(val => {
    return {
      key: val.id,
      title: val.word,
    }
  })
})

const subjectList = ref([]);
const subjectMap = reactive({});
SubjectTemplate.items(props.ast.id).then(({data}) => {
  subjectList.value = data.map(val => {
    subjectMap[val.id] = val.fullName;
    return {
      value: val.id,
      label: val.code + "-" + val.fullName,
    }
  })
})

const filedList = ref([])
const filedMap = reactive({});

salary.field.list(props.ast.id).then(({data}) => {
  filedList.value = data.map(val => {
    filedMap[val.id] = val.fieldName;
    return {
      value: val.id,
      label: val.fieldName
    }
  })
})
</script>

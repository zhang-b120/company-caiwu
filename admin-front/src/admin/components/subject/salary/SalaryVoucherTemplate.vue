<template>
  <vxe-button class="mt-16px" @click="showForm()" status="primary" icon="fa fa-plus">新建</vxe-button>
  <div v-for="item in templateList[tab]" class="border p-8px my-16px">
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
  name: "SalaryVoucherTemplate"
}
</script>

<script setup>
import {reactive, ref, h, defineProps} from "vue";
import {layer} from "@layui/layer-vue";
import SalaryVoucherTemplateForm from "@admin/components/subject/salary/SalaryVoucherTemplateForm";
import {confirm} from "heyui.ext";
import salary from "@api/Salary";

const props = defineProps(['ast']);

const tab = ref("AccruedSalary");

const templateList = reactive({
  // 计提工资
  "AccruedSalary": [],
  // 发放工资
  "PayrollSalary": [],
})

const loadList = () => {
  salary.voucherTemplate.list(props.ast.id).then(({data}) => {
    templateList[tab.value] = data;
  })
}
loadList();

const showForm = (entity = null) => {
  let layerId = layer.open({
    title: "生成凭证规则",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['700px', '70vh'],
    content: h(SalaryVoucherTemplateForm, {
      entity,
      ast: props.ast,
      type: tab.value,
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

const hideForm = () => {
  layer.closeAll();
}

const remove = (row) => {
  confirm({
    content: "确认删除?",
    async: true,
    onConfirm(resolve) {
      salary.voucherTemplate.remove(props.ast.id, row.id).then(() => {
        resolve(true);
        loadList();
      }).catch(() => resolve(false))
    }
  })
}
</script>

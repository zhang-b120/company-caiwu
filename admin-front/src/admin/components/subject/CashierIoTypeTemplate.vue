<template>
  <div class="mx-20px mt-20px">
    <Button @click="showForm()" color="primary" class="t-4px mr-16px">新建模板</Button>
  </div>
  <div class="flex-1 h-panel-body " style="overflow-y: auto;">
    <div class="flex" style="flex-wrap: wrap;">
      <div class="border w-270px p-8px text-12px mb-16px mr-8px mb-8px" v-for="(items,key) in templateList" :key="key">
        <div class="flex justify-between">
          <span class="font-bold">{{ key }}</span>
          <div class="actions">
            <span @click="showForm(key)">编辑</span>
            <span @click="doTrash(key)">删除</span>
          </div>
        </div>
        <div class="mt-16px">
          <div class="my-8px ml-16px" v-for="item in items" :key="item.id">
            {{ item.direction }}：{{ item.subjectTitle }}
          </div>
        </div>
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
 * <li>Creation    : 2022年11月02日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "CashierIoTypeTemplate"
}
</script>

<script setup>
import {ref, toRefs, h, watch, reactive} from "vue";
import {CashierIoType} from "@/api/InitData";
import {layer} from "@layui/layer-vue";
import {confirm} from "heyui.ext";
import CashierIoTypeTemplateForm from "@/admin/components/subject/CashierIoTypeTemplateForm.vue";
import {groupBy} from "xe-utils";

const props = defineProps(['ioType', 'accountSetsTemplate']);
const {ioType} = toRefs(props);
const type = ref('收');
const templateList = ref({});
const tabs = reactive({收: '收入模板', 支: '支出模板'});

const loadList = () => {
  CashierIoType.templateList(props.accountSetsTemplate.id).then(({data}) => {
    templateList.value = groupBy(data, val => val.journalType + "-" + val.type + "-" + val.ioTypeName)
  })
}

loadList();

const showForm = (ioTypeName = null) => {
  let layerId = layer.open({
    title: "模板信息",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['500px', 'auto'],
    content: h(CashierIoTypeTemplateForm, {
      items: ioTypeName ? templateList.value[ioTypeName] : null,
      accountSetsTemplate: props.accountSetsTemplate,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        loadList();
        layer.close(layerId);
      }
    })
  });
}

const doTrash = (ioTypeName) => {
  confirm({
    content: `确认删除${ioTypeName}凭证模板?`,
    onConfirm() {
      const loadId = layer.load(3);
      CashierIoType.templateDelete(props.accountSetsTemplate.id, templateList.value[ioTypeName].map(val => val.id)).then(() => {
        loadList();
      }).finally(() => layer.close(loadId))
    }
  })
}

watch(type, () => loadList())
</script>

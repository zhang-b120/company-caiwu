<template>
  <div class="modal-column">
    <div class="flex-1 p-16px">
      <Form mode="block">
        <FormItem label="数据来源">
          <Select v-model="templateId" :datas="templateList"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <button class="h-btn" :loading="loading" @click="$emit('close')">取消</button>
      <Button :disabled="!templateId" color="primary" :loading="loading" @click="doCopy" icon="fa fa-copy">确认复制</Button>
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
 * <li>Creation    : 2022年11月16日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "ReportCopy"
}
</script>

<script setup>
import {ref, toRefs} from "vue";
import {confirm} from "heyui.ext";
import {Template, TemplateItems} from "@/api/Report";

const props = defineProps(['template']);
const emits = defineEmits(['success']);
const {template} = toRefs(props);

const loading = ref(false)
const templateList = ref([])
const templateId = ref(null)

Template.listByKey(template.value.templateKey, template.value.id).then(({data}) => {
  templateList.value = data;
})

const doCopy = () => {
  confirm({
    content: "确认要复制当前配置？<br> 复制成功后将会覆盖现有配置，请悉知~",
    async: true,
    onConfirm(resolve) {
      TemplateItems.copy(templateId.value, template.value.id).then(() => {
        resolve(true)
        emits('success')
      }).catch(() => resolve(false));
    }
  })
}
</script>

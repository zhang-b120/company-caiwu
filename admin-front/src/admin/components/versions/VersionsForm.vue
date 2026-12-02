<template>
  <div class="modal-column">
    <div class="p-16px flex-1">
      <Form ref="form" mode="block" :model="formData" >
        <FormItem label="版本号" prop="versionName" required>
          <Input type="text" v-model="formData.versionName"/>
        </FormItem>
        <FormItem label="上线时间" prop="publishDate" required>
          <div class="flex items-center">
            <DatePicker v-model="formData.publishDate" :clearable="false"/>
          </div>
        </FormItem>
        <FormItem label="版本内容" prop="content" required>
          <Textarea placeholder="请输入该版本内容" v-model="formData.content" v-autosize rows="9" style="width: 100%;"></Textarea>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn justify-between">
      <Button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</Button>
      <Button :loading="loading" @click="onSave" color="primary" icon="fa fa-save">保 存</Button>
    </div>
  </div>
</template>
<script>
export default {
  name: "VersionsForm",
  props:{
    id: ''
  }
}
</script>
<script setup>
import {defineEmits, defineProps, onMounted, reactive, ref} from "vue";
import {message} from "heyui.ext";
import Versions from "@/api/Versions";
import {CopyObj} from "@/js/utils";

const emit = defineEmits(['close', 'success'])
const props = defineProps(['id'])

const form = ref(null);
const loading = ref(false);
const formData = reactive({
  id: null,
  adminId: null,
  versionName:'',
  content: '',
  publishDate:null,
  createDate:null,
})

const onSave = () => {
  const validResult = form.value.valid();
  if (validResult.result) {
    loading.value = true;
    Versions.save(formData).then(() => {
      message("保存成功~")
      emit('success')
    }).finally(() => loading.value = false)
  }
}

onMounted(()=> {
      if (props.id){
        Versions.load(props.id).then(({data}) => {
          CopyObj(formData, data)
          formData.value = data.vars;
          console.log(formData.value)
        })
      }
    }
)
</script>
<style scoped lang="less">

</style>
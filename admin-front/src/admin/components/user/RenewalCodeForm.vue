<template>
  <div class="modal-column">
    <div class="p-16px flex-1">
      <Form ref="form" mode="block" :model="formData" :rules="{}">
        <FormItem label="类型" prop="month">
          <Radio :datas="[{key:'astNum',title:'账套数'},{key:'astMonth',title:'账套期限'}]" v-model="formData.type"/>
        </FormItem>
        <FormItem :label="formData.type==='astMonth'?'续订月数':'账套数'" prop="month" required>
          <div class="h-input-group">
            <NumberInput v-model.number="formData.month" :min="1" :max="formData.type === 'astMonth'?600:10000"/>
            <span class="h-input-addon">个{{ formData.type === 'astMonth' ? '月' : '' }}</span>
          </div>
          <div class="mt-8px gray-color" v-if="formData.type==='astMonth'">给应用账套增加<b class="red-color">{{ formData.month }}个月</b>使用时长</div>
          <div class="mt-8px gray-color" v-else>在用户现有账套数上多增加 <b class="red-color">{{ formData.month }}个</b> 可创建账套数</div>
        </FormItem>
        <FormItem label="生成数量" prop="num" required>
          <NumberInput v-model.number="formData.num"/>
        </FormItem>
        <FormItem label="投放渠道" prop="channel">
          <Input v-model="formData.channel"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button :loading="loading" @click="$emit('close')" icon="fa fa-close">关 闭</Button>
      <Button :loading="loading" @click="onSave" color="primary" icon="fa fa-save">生 成</Button>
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
  name: "RenewalCodeForm"
}
</script>

<script setup>
import {reactive, ref, defineEmits} from "vue";
import {message} from "heyui.ext";
import Renewal from "@/api/Renewal";

const emit = defineEmits(['close', 'success'])

const loading = ref(false);
const form = ref(null);

const formData = reactive({
  type: 'astMonth',
  num: 10,
  month: 3,
  channel: null,
})

const onSave = () => {
  const validResult = form.value.valid();
  if (validResult.result) {
    loading.value = true;
    Renewal.generate(formData).then(() => {
      message("生成成功~")
      emit('success')
    }).finally(() => loading.value = false)
  }
}

</script>

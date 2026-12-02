<template>
  <div class="flex flex-column">
    <div class=" p-16px flex items-center">
      <span>科目编码设置：4</span>
      <span class="mx-16px">-</span>
      <Select v-model="codeLen[1]" :datas="lenData" :deletable="false"/>
      <span class="mx-16px">-</span>
      <Select v-model="codeLen[2]" :datas="lenData" :deletable="false"/>
      <span class="mx-16px">-</span>
      <Select v-model="codeLen[3]" :datas="lenData2" :deletable="false"/>
    </div>
    <div class="text-center">
      <Button @click="$emit('close')" :loading="loading">取消</Button>
      <Button color="green" @click="saveEncoding" :loading="loading">保存</Button>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月23日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import SubjectTemplate from "@/api/AccountSetTemplate";

export default {
  name: "EncodingSet",
  props: {
    template: Object
  },
  data() {
    return {
      loading: false,
      codeLen: [4, 2, 2, 2],
      lenData: [2, 3, 4],
      lenData2: [1, 2, 3, 4],
    }
  },
  methods: {
    saveEncoding() {
      this.loading = true;
      SubjectTemplate.updateEncoding(this.template.id, this.codeLen).then(() => {
        this.$emit('success', this.codeLen);
      }).finally(() => this.loading = false)
    }
  },
  created() {
    this.codeLen = this.template.encoding
  }
}
</script>

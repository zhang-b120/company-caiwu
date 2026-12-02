<template>
  <div class="modal-column">
    <div class="flex-1 p-20px">
      <Form ref="form" :model="form" :rules="{}" mode="block">
        <FormItem label="名称" prop="title" required>
          <Input type="text" v-model="form.title"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button @click="$emit('close')">取消</Button>
      <Button color="green" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</Button>
    </div>
  </div>
</template>

<script>
import {SettlementType} from "@/api/InitData";
import {CopyObj} from "@/js/utils";

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年08月08日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "SettlementTypeForm",
  props: {
    entity: Object,
    accountSetsId: String,
  },
  data() {
    return {
      loading: false,
      form: {
        id: null,
        title: null,
        accountSetsId: this.accountSetsId,
      },
    }
  },
  methods: {
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        SettlementType.save(this.form).then(() => {
          this.$emit('success');
        }).finally(() => {
          this.loading = false;
        })
      }
    }
  },
  created() {
    CopyObj(this.form, this.entity);
    if (!this.entity) {
      this.form.code = this.nextCode;
    }
  }
}
</script>

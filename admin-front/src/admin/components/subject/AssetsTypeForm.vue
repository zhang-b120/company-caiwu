<template>
  <div class="modal-column">
    <div class="flex-1 p-20px">
      <Form ref="form" :model="form" :rules="{}" labelWidth="150" mode="twocolumn">
        <FormItem label="编码" prop="code" required>
          <Input type="text" v-model="form.code"/>
        </FormItem>
        <FormItem label="名称" prop="name" required>
          <Input type="text" v-model="form.name"/>
        </FormItem>
        <FormItem label="折旧方法" prop="depreciationMethod" required>
          <Select v-model="form.depreciationMethod" :deletable="false" :datas="depreciationMethods"></Select>
        </FormItem>
        <FormItem label="使用期限" prop="useMonth" required>
          <Input type="text" v-model="form.useMonth"/>
        </FormItem>
        <FormItem label="残值率" prop="residualRate" required>
          <Input type="text" v-model.number="form.residualRate"/>
        </FormItem>
        <FormItem label="固定资产科目" prop="costAccount" required>
          <Select :datas="subjectList" :deletable="false" keyName="id" titleName="fullName" filterable v-model="form.costAccount" :filter="filter">
            <template v-slot:item="{ item }">
              {{ item.code }} {{ item.fullName }}
            </template>
          </Select>
        </FormItem>
        <FormItem label="累计折旧科目" prop="depreciationAccount" required>
          <Select :datas="subjectList" :deletable="false" keyName="id" titleName="fullName" filterable v-model="form.depreciationAccount" :filter="filter">
            <template v-slot:item="{ item }">
              {{ item.code }} {{ item.fullName }}
            </template>
          </Select>
        </FormItem>
        <FormItem label="备注" prop="remark">
          <Input type="text" v-model="form.remark"/>
        </FormItem>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button @click="$emit('close')">取消</Button>
      <Button color="primary" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</Button>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月26日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {AssetsType} from "@/api/InitData";
import {CopyObj} from "@/js/utils";
import SubjectTemplate from "@/api/AccountSetTemplate";

export default {
  name: "AssetsTypeForm",
  props: {
    type: String,
    nextCode: String,
    entity: Object,
    accountSetsTemplate: Object,
  },
  data() {
    return {
      loading: false,
      depreciationMethods: ['平均年限法', '不折旧'],
      form: {
        id: null,
        code: null,
        name: null,
        accountSetsId: this.accountSetsTemplate.id,
        depreciationMethod: 0,
        useMonth: null,
        residualRate: null,
        costAccount: null,
        depreciationAccount: null,
      },
      subjectList: []
    }
  },
  methods: {
    filter(item, val) {
      return item.code.indexOf(val) !== -1 || item.fullName.indexOf(val) !== -1 || item.mnemonicCode.indexOf(val) !== -1;
    },
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        AssetsType.save(this.form).then(() => {
          this.$emit('success');
        }).finally(() => {
          this.loading = false;
        })
      }
    }
  },
  created() {
    SubjectTemplate.items(this.accountSetsTemplate.id).then(({data}) => {
      this.subjectList = data || [];
    })

    CopyObj(this.form, this.entity);
    if (!this.entity) {
      this.form.code = this.nextCode;
    }
  }
}
</script>

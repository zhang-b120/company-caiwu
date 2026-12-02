<template>
  <div class="mx-20px mt-20px">
    <Button color="primary" @click="showForm=true">新增</Button>
  </div>
  <div class="h-panel-body">
    <vxe-table :data="datas" :border="true">
      <vxe-column title="币别" field="code"></vxe-column>
      <vxe-column title="名称" field="name"></vxe-column>
      <vxe-column title="汇率" field="exchangeRate"></vxe-column>
      <vxe-column title="是否本位币">
        <template #default="{row}">
          {{ row.localCurrency ? '是' : '否' }}
        </template>
      </vxe-column>
      <vxe-column title="操作" :width="100" align="center">
        <template #default="{row}">
          <div class="actions">
            <span @click="edit(row)">编辑</span>
            <span @click="remove(row)">删除</span>
          </div>
        </template>
      </vxe-column>
    </vxe-table>
  </div>
  <Modal v-model="showForm" hasCloseIcon>
    <template #header>币别设置</template>
    <Form ref="form" :labelWidth="100" :model="form" :rules="validationRules">
      <FormItem label="币别" prop="code">
        <Input type="text" v-model="form.code" @input="checkCode" maxlength="3"/>
      </FormItem>
      <FormItem label="名称" prop="name">
        <Input type="text" v-model="form.name"/>
      </FormItem>
      <FormItem label="汇率" prop="exchangeRate">
        <NumberInput v-model="form.exchangeRate"></NumberInput>
      </FormItem>
      <FormItem label="本币为" prop="localCurrency">
        <Radio dict="defaultRadios" v-model="form.localCurrency"></Radio>
      </FormItem>
    </Form>
    <div class="text-center w-500px">
      <Button color="green" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</Button>
      <Button @click="showForm=false" :loading="loading">取消</Button>
    </div>
  </Modal>
</template>

<script>
import {Currency} from "@/api/InitData";
import {confirm} from "heyui.ext";

const emptyForm = {
  "id": null,
  "code": "",
  "name": "",
  "exchangeRate": "",
  "localCurrency": false,
};

export default {
  name: 'Currency',
  props: {
    accountSetsTemplate: Object,
  },
  data() {
    return {
      datas: [],
      form: Object.assign({
        accountSetsId: this.accountSetsTemplate.id,
      }, emptyForm),
      validationRules: {
        required: ["code", "name", "exchangeRate"],
        rules: {
          code: {
            maxLen: 3,
            minLen: 3,
            valid: {
              pattern: /^[A-Z]{3}$/,
              message: '需为三位的大写英文字母'
            }
          }
        }
      },
      showForm: false,
      loading: false
    };
  },
  watch: {
    showForm(val) {
      if (!val) {
        this.reset();
      }
    }
  },
  methods: {
    loadList() {
      Currency.list(this.accountSetsTemplate.id).then(({data}) => {
        this.datas = data || [];
      })
    },
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        Currency.save(this.form).then(() => {
          this.loadList();
          this.showForm = false;
          this.loading = false;
        }).catch(() => {
          this.loading = false;
        })
      }
    },
    reset() {
      this.form = Object.assign({
        accountSetsId: this.accountSetsTemplate.id
      }, emptyForm)
    },
    remove(data) {
      confirm({
        content: "确认删除?",
        onConfirm: () => {
          Currency.delete(this.accountSetsTemplate.id, data.id).then(() => {
            this.loadList();
          })
        }
      })
    },
    edit(data) {
      this.form = Object.assign({}, data)
      this.showForm = true;
    },
    checkCode() {
      this.form.code = this.form.code.toUpperCase();
    }
  },
  mounted() {
    this.loadList();
  }
};
</script>

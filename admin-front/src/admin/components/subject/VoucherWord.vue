<template>
  <div class="mx-20px mt-20px">
    <Button color="primary" @click="showForm=true">新增凭证字</Button>
  </div>
  <div class="h-panel-body">
    <vxe-table :data="datas" :border="true">
      <vxe-column title="凭证字" field="word"></vxe-column>
      <vxe-column title="打印标题" field="printTitle" :width="120"></vxe-column>
      <vxe-column title="是否默认" :width="100">
        <template #default="{row}">
          {{ row.isDefault ? '是' : '否' }}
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
    <template #header>凭证字设置</template>
    <Form ref="form" :labelWidth="100" :model="form" :rules="validationRules">
      <FormItem label="凭证字" prop="word">
        <Input type="text" v-model="form.word"/>
      </FormItem>
      <FormItem label="打印标题" prop="printTitle">
        <Input type="text" v-model="form.printTitle"/>
      </FormItem>
      <FormItem label="是否默认" prop="isDefault">
        <Radio v-model="form.isDefault" dict="defaultRadios"></Radio>
      </FormItem>
    </Form>
    <div class="text-center w-500px">
      <Button color="green" @click="submit" :loading="loading">{{ form.id ? '更新' : '保存' }}</Button>
      <Button @click="showForm=false">取消</Button>
    </div>
  </Modal>
</template>

<script>
import {VoucherWord} from "@/api/InitData";
import {confirm} from "heyui.ext";

const emptyForm = {
  "id": null,
  "word": "",
  "printTitle": "",
  "isDefault": 0,
};

export default {
  name: 'VoucherWord',
  props: {
    accountSetsTemplate: Object,
  },
  data() {
    return {
      datas: [],
      form: Object.assign({
        accountSetsId: this.accountSetsTemplate.id
      }, emptyForm),
      validationRules: {
        required: ["word", "printTitle", "isDefault"]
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
      VoucherWord.list(this.accountSetsTemplate.id).then(({data}) => {
        this.datas = data || [];
      })
    },
    submit() {
      let validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        VoucherWord.save(this.form).then(() => {
          this.loadList();
          this.showForm = false;
          this.loading = false;
        }).catch(() => {
          this.loading = false;
        })
      }
    },
    reset() {
      this.form = Object.assign({accountSetsId: this.accountSetsTemplate.id}, emptyForm)
    },
    remove(data) {
      confirm({
        content: "确认删除?",
        onConfirm: () => {
          VoucherWord.delete(data.id).then(() => {
            this.loadList();
          })
        }
      })
    },
    edit(data) {
      this.form = Object.assign({}, data)
      this.showForm = true;
    }
  },
  mounted() {
    this.loadList();
  }
};
</script>

<template>
  <div class="modal-column">
    <div class="flex-1 p-16px">
      <Form mode="block" ref="templateItemForm" :model="templateItemForm" :rules="{}">
        <FormItem label="上级项目" prop="parentId">
          <Select v-model="templateItemForm.parentId" filterable :datas="templateItemsData"/>
        </FormItem>
        <FormItem label="行名称" prop="title" required>
          <div class="h-input-group">
            <div class="flex-1"><Input v-model="templateItemForm.title" type="text"/></div>
            <span class="h-input-addon">
                <Checkbox v-model="templateItemForm.isClassified">归类项</Checkbox>
              </span>
          </div>
        </FormItem>
        <div class="inline-form-item">
          <FormItem label="行类型" prop="itemType" required>
            <Checkbox v-model="templateItemForm.itemType" :datas="[ '常规', '重分类']"/>
          </FormItem>
          <FormItem label="显示位置" prop="pos" required>
            <vxe-input type="integer" :min="0" v-model.number="templateItemForm.pos"/>
          </FormItem>
          <FormItem label="行号" prop="rowNum">
            <vxe-input type="integer" :min="1" v-model.number="templateItemForm.rowNum"/>
          </FormItem>
        </div>
        <div class="inline-form-item">
          <FormItem label="名称加粗" prop="isBolder">
            <Radio v-model="templateItemForm.isBolder" dict="defaultRadios"></Radio>
          </FormItem>
          <FormItem label="是否折叠" prop="isFolding">
            <Radio v-model="templateItemForm.isFolding" dict="defaultRadios"></Radio>
          </FormItem>
          <FormItem label="是否允许用户编辑公式" prop="editFormulas">
            <Radio v-model="templateItemForm.editFormulas" dict="defaultRadios"></Radio>
          </FormItem>
        </div>
      </Form>
    </div>
    <div class="modal-column-btn">
      <Button :loading="loading" @click="$emit('close')">取消</Button>
      <Button color="primary" :loading="loading" @click="addItem">保存</Button>
    </div>
  </div>
</template>
<script>
import {TemplateItems} from "@/api/Report";
import {CopyObj} from "@/js/utils";

export default {
  name: 'TemplateItemModal',
  props: {
    template: Object,
    parent: Object,
    org: Object,
    accountSetsTemplate: Object,
    templateItems: Array
  },
  data() {
    return {
      loading: false,
      templateItemModel: false,
      templateItemForm: {
        title: '',
        parentId: null,
        isClassified: false,
        itemType: ['常规'],
        type: 0,
        isBolder: false,
        isFolding: false,
        editFormulas: true,
        pos: 1,
        rowNum: null,
        id: null,
        level: 1
      }
    }
  },
  watch: {
    'templateItemForm.parentId'(value) {
      if (value) {
        let parent = this.templateItems.find(val => val.id === value);
        this.templateItemForm.level = parent ? parent.level + 1 : 0;
      }
    }
  },
  computed: {
    templateItemsData() {
      return this.templateItems.filter(val => !this.org || val.id !== this.org.id).map(val => {
        return {
          key: val.id,
          title: val.title,
        }
      })
    }
  },
  methods: {
    addItem() {
      let validResult = this.$refs.templateItemForm.valid();
      if (validResult.result) {
        this.loading = true;
        TemplateItems.save(this.accountSetsTemplate.id, Object.assign(this.templateItemForm, {templateId: this.template.id})).then(() => {
          this.$emit("success");
        }).finally(() => {
          this.loading = false;
        });
      }
    }
  },
  created() {
    CopyObj(this.templateItemForm, this.org)
    if (this.parent && !this.org) {
      this.templateItemForm.parentId = this.parent.id;
    }
  }
}
</script>

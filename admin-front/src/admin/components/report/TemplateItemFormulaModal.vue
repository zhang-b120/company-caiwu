<template>
  <div class="modal-column">
    <div class="flex-1">
      <div class="p-16px h-400px">
        <vxe-table ref="formulaTable"
                   height="auto"
                   class="margin-top"
                   :edit-rules="editRules"
                   :data="formulas" border :row-config="{height:50}">
          <vxe-column width="40" align="center">
            <template #header>
              <i @click="addItem" class="fa fa-plus text-hover"></i>
            </template>
            <template #default="{$rowIndex}">
              <i @click="removeItem($rowIndex)" class="fa fa-trash red-color text-hover"></i>
            </template>
          </vxe-column>
          <vxe-column title="取数方式" width="110">
            <template #default="{row}">
              <Select @change="sourceChange(row)" :datas="{'SUBJECTS':'科目','DATA_ITEMS':'数据项'}" v-model="row.source" :deletable="false"/>
            </template>
          </vxe-column>
          <vxe-column title="项目名称" field="fromTag" :edit-render="{}">
            <template #default="{row}">
              <div v-if="row.source === 'SUBJECTS'" class="flex-1">
                <Select placeholder="请选择科目" v-model="row.fromTag" :datas="subjectList" keyName="id" titleName="fullName" :deletable="false" :filter="filter">
                  <template #show="{value}">{{ value.code }} - {{ value.fullName }}</template>
                  <template #item="{item}">{{ item.code }} - {{ item.fullName }}</template>
                </Select>
              </div>
              <div v-else class="flex-1">
                <Select placeholder="请选择数据项" v-model="row.fromTag" :datas="templateItemsData" filterable :deletable="false"></Select>
              </div>
            </template>
          </vxe-column>
          <vxe-column title="运算符号" :width="100" field="calculation" align="center">
            <template #default="{row}">
              <Select class="flex-1" v-model="row.calculation" dict="operation" placeholder="运算符号" :deletable="false"/>
            </template>
          </vxe-column>
          <vxe-column title="取数规则" :width="160" field="accessRules" align="center" :edit-render="{}">
            <template #default="{row}">
              <Select v-if="row.source==='SUBJECTS'" v-model="row.accessRules" placeholder="取数规则" :datas="accessRules" :deletable="false"/>
            </template>
          </vxe-column>
          <vxe-column :width="120" align="center">
            <template #default="{row,$rowIndex}">
              <div class="actions">
                <span @click="upGo($rowIndex)"> <i class="fa fa-angle-up"></i> 上移</span>
                <span @click="downGo($rowIndex)"> <i class="fa fa-angle-down"></i> 下移</span>
              </div>
            </template>
          </vxe-column>
        </vxe-table>
      </div>
    </div>
    <div class="modal-column-btn">
      <vxe-button :loading="loading" @click="$emit('close')">取消</vxe-button>
      <vxe-button status="primary" :loading="loading" @click="save">保存</vxe-button>
    </div>
  </div>
</template>

<script>
import {clone} from "xe-utils";
import {TemplateItems} from "@/api/Report";
import {heyuiConfig} from "heyui.ext";

export default {
  name: "TemplateItemFormulaModal",
  props: {
    templateItems: Array,
    subjectList: Array,
    templateItem: Object,
    template: Object,
    accountSetsTemplate: Object,
    itemsMap: Object,
    subjectMap: Object
  },
  data() {
    return {
      showModal: false,
      loading: false,
      type: '0',
      kmFiler: '',
      subjectSelect: [],
      form: {
        fromTag: null,
        calculation: '+',
        accessRules: null,
        source: 'SUBJECTS',
      },
      formulas: [],
      editRules: {
        fromTag: [{required: true, message: '请选择项目'}]
      }
    }
  },
  computed: {
    templateItemsData() {
      let map = [];
      this.templateItems.forEach(value => {
        if (!value.isClassified) {
          map.push({key: value.id, title: value.title + "(" + value.itemType.join("/") + ")"})
        }
      });
      return map;
    },
    accessRules() {
      if (['lr', 'zcfz', 'xjll'].includes(this.template.templateKey)) {
        return heyuiConfig.getDict(this.template.templateKey + "AccessRules")
      } else {
        return heyuiConfig.getDict("accessRules")
      }
    }
  },
  methods: {
    sourceChange(row) {
      row.fromTag = null;
    },
    save() {
      this.$refs.formulaTable.validate(true).then((d) => {
        if (!d) {
          this.loading = false;
          TemplateItems.formula(this.accountSetsTemplate.id, {
            formulas: this.formulas,
            id: this.templateItem.id
          }).then(() => {
            this.$emit('success');
          }).finally(() => {
            this.loading = false;
          });
        }
      });
    },
    addItem() {
      this.formulas.push({
        fromTag: null,
        calculation: '+',
        accessRules: null,
        source: 'SUBJECTS',
      })
    },
    removeItem(idx) {
      this.formulas.splice(idx, 1)
      this.$refs.formulaTable.reloadData(this.formulas);
    },
    filter(item, val) {
      return item.code.indexOf(val) !== -1 || item.name.indexOf(val) !== -1 || item.mnemonicCode.indexOf(val) !== -1;
    },
    upGo(index) {
      console.log(index)
      if (index !== 0) {
        this.formulas[index] = this.formulas.splice(index - 1, 1, this.formulas[index])[0];
      } else {
        this.formulas.push(this.formulas.shift());
      }
      this.$refs.formulaTable.reloadData(this.formulas);
    },
    downGo(index) {
      if (index !== this.formulas.length - 1) {
        this.formulas[index] = this.formulas.splice(index + 1, 1, this.formulas[index])[0];
      } else {
        this.formulas.unshift(this.formulas.splice(index, 1)[0]);
      }
      this.$refs.formulaTable.reloadData(this.formulas);
    }
  },
  created() {
    this.formulas = clone(this.templateItem.formulas || [], true);
  }
}
</script>

<template>
  <div class="flex h-full p-8px">
    <div class="w-400px bg-white-color flex flex-column">
      <div class="bg-gray2-color p-8px flex justify-between items-center">
        <vxe-button icon="fa fa-plus" status="primary" @click="showReportForm()">新增报表</vxe-button>
      </div>
      <div class="flex-1">
        <vxe-table :data="templateList"
                   border
                   :row-config="{isCurrent:true,isHover:true}"
                   height="auto"
                   @current-change="onCurrentChange"
                   show-overflow>
          <vxe-column field="pos" align="center" width="30"/>
          <vxe-column field="name" title="报表名称" width="130">
            <template #default="{row}">
              {{ row.name }}
            </template>
          </vxe-column>
          <vxe-column field="templateKey" title="报表标识"/>
          <vxe-column field="dimensions" title="报表维度" :formatter="dimensionsFormatter"/>
          <vxe-column field="id" title="操作" align="center" width="70">
            <template #default="{row}">
              <span class="text-hover primary-color" @click.stop="showReportForm(row)" v-if="!row.isDefault">
                <i class="fa fa-edit"></i>
              </span>
              <span class="text-hover red-color ml-8px" @click.stop="removeReport(row)" v-if="!row.isDefault">
                <i class="fa fa-trash"></i>
              </span>
            </template>
          </vxe-column>
        </vxe-table>
      </div>
    </div>
    <div class="w-759px flex flex-column ml-8px">
      <div class="bg-gray2-color p-8px flex justify-between items-center">
        <div class="primary-color font-bold">{{ template.name }}</div>
        <div>
          <!--					<vxe-button icon="fa fa-copy" @click="showCopy()">复制配置</vxe-button>-->
          <vxe-button icon="fa fa-plus" status="primary" @click="showForm()">添加数据项</vxe-button>
        </div>
      </div>
      <div class="flex-1" style="height: 0px">
        <vxe-table
            border
            ref="itemsTable"
            :data="templateItemsList"
            :tree-config="{transform:true}"
            height="auto"
            show-overflow highlight-current-row>
          <vxe-column field="title" title="数据项" tree-node width="230">
            <template #default="{row}">
              <span :class="{'font-bold':row.isBolder}">{{ row.title }}</span>
            </template>
          </vxe-column>
          <vxe-column field="formulas" title="公式">
            <template #default="{row}">
              {{ viewFormulas(row.formulas) }}
            </template>
          </vxe-column>
          <vxe-column field="pos" title="位置" width="50" align="center"/>
          <vxe-column field="rowNum" title="行号" width="50" align="center"/>
          <vxe-column field="itemType" title="类型" width="90"/>
          <vxe-column field="id" title="操作" width="160" align="center">
            <template #default="{row}">
              <div class="actions">
                <span @click="showForm(row)">添加</span>
                <span @click="showForm({id:row.parentId},row)">编辑</span>
                <span v-if="!row.isClassified" @click="showFormulaModal(row)">公式</span>
                <span @click="remove(row)">删除</span>
              </div>
            </template>
          </vxe-column>
        </vxe-table>
      </div>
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
 * <li>Creation    : 2022年11月15日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "Report"
}
</script>
<script setup>
import {Template, TemplateItems} from "@/api/Report";
import {ref, watch, nextTick, toRefs, h} from "vue";
import {confirm} from "heyui.ext";
import {layer} from "@layui/layer-vue";
import TemplateItemModal from "@admin/components/report/TemplateItemModal";
import TemplateItemFormulaModal from "@admin/components/report/TemplateItemFormulaModal";
import SubjectTemplate from "@/api/AccountSetTemplate";
import ReportCopy from "@admin/components/report/ReportCopy";
import ReportForm from "@admin/components/report/ReportForm";

const props = defineProps(['accountSetsTemplate']);

const {accountSetsTemplate} = toRefs(props);

const templateList = ref([])
const templateItemsList = ref([])
const template = ref({})
const itemsTable = ref(null)
const subjectMap = ref({})
const itemsMap = ref({})

const loadTemplate = () => {
  Template.list(accountSetsTemplate.value.id, accountSetsTemplate.value.accountStandard, accountSetsTemplate.value.vatType).then(({data}) => {
    templateList.value = data;
    template.value = data[0] || {};
  })
}
loadTemplate();
const loadTemplateItems = () => {
  TemplateItems.list(accountSetsTemplate.value.id, template.value.id).then(({data}) => {
    templateItemsList.value = data;
    data.forEach(item => {
      if (!item.isClassified) {
        itemsMap.value[item.id] = item;
      }
    })
    nextTick(() => {
      itemsTable.value.setAllTreeExpand(true)
    })
  })
}

const onCurrentChange = ({row}) => {
  template.value = row;
}

watch(template, (val) => {
  if (val && val.id) {
    loadTemplateItems();
  }
})

const showForm = (parent = null, org = null) => {
  let layerId = layer.open({
    title: "数据项信息",
    shadeClose: false,
    closeBtn: false,
    zIndex: 999,
    area: ['600px', 'auto'],
    content: h(TemplateItemModal, {
      parent, org,
      template: template.value,
      templateItems: templateItemsList.value,
      accountSetsTemplate: accountSetsTemplate.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        loadTemplateItems();
        layer.close(layerId);
      }
    })
  });
}

const showFormulaModal = (item) => {
  let layerId = layer.open({
    title: `编辑公式 - ${item.title}`,
    shadeClose: false,
    closeBtn: false,
    zIndex: 999,
    area: ['1200px', 'auto'],
    content: h(TemplateItemFormulaModal, {
      templateItem: item,
      type: template.value.type,
      templateItems: templateItemsList.value,
      template: template.value,
      accountSetsTemplate: accountSetsTemplate.value,
      itemsMap: itemsMap.value,
      subjectMap: subjectMap.value,
      subjectList: subjectList.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        loadTemplateItems();
        layer.close(layerId);
      }
    })
  });
}

const remove = (row) => {
  confirm({
    content: "确认删除?",
    async: true,
    onConfirm(resolve) {
      TemplateItems.delete(accountSetsTemplate.value.id, row.id).then(() => {
        loadTemplate();
        resolve(true);
      }).catch(() => resolve(false));
    }
  })
}
const subjectList = ref([])
SubjectTemplate.items(accountSetsTemplate.value.id).then(({data}) => {
  subjectList.value = data;
  let map = {};
  data.forEach(value => {
    map[value.id] = value;
  });
  subjectMap.value = map;
});

const viewFormulas = (formulas) => {
  if (formulas && formulas.length) {
    return formulas.map(val => {
      if (val.source === 'SUBJECTS') {
        const accessRules = val.accessRules;
        if (subjectMap.value[val.fromTag]) {
          return `${val.calculation}(${subjectMap.value[val.fromTag].fullName}:${accessRules})`;
        }
        return val.calculation + " ()";
      } else {
        if (itemsMap.value[val.fromTag]) {
          return val.calculation + " (" + itemsMap.value[val.fromTag].title + ")";
        }
        return val.calculation + " ()";
      }
    }).join("")
  }
  return "";
}
const dimensions = {TERM: "期间", QUARTER: "季度", YEAR: "年度"};
const dimensionsFormatter = ({cellValue}) => {
  return cellValue.map(val => dimensions[val]).join(",")
}


const showCopy = () => {
  let layerId = layer.open({
    title: "配置复制",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['450px', 'auto'],
    content: h(ReportCopy, {
      template: template.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        loadTemplateItems();
        layer.close(layerId);
      }
    })
  });
}

const showReportForm = (entity = null) => {
  let layerId = layer.open({
    title: "报表信息",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['700px', '600px'],
    content: h(ReportForm, {
      entity, accountSetsTemplate: accountSetsTemplate.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
        loadTemplate();
      }
    })
  });
}

const removeReport = (entity) => {
  confirm({
    title: "操作提示",
    content: `确认要删除报表 <b class="red-color">${entity.name}</b>  ?`,
    async: true,
    onConfirm(resolve) {
      Template.delete(accountSetsTemplate.value.id, entity.id).then(() => {
        resolve(true)
        loadTemplate();
      }).catch(() => resolve(false))
    }
  })
}
</script>

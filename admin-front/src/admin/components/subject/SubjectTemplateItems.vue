<template>
  <div class="modal-column">
    <Tabs class="px-20px" :datas="tabs" v-model="selected" @change="change"/>
    <div class="px-16px pt-16px">
      <span class="dark4-color">*提示：按 Ctrl + F 键并输入科目编码或者科目名称可以查找科目。</span>
      <div class="pull-right">
        <Button @click="showForm()" color="primary">新增科目</Button>
        <Button @click="encodingSetting">编码设置</Button>
        <Button :loading="loading" @click="doUpload">
          <input ref="file" type="file" accept="application/vnd.ms-excel" style="display: none" @change="fileChange($event)"/>
          导入
        </Button>
      </div>
    </div>
    <div class="flex-1 p-16px">
      <vxe-table height="auto" ref="subjectTable"
                 :row-config="{keyField:'id'}"
                 highlight-current-row
                 :data="datas" border
                 :loading="loading"
                 :tree-config="{transform: true, rowField: 'id', parentField: 'parentId'}">
        <vxe-column title="科目编码" tree-node>
          <template #default="{row}">
            <span :style="{paddingLeft:(row.level-1)*15+'px'}">{{ row.code }}</span>
          </template>
        </vxe-column>
        <vxe-column title="科目名称" field="name">
          <template #default="{row}">
            {{ row.name }} <span v-if="row.cash" class="text-10px green-color">[现金]</span>
          </template>
        </vxe-column>
        <vxe-column title="助记码" field="mnemonicCode"></vxe-column>
        <vxe-column title="余额方向" field="balanceDirection" align="center" :width="100"></vxe-column>
        <vxe-column title="数量核算" v-if="showUnit" prop="unit" align="center" :width="100"></vxe-column>
        <vxe-column title="辅助核算" v-if="showAssistAccounting">
          <template #default="{row:{auxiliaryAccounting}}">
            {{ auxiliaryAccounting ? JSON.parse(auxiliaryAccounting).map(val => val.name).join(',') : '' }}
          </template>
        </vxe-column>
        <vxe-column title="状态" align="center" :width="100">
          <template #default="{row}">
            {{ row.status ? "正常" : "不可用" }}
          </template>
        </vxe-column>
        <vxe-column title="操作" :width="150" align="center">
          <template #default="{row}">
            <div class="actions">
              <span @click="showForm(null,row)" v-if="row.level <= 3">新增</span>
              <span @click="showForm(row)">编辑</span>
              <span @click="remove(row)">删除</span>
            </div>
          </template>
        </vxe-column>
      </vxe-table>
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
 * <li>Creation    : 2022年10月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "SubjectTemplateItems"
}
</script>
<script setup>
import {h, ref, toRefs, nextTick} from "vue";
import {layer} from "@layui/layer-vue";
import EncodingSet from "@/admin/components/subject/EncodingSet";
import SubjectTemplate from "@/api/AccountSetTemplate";
import {message, confirm} from "heyui.ext";
import SubjectForm from "@/admin/components/subject/SubjectForm";

const props = defineProps(['template']);

const {template} = toRefs(props)


const tabs = ref(props.template.subjectCategoryDisplay)

const selected = ref(tabs.value[0])

const subjectTable = ref(null)
const datas = ref([])
const loading = ref(false)
const showUnit = ref(false)
const showAssistAccounting = ref(false)
const file = ref(null);
const lastCode = ref(null);

const loadList = () => {
  loading.value = true;
  SubjectTemplate.items(template.value.id, selected.value).then(({data}) => {
    datas.value = data;
    nextTick(() => {
      subjectTable.value.setAllTreeExpand(true);

      if (lastCode.value) {
        nextTick(() => {
          subjectTable.value.scrollToRow(subjectTable.value.getRowById(lastCode.value));
        })
      }
    })
  }).finally(() => loading.value = false)
}

loadList();

const encodingSetting = () => {
  let layerId = layer.open({
    title: template.value.title + "科目编码规则",
    shadeClose: false,
    zIndex: 99,
    area: ['500px', 'auto'],
    content: h(EncodingSet, {
      template: template.value,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: (encoding) => {
        template.value.encoding = encoding;
        loadList();
        layer.close(layerId);
      }
    })
  });
}

const doUpload = () => {
  file.value.click();
}

const fileChange = () => {
  if (file.value.files.length) {
    let formData = new FormData();
    formData.append('file', file.value.files[0]);
    loading.value = true;
    SubjectTemplate.import(template.value.id, formData).then(({data}) => {
      message("亲,导入成功~");
      loadList();
    }).finally(() => {
      loading.value = false;
      file.value.value = "";
    });
  }
}

const showForm = (subject = null, parent = null) => {
  if (subject) {
    parent = subjectTable.value.getParentRow(subject);
  }
  let maxCode;
  if (!parent) {
    let map = datas.value.filter(value => !value.parentId).map(value => value.code);
    maxCode = map[map.length - 1];
  }
  lastCode.value = null;

  let layerId = layer.open({
    title: "科目信息",
    shadeClose: false,
    zIndex: 99,
    area: ['800px', 'auto'],
    content: h(SubjectForm, {
      maxCode, subject, parent,
      type: selected.value,
      template: template.value,
      encoding: template.value.encoding,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: (code) => {
        lastCode.value = code;
        loadList();
        layer.close(layerId);
      }
    })
  });
}

const remove = (subject) => {
  if (!subject.children.length) {
    confirm({
      content: `确认删除：${subject.name}?`,
      onConfirm: () => {
        SubjectTemplate.deleteItem(template.value.id, subject.id).then(() => {
          message("删除成功~")
          loadList();
        });
      }
    })
  } else {
    message.warn("请先删除子节点~")
  }
}


const change = () => {
  loadList();
}

</script>

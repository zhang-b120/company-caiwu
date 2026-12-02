<template>
  <div class="table-page">
    <vxe-toolbar ref="xToolbar" class="!px-0.6em">
      <template #buttons>
        <vxe-button icon="fa fa-plus" @click="showForm()" content="新增" status="primary"/>
      </template>
    </vxe-toolbar>
    <div class="vxe-table">
      <vxe-table :loading="loading" :data="subjectTemplateList" border ref="xTable" height="auto">
        <vxe-column title="ID" field="id" width="180"/>
        <vxe-column title="模板名称" field="title" min-width="300">
          <template #default="{row}">
            <span @click="showForm(row)" class="text-hover"> <i class="fa fa-edit"></i> {{ row.title }}</span>
          </template>
        </vxe-column>
        <vxe-column title="科目编码规则" field="encoding" width="120"/>
        <vxe-column title="科目类别" field="subjectCategoryDisplay" width="200"/>
        <vxe-column title="最后修改时间" field="lastUpdateTime" width="150"/>
        <vxe-column title="状态" field="enabled" width="80" align="center">
          <template #default="{row}">
            <div class="text-hover" @click="updateStatus(row)">
              <span class="fa fa-play green-color" v-if="row.enabled"> 可用</span>
              <span class="fa fa-stop red-color" v-else> 已停用</span>
            </div>
          </template>
        </vxe-column>
        <vxe-column title="操作" width="300" fixed="right" align="center">
          <template #default="{row}">
            <span @click="showSubjectTemplateItems(row)" class="text-hover primary-color">
              <i class="fa fa-list"></i> 科目管理
            </span>
            <span @click="showReportTemplate(row)" class="text-hover primary-color ml-16px">
              <i class="fa fa-area-chart"></i> 报表模板配置
            </span>
            <span @click="initData(row)" class="text-hover primary-color ml-16px">
              <i class="fa fa-database"></i> 初始化数据
            </span>
          </template>
        </vxe-column>
        <vxe-column title="数据" width="120" fixed="right" align="center">
          <template #default="{row}">
            <span class="text-hover" @click="doImport(row)">导入</span>
            <span class="text-hover ml-8px" @click="doExport(row)">导出</span>
            <span class="text-hover ml-8px" @click="doDel(row)">删除</span>
          </template>
        </vxe-column>
      </vxe-table>
    </div>
    <input type="file" class="hidden" ref="fileRef" @change="fileChange">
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
  name: "AccountSetTemplate",
  router: {
    icon: "fa fa-list",
    title: "账套模板",
    pos: 98,
    public: true
  }
}
</script>
<script setup>
import {ref, h} from 'vue'
import {layer} from "@layui/layer-vue";
import AccountSetTemplate from "@/api/AccountSetTemplate";
import SubjectTemplateItems from "@/admin/components/subject/SubjectTemplateItems";
import Report from "@admin/components/report/Report";
import InitData from "@admin/components/subject/InitData.vue";
import AstForm from "@admin/components/subject/AstForm.vue";
import {confirm, message} from "heyui.ext";
import {downloadBlob} from "download.js";

const fileRef = ref(null)
const xTable = ref(null)
const loading = ref(false)

const subjectTemplateList = ref([])

const loadSubjectTemplateList = () => {
  loading.value = true;
  AccountSetTemplate.list().then(({data}) => {
    subjectTemplateList.value = data;
  }).finally(() => loading.value = false)
}

const showSubjectTemplateItems = (template = null) => {
  layer.drawer({
    title: template.title,
    shadeClose: false,
    zIndex: 99,
    area: ['70vw', '100vh'],
    content: h(SubjectTemplateItems, {
      template
    }),
    onClose() {
      loadSubjectTemplateList();
    }
  });
}

loadSubjectTemplateList()

const showReportTemplate = (accountSetsTemplate) => {
  let layerId = layer.drawer({
    title: accountSetsTemplate.title + "：报表模板",
    zIndex: 998,
    area: ['1200px', '100vh'],
    content: h(Report, {
      accountSetsTemplate,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
      }
    })
  });
}

const initData = (accountSetsTemplate) => {
  layer.drawer({
    title: false,
    shadeClose: false,
    zIndex: 100,
    area: ['1100px', '100vh'],
    content: h(InitData, {
      accountSetsTemplate
    })
  });
}

const updateStatus = (ast) => {
  confirm({
    title: "更新账套模板状态",
    content: `确认 [${ast.enabled ? '停用' : '启用'}] 模板？`,
    async: true,
    onConfirm: (resolve) => {
      AccountSetTemplate.save(Object.assign({}, ast, {enabled: !ast.enabled})).then(() => {
        loadSubjectTemplateList();
        resolve(true)
      }).catch(() => resolve(false))
    }
  })
}

const showForm = (entity = null) => {
  let layerId = layer.open({
    title: "账套模板",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['700px', 'auto'],
    content: h(AstForm, {
      entity,
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
        loadSubjectTemplateList()
      }
    })
  });
}

const ast = ref()

const fileChange = () => {
  if (fileRef.value.files.length > 0) {
    loading.value = true;
    const formData = new FormData();
    formData.append("file", fileRef.value.files[0]);
    AccountSetTemplate.importData(ast.value.id, formData).then(({data}) => {
      message('导入成功~')
    }).finally(() => {
      loading.value = false;
      fileRef.value.value = null;
    })
  }
}

const doImport = (entity) => {
  ast.value = entity;
  fileRef.value.click();
}

const doExport = (ast) => {
  loading.value = true;
  AccountSetTemplate.exportData(ast.id).then(data => {
    downloadBlob(ast.title + "-模板数据.zip", data)
  }).finally(() => {
    loading.value = false;
  })
}

const doDel = (ast) => {
  confirm({
    title: '操作提醒',
    content: '建议删除之前先导出数据备份，确认删除?',
    async: true,
    onConfirm: (resolve) => {
      AccountSetTemplate.delete(ast.id).then(() => {
        resolve(true)
        loadSubjectTemplateList();
      }).catch(() => {
        resolve(false)
      })
    }
  })
}


</script>

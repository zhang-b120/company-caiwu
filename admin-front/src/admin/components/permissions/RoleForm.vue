<template>
  <div class="modal-column">
    <div class="modal-column-full-body">
      <Form ref="formRef" mode="block">
        <div class="inline-form-item">
          <FormItem label="角色名称" required>
            <Input v-model.trim="form.name"/>
          </FormItem>
          <FormItem label="账套管理员">
            <Checkbox v-model="form.astAdmin">{{ form.astAdmin ? '是' : '否' }}</Checkbox>
          </FormItem>
          <FormItem label="是否启用">
            <Checkbox v-model="form.enabled">{{ form.enabled ? '是' : '否' }}</Checkbox>
          </FormItem>
        </div>
      </Form>
      <div class="role-functions">
        <div class="root-function" v-for="p in permissions">
          <div class="root-function-toolbar">
            <div class="root-function-title">{{ p.name }}</div>
          </div>
          <div class="root-function-content">
            <div class="root-function-left">
              <Checkbox v-model="topChecked[p.id]" @change="allCheck($event,p)">全选</Checkbox>
            </div>
            <div class="root-function-right">
              <div class="page-function" v-for="c in p.children">
                <div class="page-function-left">
                  <Checkbox v-model="menus[c.id]" @change="menuCheck($event,c)" :indeterminate="indeterminate[c.id]">{{ c.name }}</Checkbox>
                </div>
                <div class="page-function-right">
                  <Checkbox v-for="f in c.children" @change="funtionCheck($event,f)" v-model="funtions[f.id]">{{ f.name }}</Checkbox>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div class="modal-column-between">
      <vxe-button :loading="loading" icon="fa fa-close" @click="$emit('close')">取消</vxe-button>
      <vxe-button :loading="loading" :disabled="!validated" status="primary" icon="fa fa-save" @click="onSave">保存</vxe-button>
    </div>
  </div>
</template>

<script setup>
import {computed, nextTick, reactive, ref} from "vue";
import Permissions from "@api/Permissions";
import {findTree, toArrayTree} from "xe-utils";
import {ArrToObj, CopyObj} from "@js/utils";

const emits = defineEmits(['close', 'success']);
const props = defineProps(['entity']);

const formRef = ref(null)
const loading = ref(false)
const permissions = ref([])
const permissionsMap = ref({})
const funtions = ref({})
const indeterminate = ref({})
const menus = ref({})
const topChecked = ref({})
const form = reactive({
  id: null,
  name: "",
  describe: "",
  authorities: [],
  enabled: true,
  astAdmin: false,
  systemDefault: true,
})

CopyObj(form, props.entity)

const validated = computed(() => {
  let values = Object.values(funtions.value);
  return form.name && values.length > 0 && values.find(val => val)
})

Permissions.list().then(({data}) => {
  permissions.value = toArrayTree(data);
  permissionsMap.value = ArrToObj(data, item => String(item.id));
  data.filter(val => val.level === 1).forEach(val => {
    topChecked.value[val.id] = false;
  });

  if (props.entity) {
    const funtionsCheck = {};
    props.entity.authorities.forEach(val => {
      if (permissionsMap.value[val]) {
        funtionsCheck[val] = true;
      }
    })
    funtions.value = funtionsCheck;
    nextTick(() => {
      Object.keys(funtionsCheck).forEach(id => {
        permissionsMap.value[id] && funtionCheck(true, permissionsMap.value[id]);
      })
    })
  }
})

const allCheck = (checked, row) => {
  const menusCheck = menus.value;
  const funtionsCheck = funtions.value;
  row.children.forEach((val) => {
    menusCheck[val.id] = checked;
    val.children.forEach((f) => {
      funtionsCheck[f.id] = checked;
    })
  })
  menus.value = menusCheck;
  funtions.value = funtionsCheck;
}

const menuCheck = (checked, row) => {
  const funtionsCheck = funtions.value;
  row.children.forEach((f) => {
    funtionsCheck[f.id] = checked;
  })
  funtions.value = funtionsCheck;
  indeterminate.value = Object.assign({}, indeterminate.value, {[row.id]: false})
  updateAll(row);
}

const funtionCheck = (checked, row) => {
  if (checked && row.relate && row.relate.length) {
    row.relate.forEach(val => {
      funtions.value = Object.assign({}, funtions.value, {[val]: true})
    })
  }

  nextTick(() => {
    const parent = findTree(permissions.value, item => item.id === row.parentId);
    if (parent) {
      let subAllChecked = parent.item.children.every(item => funtions.value[item.id]);
      let halfCheck = false;
      if (!subAllChecked) {
        halfCheck = !!parent.item.children.find(item => funtions.value[item.id]);
      }
      indeterminate.value = Object.assign({}, indeterminate.value, {[parent.item.id]: halfCheck})
      menus.value = Object.assign({}, menus.value, {[parent.item.id]: subAllChecked})
      updateAll(parent.item);
    }

    if (!checked) {
      nextTick(() => {
        let filter = Object.values(permissionsMap.value).filter(val => val.relate && val.relate.includes(row.id));
        filter.forEach(f => {
          funtions.value = Object.assign({}, funtions.value, {[f.id]: false})
          funtionCheck(false, f)
        })
      })
    }
  })
}

const updateAll = (row) => {
  nextTick(() => {
    const parent = findTree(permissions.value, item => item.id === row.parentId);
    if (parent) {
      let subAllChecked = parent.item.children.every(item => menus.value[item.id]);
      topChecked.value = Object.assign({}, topChecked.value, {[parent.item.id]: subAllChecked})
    }
  })
}

const onSave = () => {
  let checkList = Object.keys(funtions.value)
      .filter(id => funtions.value[id] && permissionsMap.value[id]);
  let describe = new Set();
  checkList.forEach(id => {
    describe.add(permissionsMap.value[id].fullName.split('-')[0])
  })
  loading.value = true;
  Permissions.saveRole(Object.assign({}, form, {
    describe: Array.from(describe).join(" | "),
    authorities: checkList,
  })).then(() => {
    emits('success')
  }).finally(() => loading.value = false)
}

</script>
<style scoped lang="less">
.role-functions {
  display: flex;
  align-items: stretch;
  flex-direction: column;
  overflow: auto;

  .root-function {
    display: flex;
    flex-direction: column;
    margin-top: 28px;
    border-radius: 6px 6px 0 0;
    border: 1px solid #dfe4eb;
    overflow: hidden;
    flex-shrink: 0;

    .root-function-toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      background-color: #f4f6f4;
      padding-left: 26px;
      padding-right: 20px;
      height: 44px;
      box-sizing: border-box;
      border-bottom: 1px solid #dfe4eb;
      cursor: pointer;

      .root-function-title {
        font-size: var(--font-size);
        font-weight: 500;
        color: rgba(0, 0, 0, 0.85);
        line-height: 20px;
      }

      .root-function-btn {
        font-size: 13px;
        color: #666666;
        line-height: 18px;
        display: flex;
        align-items: center;

        .hide {
          display: inline;
        }

        .show {
          display: none;
        }

        b {
          margin-left: 10px;
          height: 0;
          width: 0;
          border-bottom: 6px solid rgba(0, 0, 0, 0.45);
          border-left: 4px solid transparent;
          border-right: 4px solid transparent;
        }
      }
    }

    .root-function-content {
      display: flex;
      align-items: stretch;

      .root-function-left {
        display: flex;
        align-items: center;
        justify-content: center;
        width: 110px;
        flex-shrink: 0;
        border-right: 1px solid #dfe4eb;
      }

      .root-function-right {
        display: flex;
        flex-direction: column;
        flex: 1;
        width: 0;

        .page-function {
          min-height: 44px;
          box-sizing: border-box;
          border-bottom: 1px solid #dfe4eb;
          display: flex;
          align-items: center;

          .page-function-left {
            display: flex;
            width: 272px;
            flex-shrink: 0;
            padding-left: 18px;
            box-sizing: border-box;
          }

          .page-function-right {
            flex: 1;
            width: 0;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            padding-top: 6px;
            padding-bottom: 6px;

            .h-checkbox {
              margin-right: 16px;
            }
          }

          &:last-child {
            border-bottom: none;
          }
        }
      }
    }

    &.hidden {
      .root-function-toolbar {
        .root-function-btn {
          .hide {
            display: none;
          }

          .show {
            display: inline;
          }

          b {
            border-bottom: none;
            border-left: 4px solid transparent;
            border-right: 4px solid transparent;
            border-top: 6px solid rgba(0, 0, 0, 0.45);
          }
        }
      }

      .root-function-content {
        display: none;
      }
    }
  }
}
</style>

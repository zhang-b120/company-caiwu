<template>
  <Layout siderFixed :siderCollapsed="siderCollapsed">
    <Sider theme="dark">
      <div class="layout-logo">
        <span v-if="siderCollapsed">云财</span>
        <span v-else>{{ webConfig.name || APP_NAME }}</span>
      </div>
      <Menu accordion :activeAll="false" @clickItem="onMenuClickItem" ref="sysMenu" class="h-menu-dark" :datas="menuDatas" :mode="siderCollapsed ? 'collapse' : 'vertical'"/>
    </Sider>
    <Layout headerFixed>
      <HHeader theme="white" class="flex justify-between items-center">
        <Button icon="h-icon-menu" size="l" noBorder style="font-size: 20px" @click="siderCollapsed = !siderCollapsed"></Button>
        <div class="header-info">
          <div @click="updatePassword" class="header-info-item"><i class="fa fa-user"></i> {{ admin.name }}</div>
          <div @click="doLogout" class="header-info-item"><i class="fa fa-sign-out"></i> 退出</div>
        </div>
      </HHeader>
      <Content style="height: calc(100vh - 60px)" class="flex flex-column">
        <div class="tabs pt-8px bg-white-color">
          <Tabs class-name="h-tabs-card" :datas="tabs" v-model="currentTab" @clickItem="tabChange">
            <template #item="{ tab }">
              <Icon :type="tab.icon"/>
              <Space/>
              <span>{{ tab.title }}</span>
              <span v-if="tab.key!=='HomePage'" @click.stop="closeTab(tab)" class="ml-8px text-12px"><i class="h-icon-close-min"></i></span>
            </template>
          </Tabs>
        </div>
        <div class="flex-1 content-body">
          <div class="content-page ">
            <template v-for="c in tabs">
              <component :is="c.key" v-show="c.key===tab"/>
            </template>
          </div>
        </div>
        <HFooter class="text-center p-5px text-12px">
          Copyright © {{ year }} {{ webConfig.name || APP_NAME }}
        </HFooter>
      </Content>
    </Layout>
  </Layout>
</template>

<script>
import {mapState} from "vuex";

export default {
  name: 'Ladder',
  computed: {
    ...mapState(['webConfig'])
  },
}
</script>

<script setup>
import {ref, computed, onMounted, watch, h} from "vue";
import {useStore} from "vuex";
import {confirm} from "heyui.ext";
import {menuList} from "@/admin/pages";
import pick from "xe-utils/pick";
import Common from "@/api/Common";
import UpdatePassword from "@admin/components/admin/UpdatePassword.vue";
import {layer} from "@layui/layer-vue";

const year = ref(new Date().getFullYear())
const siderCollapsed = ref(false)

const store = useStore();
const tab = computed(() => store.state.tab)
const tabs = computed(() => store.state.tabs)
const admin = computed(() => store.state.admin)
const currentTab = ref(tab.value)
const menuDatas = ref(menuList(admin.value.master))
const sysMenu = ref(null)

watch(tab, (value) => {
  sysMenu.value.select(value)
  currentTab.value = value;

  const item = tabs.value.find(val => val.key === value);
  if (item.key === 'HomePage') {
    localStorage.removeItem("currentTab");
  } else {
    localStorage.setItem("currentTab", JSON.stringify(item))
  }
})

const onMenuClickItem = (item) => {
  if (!item.children.length) {
    store.commit("pushTab", pick(item, ['key', 'title', 'icon']))
    currentTab.value = item.key;
  }
}

const tabChange = () => {
  store.commit("changeTab", currentTab.value)
}

const closeTab = (item) => {
  store.commit("closeTab", item)
}

const updatePassword = () => {
  let layerId = layer.open({
    title: "修改密码",
    shadeClose: false,
    closeBtn: false,
    zIndex: 1000,
    area: ['500px', 'auto'],
    content: h(UpdatePassword, {
      onClose: () => {
        layer.close(layerId);
      },
      onSuccess: () => {
        layer.close(layerId);
      }
    })
  });
}

const doLogout = () => {
  confirm({
    content: "确认退出系统?",
    onConfirm: () => {
      Common.logout().then(() => {
        window.location.replace("/");
      })
    }
  })
}

onMounted(() => {
  const _currentTab = localStorage.getItem("currentTab");
  if (_currentTab) {
    const ct = JSON.parse(_currentTab);
    store.commit("pushTab", ct)
    currentTab.value = ct.key;
  } else {
    sysMenu.value.select(currentTab.value)
  }
})
</script>

<style lang="less" scoped>
.layout-logo {
  text-align: center;
  color: #fff;
  padding: 13.5px 0;
  font-size: 22px;
  font-weight: bold;
  white-space: nowrap;
}

.content-body {
  height: 0;
  padding: 16px;
  background: #f3f6f8;
}

.content-page {
  height: 100%;
}

.header-info {
  &-item {
    display: inline-block;
    margin: 0 4px;
    padding: 0 12px;
    height: 100%;

    &:hover {
      background-color: @gray3-color;
      cursor: pointer;
    }
  }
}
</style>

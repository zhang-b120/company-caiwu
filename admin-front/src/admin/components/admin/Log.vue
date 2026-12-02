<template>
  <div class="table-page">
    <div class="mb-20px">
      <Button @click="loadList()">刷新</Button>
    </div>
    <div class="flex-1" style="overflow: auto;">
      <ul>
        <li v-for="log in logList">
          <a :href="'/api/log/view'+log" target="_blank">{{ log }}</a>
        </li>
      </ul>
    </div>
  </div>
</template>

<script>/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年11月13日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import Request from "@/js/Request";

export default {
  name: "Log",
  data() {
    return {
      logList: []
    }
  },
  methods: {
    loadList() {
      Request.get("/log").then(({data}) => {
        this.logList = data;
      })
    }
  },
  created() {
    this.loadList();
  }
}
</script>

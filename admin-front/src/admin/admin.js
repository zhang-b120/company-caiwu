import {createApp} from 'vue'
import 'windi.css'
import '@/js/dict'
import pages from './pages'
import Login from '@admin/Login.vue'
import './style/app.less'
import 'font-awesome/css/font-awesome.css'
import store from './store'
import heyui from "heyui.ext";
import Common from "@/api/Common";
import App from "@admin/App";
import {useTable} from "@/js/xe-table";
import '@layui/layer-vue/lib/index.css';
import layer from '@layui/layer-vue';
import HighchartsVue from 'highcharts-vue'

let app;

Common.init().then(({success, data: {admin, webConfig}}) => {
	store.state.webConfig = webConfig;
	store.state.admin = admin;
	app = createApp(App).use(HighchartsVue).use(layer).use(useTable).use(pages).use(store).use(heyui);
}).catch(({data: {webConfig}}) => {
	store.state.webConfig = webConfig;
	app = createApp(Login).use(store).use(heyui);
}).finally(() => {
	Object.keys(process.env).forEach(key => {
		if (key.startsWith("VUE_APP_")) {
			app.config.globalProperties[key.replace("VUE_APP_", "")] = process.env[key];
		}
	})
	app.mount('#financial');
})

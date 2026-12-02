import {createStore} from 'vuex'

export default createStore({
	state: {
		admin: {},
		tabs: [{
			key: "HomePage",
			title: "首页",
			icon: 'fa fa-home'
		}],
		tab: 'HomePage',
		webConfig: {
			"name": "",
			"company": "",
			"loginLogo": "",
			"loginSlogan": "",
			"loginSubSlogan": "",
			"copyright": "",
			"homeLogo": "",
			"qrCode": "",
			"register": true,
			"experienceDays": 30,
			"about": ""
		}
	},
	mutations: {
		pushTab(state, payload) {
			if (!state.tabs.find(value => value.key === payload.key)) {
				state.tabs.push(payload);
			}
			state.tab = payload.key;
		},
		changeTab(state, payload) {
			state.tab = payload;
		},
		closeTab(state, tab) {
			let index = state.tabs.findIndex(value => value.key === tab.key);
			if (index !== -1) {
				state.tabs.splice(index, 1);
				state.tab = state.tabs[index - 1].key;
			}
		}
	}
})

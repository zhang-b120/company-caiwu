/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年03月08日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
import {get, toFormatString} from 'xe-utils'
import {Button, Colgroup, Column, Edit, Export, Filter, Icon, Input, Keyboard, Option, Pager, Select, Table, Toolbar, Tooltip, Validator, VXETable} from 'vxe-table'
import zhCN from 'vxe-table/lib/locale/lang/zh-CN'
import 'vxe-table/styles/cssvar.scss'

VXETable.setup({
	size: "mini",
	table: {
		highlightHoverRow: true,
		size: 'mini'
	},
	i18n: (key, args) => toFormatString(get(zhCN, key), args)
})

export const useTable = (app) => {
	app.use(Table)
	app.use(Pager)
	app.use(Column)
	app.use(Toolbar)
	app.use(Colgroup)
	app.use(Tooltip)
	app.use(Filter)
	app.use(Icon)
	app.use(Validator)
	app.use(Keyboard)
	app.use(Edit)
	app.use(Select)
	app.use(Input)
	app.use(Export)
	app.use(Option)
	app.use(Button)
}

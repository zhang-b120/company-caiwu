import {toArrayTree} from 'xe-utils'

const components = require.context("./", true, /\.vue$/);

const keys = [];
const componentList = [];
const menuFlat = [];

components.keys().forEach(key => {
  const c = components(key).default;
  if (!c.router.hide || (process.env.NODE_ENV !== 'production' && c.router.dev)) {
    menuFlat.push(Object.assign(c.router, {key: c.name}));
  }
  if (!c.category) {
    if (!keys.includes(c.name)) {
      componentList.push(c);
      keys.push(c.name);
    } else {
      console.log(c)
      console.error("组件名称重复，请检查~")
    }
  }
})

menuFlat.sort((a, b) => a.pos - b.pos)

/**
 * 菜单
 * @type {function(Boolean=): Object[]}
 */
export const menuList = (isMaster = false) => {
  let filterMenu = menuFlat;
  if (!isMaster) {
    filterMenu = menuFlat.filter(val => {
      return val.public
    });
  }
  return toArrayTree(filterMenu, {parentKey: "parent", key: "key"});
}


export default {
  install(app) {
    componentList.forEach(c => {
      app.component(c.name, c);
    })
  }
}

/**
 * 
 * <p><b>Copyright © 2010-2019开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2019年11月19日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
const path = require('path');
const webpack = require('webpack');
const globalVars = require('./src/js/var.js');

module.exports = {
  pages: {
    index: {
      title: "青艺科技",
      entry: 'src/admin/admin.js',
    }
  },
  css: {
    loaderOptions: {
      less: {
        lessOptions: {globalVars}
      }
    }
  },
  productionSourceMap: false,
  devServer: {
    port: 9011,
    client: {
      overlay: false
    },
    proxy: {
      '^/api': {
        target: 'http://localhost:8011',
        pathRewrite: {'^/api': ''}
      }
    }
  },
  configureWebpack: {
    resolve: {
      alias: {
        '@': path.resolve(__dirname, 'src/'),
        '@api': path.resolve(__dirname, 'src/api'),
        '@js': path.resolve(__dirname, 'src/js'),
        '@admin': path.resolve(__dirname, 'src/admin/'),
      }
    },
    plugins: [new webpack.ProvidePlugin({})]
  },
  pluginOptions: {
    windicss: {}
  }
};

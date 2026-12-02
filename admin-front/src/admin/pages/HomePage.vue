<template>
  <div>
    <div class="flex">
      <div class="flex-1">
        <div class="h-panel my-8px">
          <div class="h-panel-bar">
            <div class="h-panel-title font-bold">总用户数</div>
          </div>
          <div class="h-panel-body flex justify-between items-center">
            <div class="text-60px">
              <i class="fa fa-users primary-color"></i>
            </div>
            <div>
              <b class="text-50px">{{ statistics.userCount }}</b>人
            </div>
          </div>
        </div>
      </div>
      <div class="flex-1">
        <div class="h-panel my-8px mx-8px">
          <div class="h-panel-bar">
            <div class="h-panel-title font-bold">账套数</div>
          </div>
          <div class="h-panel-body flex justify-between items-center">
            <div class="text-60px">
              <i class="fa fa-vcard yellow-color"></i>
            </div>
            <div class="text-right">
              <div>
                总 <b class="text-25px">{{ statistics.accountSetsCount }}</b> 套
              </div>
              7天内到期 <b class="text-25px">{{ statistics.expire7Count }}</b> 套
            </div>
          </div>
        </div>
      </div>
      <div class="flex-1">
        <div class="h-panel my-8px mr-8px">
          <div class="h-panel-bar">
            <div class="h-panel-title font-bold">7天注册用户数</div>
          </div>
          <div class="h-panel-body flex justify-between items-center">
            <div class="text-60px">
              <i class="fa fa-user-plus green-color"></i>
            </div>
            <div>
              <b class="text-50px">{{ statistics.regCount }}</b>人
            </div>
          </div>
        </div>
      </div>
      <div class="flex-1">
        <div class="h-panel my-8px">
          <div class="h-panel-bar">
            <div class="h-panel-title font-bold">7天活跃用户数</div>
          </div>
          <div class="h-panel-body flex justify-between items-center">
            <div class="text-60px">
              <i class="fa fa-user gray-color"></i>
            </div>
            <div>
              <b class="text-50px">{{ statistics.activeCount }}</b>人
            </div>
          </div>
        </div>
      </div>
    </div>
    <div>
      <highcharts :options="chartOpt"/>
    </div>
  </div>
</template>

<script>
import Common from "@/api/Common";
import manba from "manba";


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
  name: "HomePage",
  router: {
    icon: "fa fa-home",
    title: "首页",
    pos: 0,
    public: true
  },
  data() {
    return {
      statistics: {
        activeCount: 0,
        regCount: 0,
        userCount: 0,
        expire7Count: 0,
        accountSetsCount: 0
      },
      chartOpt: {
        chart: {
          type: 'line'
        },
        title: {
          text: '日注册人数和新增账套数'
        },
        xAxis: {
          categories: []
        },
        yAxis: {
          title: {
            text: '数量 (个)'
          }
        },
        plotOptions: {
          line: {
            dataLabels: {
              enabled: true
            },
            enableMouseTracking: true
          }
        },
        series: [{
          name: '账套数',
          data: []
        }, {
          name: '用户数',
          data: []
        }]
      }
    }
  },
  created() {
    Common.statistics().then(({data}) => {
      Object.assign(this.statistics, data);
    })
    const categories = [];
    for (let i = 30; i >= 0; i--) {
      categories.push(manba().add(0 - i, manba.DAY).format("MM/DD"))
    }
    manba().add(-30, manba.DAY);
    Common.chartNums().then(({data}) => {
      const series1 = [], series2 = [];
      const astMap = {}, userMap = {};
      data.astChart.forEach(row => {
        astMap[row.day] = row.total;
      })

      data.userChart.forEach(row => {
        userMap[row.day] = row.total;
      })

      categories.forEach(day => {
        series1.push((Number(astMap[day] || 0)))
        series2.push(Number(userMap[day] || 0))
      })
      this.chartOpt.xAxis.categories = categories;
      this.chartOpt.series[0].data = series1;
      this.chartOpt.series[1].data = series2;
      console.log(this.chartOpt.series)
    })
  }
}
</script>

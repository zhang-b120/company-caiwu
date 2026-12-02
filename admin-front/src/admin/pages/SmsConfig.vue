<template>
  <div class="h-panel flex flex-column h-full">
    <div class="h-panel-bar">
      <div class="h-panel-title"><i class="fa fa-phone"></i> 短信配置</div>
    </div>
    <div class="h-panel-body flex-1 overflow-y">
      <Form ref="formRef" :model="config" :labelWidth="140" :rules="{}" class="w-500px">
        <FormItem label="厂商" prop="vendor" required>
          <Select v-model="config.vendor" :datas="vendorList" :deletable="false"/>
        </FormItem>
        <FormItem label="短信签名" prop="signature" required>
          <Input v-model.trim="config.signature" placeholder="青艺科技"/>
        </FormItem>
        <FormItem v-if="config.vendor==='huawei'" label="短信发送方" prop="sender" required>
          <Input v-model.trim="config.sender" placeholder="csms100000001"/>
        </FormItem>
        <FormItem v-if="config.vendor==='tencent'" label="SdkAppId" prop="sdkAppId" required>
          <Input v-model.trim="config.sdkAppId" placeholder="1400006666"/>
        </FormItem>
        <FormItem :label="akMap[config.vendor]" prop="accessKeyId" required>
          <Input v-model.trim="config.accessKeyId"/>
        </FormItem>
        <FormItem :label="asMap[config.vendor]" prop="accessKeySecret" required>
          <Input type="password" v-model.trim="config.accessKeySecret"/>
        </FormItem>
        <FormItem label="验证码模板ID" prop="captchaTemplateId" required>
          <Input v-model.trim="config.captchaTemplateId"/>
          <div class="mt-8px text-12px">模板变量为 <b class="red-color">{code}</b></div>
        </FormItem>
        <!--        <FormItem label="注册通知模板ID" prop="noticeTemplateId">-->
        <!--          <Input v-model.trim="config.noticeTemplateId"/>-->
        <!--          <div class="mt-8px text-12px">模板变量为 <b class="red-color">{password}</b>，注册成功后不发送短信可以不配置</div>-->
        <!--        </FormItem>-->
        <FormItem label="测试号码">
          <div class="h-input-group">
            <Input v-model.trim="testPhone" placeholder="18888888888"/>
            <Button :loading="loading" @click="doTest">发送测试短信</Button>
          </div>
        </FormItem>
        <FormItem>
          <vxe-button :loading="loading" @click="doSave()" status="primary" content="保存配置"/>
        </FormItem>
      </Form>
    </div>
  </div>
</template>

<script setup>
import {reactive, ref} from "vue";
import SmsConfig from "@api/SmsConfig";
import {message} from "heyui.ext";
import {CopyObj} from "@js/utils";

defineOptions({
  name: "SmsConfig",
  router: {
    icon: "fa fa-phone",
    title: "短信配置",
    pos: 199,
    public: true
  }
})

const loading = ref(false);
const formRef = ref();
const testPhone = ref();

const akMap = reactive({
  alibaba: 'AccessKey',
  tencent: 'SecretId',
  huawei: 'AK',
})

const asMap = reactive({
  alibaba: 'AccessKeySecret',
  tencent: 'SecretKey',
  huawei: 'SK',
})

const vendorList = ref([
  {
    key: 'alibaba',
    title: '阿里云国内短信'
  },
  {
    key: 'tencent',
    title: '腾讯云国内短信'
  },
  {
    key: 'huawei',
    title: '华为云国内短信'
  },
  // {
  //   key: 'emay',
  //   title: '亿美软通国内短信'
  // },
  // {
  //   key: 'jdcloud',
  //   title: '京东云国内短信'
  // },
  // {
  //   key: 'cloopen',
  //   title: '容联云国内短信'
  // },
  // {
  //   key: 'netease',
  //   title: '网易云信短信'
  // },
  // {
  //   key: 'ctyun',
  //   title: '天翼云短信'
  // },
  // {
  //   key: 'qiniu',
  //   title: '七牛云短信'
  // },
  // {
  //   key: 'unisms',
  //   title: '合一短信'
  // },
  // {
  //   key: 'yunpian',
  //   title: '云片短信'
  // },
  // {
  //   key: 'zhutong',
  //   title: '助通短信'
  // },
  // {
  //   key: 'lianlu',
  //   title: '联麓短信'
  // },
  // {
  //   key: 'dingzhong',
  //   title: '鼎众短信'
  // }
])

const config = reactive({
  vendor: 'alibaba',
  sender: '',
  signature: '',
  captchaTemplateId: '',
  noticeTemplateId: '',
  accessKeyId: '',
  accessKeySecret: '',
})

const doTest = () => {
  doSave(() => {
    SmsConfig.test(testPhone.value).then(() => {
      message("发送成功，请注意是否接收到短信~")
    })
  })
}

const doSave = (cb = undefined) => {
  const validResult = formRef.value.valid();
  if (validResult.result) {
    loading.value = true;
    SmsConfig.save(config).then(() => {
      message("保存成功~")
      cb && cb();
    }).finally(() => loading.value = false)
  }
}

SmsConfig.load().then(({data}) => {
  CopyObj(config, data)
})
</script>
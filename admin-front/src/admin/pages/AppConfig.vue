<template>
  <div class="h-panel flex flex-column h-full">
    <div class="h-panel-bar">
      <div class="h-panel-title"><i class="fa fa-chrome"></i> 站点设置</div>
    </div>
    <div class="h-panel-body flex-1 overflow-y">
      <Form mode="block" ref="form" :model="config" :rules="{}">
        <div class="flex">
          <div class="flex-1">
            <FormItem label="站点名称（建议5-6个字）" prop="name" required>
              <Input v-model="config.name"/>
            </FormItem>
            <FormItem label="登录页Logo（建议尺寸：160 x 30px）" prop="loginLogo">
              <div class="h-input-group">
                <span class="h-input-addon text-hover" @click="preview(config.loginLogo)"> <i class="fa fa-image"></i> </span>
                <Input v-model="config.loginLogo" readonly/>
                <Button icon="fa fa-upload" @click="doUpload('loginLogo')"></Button>
              </div>
            </FormItem>
            <FormItem label="登录页左侧背景（建议尺寸：1160px x 1080px）" prop="loginLogo">
              <div class="h-input-group">
                <span class="h-input-addon text-hover" @click="preview(config.loginLeftBg)"> <i class="fa fa-image"></i> </span>
                <Input v-model="config.loginLeftBg" readonly/>
                <Button icon="fa fa-upload" @click="doUpload('loginLeftBg')"></Button>
              </div>
            </FormItem>
            <FormItem label="登录页左侧插画（建议尺寸：550px x 345px）" prop="loginLogo">
              <div class="h-input-group">
                <span class="h-input-addon text-hover" @click="preview(config.loginLeftCh)"> <i class="fa fa-image"></i> </span>
                <Input v-model="config.loginLeftCh" readonly/>
                <Button icon="fa fa-upload" @click="doUpload('loginLeftCh')"></Button>
              </div>
            </FormItem>
            <FormItem label="登录页主标语（建议10字左右）" required prop="loginSlogan">
              <Input v-model="config.loginSlogan"/>
            </FormItem>
          </div>
          <div class="flex-1 ml-16px">
            <FormItem label="企业名称" required porp="company">
              <Input v-model="config.company"/>
            </FormItem>
            <FormItem label="首页Logo（建议尺寸：200 x 35px）" prop="homeLogo">
              <div class="h-input-group">
                <span class="h-input-addon text-hover" @click="preview(config.homeLogo)"> <i class="fa fa-image"></i> </span>
                <Input v-model="config.homeLogo" readonly/>
                <Button icon="fa fa-upload" @click="doUpload('homeLogo')"></Button>
              </div>
            </FormItem>
            <FormItem label="客服二维码（建议尺寸：250 x 250px）" prop="qrCode">
              <div class="h-input-group">
                <span class="h-input-addon text-hover" @click="preview(config.qrCode)"> <i class="fa fa-image"></i> </span>
                <Input v-model="config.qrCode" readonly/>
                <Button icon="fa fa-upload" @click="doUpload('qrCode')"></Button>
              </div>
            </FormItem>
            <div class="inline-form-item">
              <FormItem label="Copyright" required prop="copyright">
                <Input v-model="config.copyright"/>
              </FormItem>
              <FormItem label="icp备案号" prop="icp">
                <Input v-model="config.icp"/>
              </FormItem>
            </div>
            <FormItem label="登录子标语" required prop="loginSubSlogan">
              <Input v-model="config.loginSubSlogan"/>
            </FormItem>
          </div>
        </div>
        <div class="inline-form-item">
          <FormItem label="是否前台注册" required prop="register">
            <Radio v-model="config.register" dict="defaultRadios"/>
          </FormItem>
          <FormItem label="默认可创建账套数量" required prop="accountSetsNum">
            <Input v-model.number="config.accountSetsNum"/>
          </FormItem>
          <FormItem label="默认可关联用户数量" required prop="accountSetsNum">
            <Input v-model.number="config.userNum"/>
          </FormItem>
          <FormItem label="账套默认有效期天数" required prop="experienceDays">
            <Input v-model.number="config.experienceDays"/>
          </FormItem>
        </div>
        <FormItem label="顶部公告" prop="notice">
          <Input v-model.trim="config.notice"/>
        </FormItem>
        <FormItem label="关于我们" required prop="about">
          <Textarea rows="4" v-model.trim="config.about"/>
        </FormItem>
      </Form>
    </div>
    <div class="text-center my-16px">
      <vxe-button @click="saveConfig" :loading="loading" status="primary" icon="fa fa-save" content="保存"/>
    </div>
    <input ref="file" @change="fileChange" accept="image/*" type="file" style="visibility: hidden;position: absolute;left: 0">
  </div>
</template>

<script>
import Common from "@/api/Common";
import {CopyObj} from "@/js/utils";
import {imagePreview, loading, message} from "heyui.ext";

export default {
  name: "AppConfig",
  router: {
    icon: "fa fa-chrome",
    title: "站点设置",
    pos: 101,
    public: true
  },
  data() {
    return {
      loading: false,
      field: '',
      config: {
        "id": null,
        "icp": "",
        "name": "",
        "company": "",
        "loginLogo": "",
        "loginSlogan": "",
        "loginSubSlogan": "",
        "loginLeftBg": "",
        "loginLeftCh": "",
        "copyright": "",
        "homeLogo": "",
        "qrCode": "",
        "register": true,
        "experienceDays": 30,
        "accountSetsNum": 2,
        "userNum": 2,
        "notice": "",
        "about": ""
      }
    }
  },
  methods: {
    saveConfig() {
      const validResult = this.$refs.form.valid();
      if (validResult.result) {
        this.loading = true;
        Common.saveConfig(this.config).then(() => {
          message.success("保存成功~");
        }).finally(() => this.loading = false)
      }
    },
    doUpload(field) {
      this.field = field;
      this.$refs.file.click();
    },
    fileChange({target}) {
      let formData = new FormData();
      formData.append('file', target.files[0]);
      loading.open("上传中....")
      Common.upload('logo', formData).then(({data}) => {
        this.config[this.field] = data.path;
        this.$refs.file.value = null;
      }).finally(() => loading.close())
    },
    preview(url) {
      imagePreview("/api/" + url)
    }
  },
  created() {
    this.loading = true;
    Common.config().then(({data}) => {
      CopyObj(this.config, data);
    }).finally(() => this.loading = false)
  }
}
</script>

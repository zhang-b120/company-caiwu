<template>
  <div class="login">
    <div class="left flex-1"></div>
    <div class="right  flex-1 bg-white-color flex items-center justify-center">
      <div class="login-box">
        <div class="login-title">
          {{  APP_NAME }}管理中心
        </div>
        <Form ref="loginForm" :model="formData" :rules="{}" :validOnChange="true">
          <FormItem :showLabel="false" required prop="username" label="账号">
            <div class="h-input h-input-prefix-icon">
              <i class="fa fa-user"></i>
              <Input v-model="formData.username" type="text" placeholder="请输入账号" class="h-42px"/>
            </div>
          </FormItem>
          <FormItem :showLabel="false" required prop="password" label="密码" class="my-16px">
            <div class="h-input h-input-prefix-icon">
              <i class="fa fa-lock"></i>
              <Input v-model="formData.password" placeholder="请输入密码" type="password" @keyup.enter="doLogin"/>
            </div>
          </FormItem>
          <FormItem :showLabel="false">
            <Button @click="doLogin" :loading="loading" color="primary" block>登 录</Button>
          </FormItem>
        </Form>
        <div class="copyright">
          Powered by {{APP_NAME }} {{ year }}
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import {mapState} from "vuex";

/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : </li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年09月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
export default {
  name: "Login",
  computed: {
    ...mapState(['webConfig'])
  },
}
</script>
<script setup>
import {reactive, ref} from "vue";
import Common from "@/api/Common";

const loading = ref(false);
const loginForm = ref(null);
const year = new Date().getFullYear();

const formData = reactive({
  username: localStorage.getItem("username"),
  password: null
})

const doLogin = () => {
  const validResult = loginForm.value.valid();
  if (validResult.result) {
    loading.value = true;
    Common.login(formData).then(() => {
      localStorage.setItem("username", formData.username);
      window.location.replace("/");
    }).finally(() => loading.value = false)
  }
}

localStorage.removeItem("currentTab");
</script>

<style scoped lang="less">
.login {
  background: linear-gradient(90deg, #FF4E50 10%, #F9D423 90%);
  overflow: hidden;
  height: 100vh;
  width: 100vw;
  display: flex;

  &-box {
    width: 420px;
    background-color: rgba(255, 255, 255, .8);
    border-radius: 10px;
    padding: 32px;
  }

  &-title {
    font-size: 32px;
    text-align: center;
    margin-bottom: 32px;
    font-weight: bold;
  }

  .right {
    background-image: url("../assets/login_background.jpg");
    background-size: cover;
    background-position: center;
  }

  .left {
    background-image: url("../assets/dashboard.png");
    background-position: center;
    background-repeat: no-repeat;
    background-size: 60%;
  }

  .copyright {
    text-align: center;
    font-size: 12px;
    color: #777;
  }
}


@media only screen and (max-width: 900px) {
  .login .left {
    display: none;
  }
}

@media only screen and (max-width: 500px) {
  .login {
    &-box {
      width: 90%;
    }

    .version {
      width: 90%;
    }
  }
}
</style>

# company-caiwu

财务记账后端。覆盖账套、凭证、科目、出纳、工资、固定资产、发票、报税，以及从外部财务软件导入账套。

可运行入口是 `bs-server`。Spring 应用名 `financial-v3-web-server`，打包产物名 `financial-v4`，HTTP 端口 **8012**。

## 技术栈

| 项 | 版本 / 说明 |
|---|---|
| JDK | 17 |
| Gradle | 8.5（`gradle/wrapper/gradle-wrapper.properties`） |
| 数据库 | MySQL 8，库名 `financial` |
| 缓存 | Redis，逻辑库 `2`，无密码 |
| 持久化 | JPA / Hibernate + SQLToy + Flyway |
| 登录态 | Sa-Token，请求头名 `fv3token` |

本仓库只有三个子模块的 `build.gradle`，没有根 `settings.gradle`、根 `build.gradle`、`gradlew`。子模块依赖父工程提供 Spring Boot 插件，以及属性 `poiVer`、`poiSchemasVer`、`sqltoyVer`。把这三个目录挂进已有的 Gradle 多模块根工程后再编译。

## 项目结构

```
company-caiwu/
├── kernel/                         领域层，打成普通 jar，不单独启动
│   └── src/main/
│       ├── java/.../kernel/
│       │   ├── model/              entity、repo、dto、enums、mapper
│       │   ├── service/            账套、凭证、工资、发票等业务服务
│       │   ├── config/ controller/ tool/
│       └── resources/
│           ├── application.yml     数据源、Redis、Flyway、短信与模型的基础配置
│           ├── sqltoy/             SQLToy 映射
│           └── template/           Excel / 报表模板
├── sync/                           账套导入，编译期依赖 kernel
│   └── src/main/java/.../sync/
│       ├── ImportService.java      导入入口：科目、期初、凭证
│       ├── SyncType.java           来源枚举
│       └── service/                四个来源的解析实现
├── bs-server/                      Spring Boot 启动模块，依赖 kernel、sync
│   ├── src/main/java/.../financial/
│   │   ├── FinancialApplication.java
│   │   ├── controller/             页面接口；openapi/ 为 /openapi/v1/**
│   │   ├── account/ agent/ ai/ bank/ crm/ task/ ua/ …
│   │   └── security/ rpa/ job/
│   ├── src/main/resources/
│   │   ├── application-app.yml     端口、邮件、内部 Token、文件目录、模型 Key
│   │   ├── application-dev.yml     本地库与本地 SMTP 覆盖
│   │   ├── application-prod.yml    连接池与日志级别
│   │   └── logback-spring.xml
│   └── tools/local-dev-setup.md    本地邮件联调的三种做法
└── gradle/wrapper/                 Wrapper 分发包地址，仓库内没有 gradlew 脚本
```

模块依赖：`bs-server` → `kernel`、`sync`；`sync` → `kernel`（`compileOnly`）。

### kernel

共享领域与持久化。实体、仓储、业务服务、SQLToy、Excel 模板都在这里。`bootJar` 已关闭，只产出普通 jar。基础配置 `kernel/src/main/resources/application.yml` 会进入 `bs-server` 的 classpath，并固定 `spring.profiles.include: app`。

### sync

外部账套导入。`POST /sync/import`（权限 `setting-sync-canview`）接收科目文件、期初文件、凭证文件。`soft` 参数对应 `SyncType`：

| soft | 实现 |
|---|---|
| 柠檬云 | `SyncNmyService` |
| 用友好会计 | `SyncHkjService` |
| 金蝶精斗云 | `SyncJdyService` |
| 金蝶账无忧 | `SyncKdZwyService` |

### bs-server

Web 与定时任务入口。`FinancialApplication` 开启异步与调度。按包划分：

| 包 | 职责 |
|---|---|
| `controller` | 账套、凭证、科目、出纳、工资、资产、报表、用户 |
| `controller.openapi` | 对外 `/openapi/v1/**`（开票、申报、账套、报表、出纳流水等） |
| `account` | 账套补全、期初余额导入 |
| `agent` | 期初导入工作流、电子税务局登录、工作台批处理 |
| `ai` | 通义千问填表、发票建议 |
| `task` / `timedTasks` / `job` | 任务工作台与定时任务 |
| `crm` / `ua` / `yingDao` / `rpa` | CRM、用户中心、影刀、RPA |
| `security` | 接口限流 |

## 环境与密码

配置按 profile 叠加，后加载的覆盖先加载的同名项。

| Profile | 文件 | 何时生效 |
|---|---|---|
| 基础 | `kernel/.../application.yml` | 始终加载，并 `include: app` |
| `app` | `bs-server/.../application-app.yml` | 随基础配置一起生效。端口 8012、邮件、Token、文件目录 |
| `dev` | `bs-server/.../application-dev.yml` | `--spring.profiles.active=app,dev`。改数据源和邮件，指向本机 |
| `prod` | `bs-server/.../application-prod.yml` | 只加大连接池、把 `cn.gson` 日志调到 info |
| `local` | `application-local.yml`（自行新建，不要提交） | 在 `app,dev,local` 上再覆盖个人账号 |

本地联调：

```bash
./gradlew :bs-server:bootRun --args="--spring.profiles.active=app,dev"
```

健康检查：`http://localhost:8012/actuator/health`（`dev` 下会展开 db / redis 明细）。

不叠加 `dev` 时，用的是 `application.yml` 里的远程库。

### 数据库连接

本地 MySQL 存的是财务账套数据，库名 **`financial`**。本机账号与远程默认账号相同：
# TODO: remove password before production
# prod 
url: jdbc:mysql://150.139.141.142:3306/financial
username: qy
password: qykj@123
# dev
url: jdbc:mysql://localhost:3306/financial
username: root
password: 123

| 场景 | 地址 | 库 | 用户名 | 密码 | 配置位置 |
|---|---|---|---|---|---|
| 默认（含 `app`，） | `150.139.141.142:3306` | `financial` | `qy` | `qykj@123` | `kernel/.../application.yml` |
| `dev` 文件里的默认值 | `localhost:3306` | `financial` | `root` | `123` | `application-dev.yml` |

`application-dev.yml` 默认仍是 `root` / `123`。，启动前覆盖环境变量，不要改已提交的 yml：

| 变量 | `dev` 默认 | 本机财务库             |
|---|---|-------------------|
| `LOCAL_DB_HOST` | `localhost` | `150.139.141.142` |
| `LOCAL_DB_PORT` | `3306` | `3306`            |
| `LOCAL_DB_NAME` | `financial` | `financial`       |
| `LOCAL_DB_USER` | `root` | `qy`              |
| `LOCAL_DB_PASSWORD` | `123` | `qykj@123`        |

PowerShell：

```powershell
$env:LOCAL_DB_USER = "qy"
$env:LOCAL_DB_PASSWORD = "qykj@123"
$env:LOCAL_DB_NAME = "financial
```

命令行直连：

```bash
mysql --host=150.139.141.142 --port=3306 --user=qy --password=qykj@123 --database=financial --default-character-set=utf8mb4
```


覆盖参数：`-PmysqlHost=`、`-PmysqlPort=`、`-PmysqlUser=`、`-PmysqlPassword=`、`-PmysqlDb=`。

## 数据库文档（financial）

完整建表语句见 **[docs/financial-schema.sql](docs/financial-schema.sql)**（仅 DDL，不含业务数据，共 169 张表，从本机 `financial` 库导出）。

库里是多账套财务数据。业务实体表名前缀 **`fxy_financial_`**，由 `PhysicalNamingStrategy` 从实体类名加前缀得到。例如 `AccountSets` → `fxy_financial_account_sets`。

除账套本身、用户、管理员等全局表外，绝大多数业务表主键是 **`(id, account_sets_id)`**（`AbsEntity`）。查任何科目、凭证、余额、发票，都要带 `account_sets_id`，不要只按 `id`。

字符集 `utf8mb4`，校对 `utf8mb4_bin`。主键用 CosId（雪花），不是自增。

下面行数取自本机 `127.0.0.1/financial`（`COUNT(*)`，2026-12-02）。InnoDB 的 `TABLE_ROWS` 是估算，以 `COUNT(*)` 为准。

### 数据关系（记账主链）

```
用户 user ──< user_account_sets >── 账套 account_sets
                                      │
                                      ├─ 科目 subject（账套内 code 唯一）
                                      ├─ 期初 balance_initial
                                      ├─ 余额 balance（科目 × 年 × 期间）
                                      ├─ 凭证 voucher ──< voucher_details >── 科目 / 辅助核算
                                      ├─ 出纳账户 cashier_account ── 日记账 cashier_journal
                                      ├─ 发票 invoice ── 发票明细 invoice_items
                                      ├─ 固定资产 assets ── 折旧 / 变动
                                      └─ 工资 salary、报表 report、结账 checkout
```

导入账套时 `account_sets.imported=1`，`sync_type` 为柠檬云 / 用友好会计 / 金蝶精斗云 / 金蝶账无忧。

### 核心财务表

#### 账套 `fxy_financial_account_sets`

一套客户一套账。约 **15652** 行。主键只有 `id`。

| 列 | 含义 |
|---|---|
| `company_name` | 单位名称 |
| `credit_code` | 统一社会信用代码 |
| `account_standard` | 会计准则：`BUSINESS` / `BUSINESS20191` / `BUSINESS20192` / `SMALL_BUSINESS` / `FARMER` / `NONGOVERNMENTAL` |
| `vat_type` | 增值税：`COMMONLY` 一般纳税人 / `SMALL_SCALE` 小规模 |
| `enable_date` | 账套启用年月 |
| `current_account_date` | 当前记账年月 |
| `encoding` | 科目编码级次（JSON，如 `[4,2,2]`） |
| `province` / `address` | 省份、地址 |
| `electricity_tax_phone` / `electricity_tax_code` | 电子税务局手机号、密码 |
| `individual_tax_code` | 个税密码 |
| `cashier_module` / `fixed_asset_module` | 是否启用出纳、固定资产 |
| `voucher_reviewed` | 凭证是否需要审核 |
| `imported` / `sync_type` | 是否外部导入及来源 |
| `deactivated` | 是否停用 |
| `invoice_collect_mode` | 小规模取票：`QUARTERLY` / `MONTHLY` |

用户与账套多对多：`fxy_financial_user_account_sets`（本机约 18462 行），`role_type` 为 `Manager` / `Director` / `Making` / `Cashier` / `View`。用户表 `fxy_financial_user` 本机 28 行，登录密码列 `password`（SHA-256 或 bcrypt）。

#### 科目 `fxy_financial_subject`

账套科目表。约 **222 万** 行。唯一约束 `(account_sets_id, code)`。

| 列 | 含义 |
|---|---|
| `code` / `name` / `full_name` | 编码、名称、全称 |
| `type` | 科目类型（资产、负债、权益、成本、损益等） |
| `balance_direction` | 余额方向：借 / 贷 |
| `parent_id` / `level` / `leaf` | 树结构 |
| `auxiliary_accounting` | 辅助核算（JSON） |
| `currency_accounting` | 外币核算（JSON） |
| `cash` | 是否现金及现金等价物 |
| `system_default` | 是否模板预置 |
| `auto_created` | AI 自动建科目、待会计确认 |

#### 凭证 `fxy_financial_voucher` / 分录 `fxy_financial_voucher_details`

记账凭证头与借贷分录。本机两表目前均为 **0** 行（有账套和科目、期初，尚未写入凭证）。

凭证头：`word`（凭证字）+ `code`（号）、`year`/`month`/`voucher_date`、借贷合计 `debit_amount`/`credit_amount`、制单人、审核人、是否结转 `carry_forward`、是否锁定 `locked`。

分录：`voucher_id`、`subject_id`、摘要 `summary`、`debit_amount`/`credit_amount`（本币）及 `*_for`（原币）、数量单价、辅助核算 `auxiliary_detail_id`。

#### 余额 `fxy_financial_balance` / 期初 `fxy_financial_balance_initial`

`balance` 是按科目、辅助核算、币别、年、期间汇总的发生额与余额，本机约 **6.5 万** 行。唯一约束 `(account_sets_id, subject_id, auxiliary_detail_id, currency_id, year, period)`。

关键金额：`begin_*` 期初、`debit`/`credit` 本期、`end_*` 期末、`year_total_*` 本年累计；`*_for` 为原币，`*_quantity` 为数量。

`balance_initial` 是启用账套时录入的期初，本机约 **4.6 万** 行，按科目挂在账套上，不含期间列。

#### 出纳

| 表 | 含义 | 行数（实测）   |
|---|---|----------|
| `fxy_financial_cashier_account` | 现金 / 银行存款账户，挂科目 | COUNT 约 21417 |
| `fxy_financial_cashier_journal` | 日记账流水 | 估算 0     |
| `fxy_financial_cashier_io_type` | 收支类别 | 估算约 7.8 万 |
| `fxy_financial_cashier_transfer` | 账户互转 | 估算 0     |
| `fxy_financial_bank_statement` / `_detail` | 银行对账单及明细 | 估算 6 / 211 |

账户类型枚举：`现金`、`银行存款`。日记账可关联 `voucher_id`、对方科目、往来辅助核算。

#### 发票

| 表 | 含义 |
|---|---|
| `fxy_financial_invoice` | 发票头：号码、客户、金额、税额、开票日、关联凭证 |
| `fxy_financial_invoice_items` | 商品行 |
| `fxy_financial_invoice_business_type` | 开票业务类型（按账套预置） |
| `fxy_financial_invoice_collect_request` | 扫码收集开票请求 |
| `fxy_financial_invoice_task` | 开票任务 |
| `fxy_financial_tax_classification` / `_code` | 税收分类编码 |

本机 `COUNT(*)` 发票头、明细均为 0（`TABLE_ROWS` 估算可能仍显示旧值）。

#### 固定资产与工资

| 表 | 含义 |
|---|---|
| `fxy_financial_assets` | 卡片：原值、残值、折旧方法、对应科目 |
| `fxy_financial_assets_type` | 资产类别 |
| `fxy_financial_assets_depreciation` / `_change` / `_detail` | 折旧、变动、明细 |
| `fxy_financial_salary` | 工资表（按年/月） |
| `fxy_financial_salary_field` / `_value` | 工资项目与员工取值 |
| `fxy_financial_salary_social` | 社保方案 |
| `fxy_financial_salary_voucher` / `_template` | 工资凭证及模板 |

#### 报表与结账

| 表 | 含义                           |
|---|------------------------------|
| `fxy_financial_report` / `report_items` | 报表模板与行项目（本机 items 估算约 160 万） |
| `fxy_financial_cash_flow` / `balance_cash_flow` | 现金流量项目及余额                    |
| `fxy_financial_checkout` / `checkout_template` | 结账记录与结转模板                    |
| `fxy_financial_currency` | 币别                           |
| `fxy_financial_voucher_word` | 凭证字                          |

### 按业务分组的其余表

前缀均为 `fxy_financial_`，下表省略前缀。

**辅助核算与往来**

`accounting_category`、`accounting_category_details`、`auxiliary_detail`、`customer`、`vendor`、`department`、`employee`、`employee_info`、`project`、`organization`、`settlement_type`

**账套过程状态（账套 + 账期）**

`account_sets_accounting_status` 做账；`account_sets_invoice_status` / `_item` 取票；`account_sets_tax_status` / `_item` 报税；`account_sets_individual_tax_status` / `_item` 个税；`account_sets_initial_balance_status` 期初录入；`account_sets_template` 模板；`account_set_profile` 画像；`account_set_subject_override` 科目覆写；`account_sets_notes` 随手记

**报税与电子税务局**

`tax_officer`、`tax_payer`、`tax_login_account`、`tax_login_log`、`tax_declare`、`tax_filing_info`、`tax_filing_status`、`tax_filing_annual`、`tax_table`、`tax_table_sort`、`tax_report_result`、`tax_bureau_address`、`individual_tax`、`declare_task`

**任务工作台 / RPA / OpenClaw**

`task_period` 及 `task_verify_*`、`task_init_result`、`task_data_sub`、`task_bookkeep_sub`、`task_tax_item`、`task_iit_*`、`task_payment_item`、`task_vat_pre`；`flow_period`、`flow_run`、`flow_claim`、`flow_batch*`、`flow_collect_item`、`flow_declare_item`、`flow_payment_item`、`flow_autopilot`、`flow_login_lock`；`oc_task`、`oc_captcha_request`、`oc_operation_log`；`timed_task*`

**权限与系统**

`admin`、`role`、`permissions`、`app_config`、`sms_config`、`backup`、`auto_backup_config`、`file_info`、`attachment`、`versions`

**非前缀表**

| 表 | 含义 |
|---|---|
| `flyway_schema_history` | Flyway 迁移历史 |
| `account_sets_code` | 个税密码临时表 |
| `newtable` / `sms` / `temporary_company` | 临时或遗留，不要当正式业务表 |

另有若干 `*_copy` / `*_old` 备份表（如 `account_sets_copy2`、`task_verify_result_old`），不是运行时写入目标。

### 本机库规模（2026-12-02）

| 表 | COUNT(*) |
|---|----------|
| `fxy_financial_account_sets` | 15652    |
| `fxy_financial_user` | 28       |
| `fxy_financial_user_account_sets` | 18462    |
| `fxy_financial_subject` | 2225756  |
| `fxy_financial_balance` | 1265424  |
| `fxy_financial_balance_initial` | 85556    |
| `fxy_financial_cashier_account` | 21417    |


结论： `financial` 已有大量账套、科目、期初与出纳账户，属于真实财务主数据副本；改表、跑 Flyway、`ddl-auto=update` 前先确认连的是本机而不是 `150.139.141.142`。

### Redis

两套 profile 相同，无密码。

| 项 | 值 |
|---|---|
| 地址 | `redis://127.0.0.1:6379` |
| database | `2` |
| 缓存前缀 | 基础配置 `financial_v3_`；`app` profile 把前缀清空 |
| TTL | 30 分钟 |

本机需要先有 Redis。`dev` 不覆盖成嵌入式实例。

### 大模型与短信

通义千问（DashScope OpenAI 兼容接口）Key 写在两处，值相同，改一处要同时改另一处：

| 配置键 | 文件 | 当前值 |
|---|---|---|
| `agent.deepseek.api-key` | `kernel/.../application.yml` | `sk-417bca9e130f4f53998bc45e7fb42611` |
| `qwen.api-key` | `application-app.yml` | 同上 |

`agent.deepseek` 实际请求的是 DashScope：`https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions`，模型 `qwen-plus`。`ai.qwen.api-key` 引用 `qwen.api-key`；Key 为空时智能填表降级，不阻断开票。视觉模型 `qwen-vl-plus`。

阿里云短信在 `application.yml` 的 `app.aliyun`：`accessKeyId`、`accessKeySecret` 目前为空。签名「青艺科技」，模板 `SMS_175580136`（验证码）、`SMS_217436843`（注册）。要用短信再填 Key。

期初导入工作流地址：`agent.workflow.base-url` 为 `http://127.0.0.1:8000`（kernel），`agent.workflow.import-url` 为 `http://localhost:8081`（app）。

### 内部 Token 与登录

| 项 | 配置键 | 当前值 |
|---|---|---|
| 开票内部接口 | `financial.scan-direct.internal-token` | `financial-bt-internal-2026` |
| OpenClaw 回调 | `oc.callback.token` | 空（未填时按配置注释视为未约定） |
| Sa-Token 头名 | `sa-token.token-name` | `fv3token` |

开票 claim / result / tax-credentials 要求请求头 `X-Internal-Token` 等于 `internal-token`，否则 403。值为空时这些内部接口一律 403。

系统用户登录密码不在 yml 里，存在用户表，校验为 SHA-256 或 bcrypt（见 `UserService`）。

### 本机文件目录

`application-app.yml` 里的路径按当前 Windows 开发机写死。换机器时改成自己的目录，否则截图、Excel、发票文件会写到不存在的盘符。

| 配置键 | 当前路径 |
|---|---|
| `customize-config.base-path` | `D:\financialExcel` |
| `customize-config.screen-img-path` | `E:\\file\imgs` |
| `customize-config.pay-img-path` | `E:\\file\payImgs` |
| `customize-config.screen-bank-path` | `E:\\file\financialBank` |
| `oc.screenshot-root` | `E:\\file\oc-screenshots` |
| `oc.output-root` | `D:\tax_output` |
| `invoice-files.root` | `E:\\file\invoice-files` |
| `oc.screenshot-base-url` / `invoice-files.base-url` | `http://150.139.141.142:8888/api` |
| `static-url.base-url` | `https://www.qingyicloud.com/` |

### 个人覆盖

在 `bs-server/src/main/resources/application-local.yml` 写只属于自己的账号（该文件按约定不进版本库），启动加 profile `local`：

```yaml
spring:
  datasource:
    username: root
    password: 你的本机密码
  mail:
    username: notify@example.com
    password: 邮箱授权码
qwen:
  api-key: 你的 DashScope Key
```

```bash
./gradlew :bs-server:bootRun --args="--spring.profiles.active=app,dev,local"
```

## 2026-11-25 17:07:56
- 例行仓库维护与状态更新
- 处理待回应的Issue与PR

## 2026-11-30 15:27:43
注意事项
- application中明文保存生产环境数据，为10000+户的财税客户数据，建议不要直接打包，存放于.env文件中
- 日常业务开发建议优先进入 `dev`，可以直接提交，或从 `dev` 拉功能分支后合回。`test` 保持保护分支，Developer 和 Maintainer 可以在本地正常合并 `dev` 后直接 `push`，也允许直接提交测试修复，MR 可选，继续禁止强推；直接在 `test` 修复的问题应及时正常合回 `dev`，避免修复只保留在测试分支。
发布流程仍为 `dev → test → prod`。`prod` 为保护分支，禁止直接推送和强推，仅通过 `test → prod` 合并请求（MR）接收已验收范围，由 Maintainer 合并。跨环境合并保留完整提交历史，禁用 squash，不使用 cherry-pick 代替正常合并。


-- financial 表结构（仅 DDL，不含数据）
-- 来源：生产库 MySQL 150.139.141.142:3306 / 库 financial
---        DB_CONNECTION=mysql
---        DB_HOST=150.139.141.142
---        DB_PORT=3306
---        DB_DATABASE=financial
---        DB_USERNAME=qy
---        DB_PASSWORD=qykj@123
---        DB_CHARSET=utf8mb4
-- 导出时间：2026-12-03
-- 说明：业务表前缀 fxy_financial_；多数业务表主键为 (id, account_sets_id)


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `account_sets_code` (
  `tax_num` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '账套id',
  `tax_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '个税密码'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='个税密码临时表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `flyway_schema_history` (
  `installed_rank` int NOT NULL,
  `version` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `script` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `checksum` int DEFAULT NULL,
  `installed_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `execution_time` int NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`) USING BTREE,
  KEY `flyway_schema_history_s_idx` (`success`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_set_profile` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `created_at` datetime(6) NOT NULL COMMENT '创建时间',
  `effective_from` date DEFAULT NULL COMMENT '生效起始日（可选，xiaowei 按 period 过滤）',
  `effective_to` date DEFAULT NULL COMMENT '生效结束日（可选）',
  `enabled` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否启用（true=启用，false=软删）',
  `priority` int NOT NULL DEFAULT '0' COMMENT '优先级（数字大优先）',
  `prompt` text COMMENT '自然语言提示词（LLM 用，FN 透传不解析）',
  `rules` json DEFAULT NULL COMMENT '结构化规则 JSON（xiaowei 端 rule_template，FN 透传不解析）',
  `section_key` varchar(64) NOT NULL DEFAULT '' COMMENT '同类型多条用的子键（约定空时用 default 或空串）',
  `section_type` varchar(32) NOT NULL COMMENT '画像类别（business_rule/carryover_rule/note/industry/exception/tax_policy）',
  `source` varchar(32) NOT NULL DEFAULT 'accountant_custom' COMMENT '来源：auto_matched/accountant_custom/accountant_reviewed/system_suggested',
  `title` varchar(128) DEFAULT NULL COMMENT '简短标题',
  `updated_at` datetime(6) NOT NULL COMMENT '更新时间',
  `updated_by` bigint DEFAULT NULL COMMENT '更新人 ID（BT 编辑器写回时填）',
  `confidence` decimal(4,3) DEFAULT NULL COMMENT '置信度 0-1（学习/AI 建议用，降级链判高/低置信）；会计录入为 null',
  `status` varchar(16) NOT NULL DEFAULT 'active' COMMENT '状态：active(生效)/pending_review(待确认)/disabled(软删)',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uk_acc_section` (`account_sets_id`,`section_type`,`section_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='账套画像';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_set_subject_override` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `biz_meaning` varchar(64) NOT NULL COMMENT '业务含义（如「主营业务收入」「应交税费-销项税额」）',
  `created_at` datetime(6) NOT NULL COMMENT '创建时间',
  `source` varchar(32) NOT NULL DEFAULT 'accountant_custom' COMMENT '来源：auto_matched/accountant_custom/accountant_reviewed/system_suggested',
  `subject_code` varchar(32) DEFAULT NULL COMMENT '冗余字段：科目编码',
  `subject_id` bigint NOT NULL COMMENT '映射到的科目 ID',
  `subject_name` varchar(128) DEFAULT NULL COMMENT '冗余字段：科目全名',
  `updated_at` datetime(6) NOT NULL COMMENT '更新时间',
  `updated_by` varchar(64) DEFAULT NULL COMMENT '更新人（BT 编辑器写回时填；OpenAPI 匿名写入时为 null）',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uk_account_set_biz` (`account_sets_id`,`biz_meaning`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='账套级科目覆写';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_standard` enum('BUSINESS','BUSINESS20191','BUSINESS20192','FARMER','NONGOVERNMENTAL','SMALL_BUSINESS') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '会计准则',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单位所在地',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单位名称',
  `create_date` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `creator_id` bigint DEFAULT NULL COMMENT '创建人',
  `credit_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '统一社会信用代码',
  `current_account_date` date DEFAULT NULL COMMENT '当前记账年月',
  `enable_date` date DEFAULT NULL COMMENT '账套启用年月',
  `encoding` json DEFAULT NULL COMMENT '科目编码方式',
  `industry` int DEFAULT NULL COMMENT '行业',
  `subject_category` json DEFAULT NULL COMMENT '科目类别',
  `vat_type` enum('COMMONLY','SMALL_SCALE') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '增值税种类',
  `voucher_reviewed` bit(1) DEFAULT b'1' COMMENT '凭证是否需要审核',
  `effective_date` date DEFAULT NULL COMMENT '有效日期',
  `imported` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是导入账套',
  `sync_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '导入来源',
  `assets` bit(1) NOT NULL DEFAULT b'1' COMMENT '固定资产模块',
  `cashier_module` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否启用出纳模块',
  `fixed_asset_module` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否启用固定资产模块',
  `journal` bit(1) NOT NULL DEFAULT b'1' COMMENT '资金模块',
  `ast_id` bigint DEFAULT NULL COMMENT '模板ID',
  `electricity_tax_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '电税密码',
  `province` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '省份',
  `electricity_tax_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '电税手机号',
  `zero_declarations` bit(1) DEFAULT b'0' COMMENT '是否是零申报0不是，1是',
  `reset_status` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否重分类',
  `deactivated` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否停用',
  `individual_tax_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '个税密码',
  `tax_flag` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `individual_tax` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '是否能报个税',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `display_order` int DEFAULT NULL COMMENT '首页显示顺序',
  `oc_instance_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '绑定的OpenClaw实例编号，如OC-01，为空则自动分配',
  `login_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT 'officer' COMMENT '税务登录渠道：officer/proxy/legal_person/ca',
  `star_rating` int DEFAULT '0' COMMENT '客户星级（0-5）',
  `ai_profile` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT 'AI分析用企业简介：主营业务、进销项特征等，供AI做账时参考',
  `step_config` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '任务步骤执行模式：auto=自动执行，manual=人工确认后执行',
  `business_scope` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '企业经营范围',
  `individual_business` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否个体工商户',
  `industry_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '行业代码（国标GB/T 4754）',
  `industry_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '行业名称',
  `company_org_type` varchar(128) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '企业类型/组织形式（天眼查原文）',
  `invoice_collect_mode` enum('MONTHLY','QUARTERLY') COLLATE utf8mb4_bin DEFAULT 'QUARTERLY' COMMENT '发票采集模式：QUARTERLY 季度（默认）/ MONTHLY 月度，仅小规模生效',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_accounting_status` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `period` date NOT NULL COMMENT '账期（月份首日）',
  `result` int DEFAULT NULL COMMENT '做账执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `status` int DEFAULT NULL COMMENT '做账状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_as_accounting_status_as_period` (`account_sets_id`,`period`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='做账状态表（按账套+账期一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_copy2` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_standard` enum('BUSINESS','BUSINESS20191','BUSINESS20192','FARMER','NONGOVERNMENTAL','SMALL_BUSINESS') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '会计准则',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单位所在地',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单位名称',
  `create_date` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `creator_id` bigint DEFAULT NULL COMMENT '创建人',
  `credit_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '统一社会信用代码',
  `current_account_date` date DEFAULT NULL COMMENT '当前记账年月',
  `enable_date` date DEFAULT NULL COMMENT '账套启用年月',
  `encoding` json DEFAULT NULL COMMENT '科目编码方式',
  `industry` int DEFAULT NULL COMMENT '行业',
  `subject_category` json DEFAULT NULL COMMENT '科目类别',
  `vat_type` enum('COMMONLY','SMALL_SCALE') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '增值税种类',
  `voucher_reviewed` bit(1) DEFAULT b'1' COMMENT '凭证是否需要审核',
  `effective_date` date DEFAULT NULL COMMENT '有效日期',
  `imported` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是导入账套',
  `sync_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '导入来源',
  `assets` bit(1) NOT NULL DEFAULT b'1' COMMENT '固定资产模块',
  `cashier_module` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否启用出纳模块',
  `fixed_asset_module` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否启用固定资产模块',
  `journal` bit(1) NOT NULL DEFAULT b'1' COMMENT '资金模块',
  `ast_id` bigint DEFAULT NULL COMMENT '模板ID',
  `electricity_tax_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '电税密码',
  `province` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '省份',
  `electricity_tax_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '电税手机号',
  `zero_declarations` bit(1) DEFAULT b'0' COMMENT '是否是零申报0不是，1是',
  `reset_status` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否重分类',
  `deactivated` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否停用',
  `individual_tax_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '个税密码',
  `tax_flag` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_individual_tax_status` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `period` date NOT NULL COMMENT '账期（月份首日）',
  `result` int DEFAULT NULL COMMENT '个税执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `status` int DEFAULT NULL COMMENT '个税状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_as_individual_tax_status_as_period` (`account_sets_id`,`period`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='个税状态主表（按账套+账期一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_individual_tax_status_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID（冗余便于查询）',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `individual_tax_status_id` bigint NOT NULL COMMENT '个税主表ID',
  `result` int DEFAULT NULL COMMENT '个税执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `screenshot_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '截图URL',
  `status` int DEFAULT NULL COMMENT '个税状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `tax_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '个税种类',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='个税状态子表（按个税种类一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_initial_balance_status` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `result` int DEFAULT NULL COMMENT '期初执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `status` int DEFAULT NULL COMMENT '期初状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_as_initial_balance_account_sets` (`account_sets_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='期初录入状态表（按账套一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_invoice_status` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `period` date NOT NULL COMMENT '账期（月份首日）',
  `result` int DEFAULT NULL COMMENT '取票执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `status` int DEFAULT NULL COMMENT '取票状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `deleted` int DEFAULT '0' COMMENT '是否删除：0 否 1 是',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_as_invoice_status_as_period` (`account_sets_id`,`period`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='取票状态主表（按账套+账期一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_invoice_status_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID（冗余便于查询）',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `invoice_status_id` bigint NOT NULL COMMENT '取票主表ID',
  `invoice_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '发票种类',
  `result` int DEFAULT NULL COMMENT '取票执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `screenshot_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '取票截图URL',
  `status` int DEFAULT NULL COMMENT '取票状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `diff_tax_total` decimal(18,2) DEFAULT NULL COMMENT '销进项差额：销项-进项',
  `input_tax_total` decimal(18,2) DEFAULT NULL COMMENT '进项税额合计',
  `output_tax_total` decimal(18,2) DEFAULT NULL COMMENT '销项税额合计',
  `deleted` int DEFAULT '0' COMMENT '是否删除：0 否 1 是',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='取票状态子表（按发票种类一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_notes` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID（唯一标识）',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '随手记内容',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_account_sets_id` (`account_sets_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=6646 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='账套随手记';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_tax_status` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键（对应子表 tax_id）',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `period` date NOT NULL COMMENT '账期（月份首日）',
  `result` int DEFAULT NULL COMMENT '报税执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `status` int DEFAULT NULL COMMENT '报税状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `deleted` int DEFAULT '0' COMMENT '是否删除：0 否 1 是',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_as_tax_status_as_period` (`account_sets_id`,`period`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报税状态主表（按账套+账期一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_tax_status_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键（对应原表 tax_id）',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID（冗余便于查询）',
  `company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '账套名称（可冗余）',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `result` int DEFAULT NULL COMMENT '报税执行结果：-1 未加入 0 未执行 1 成功 2 失败',
  `result_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '结果描述或失败原因',
  `screenshot_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '报税截图URL',
  `status` int DEFAULT NULL COMMENT '报税状态：-1 未加入 0 未执行 1 进行中 2 失败 3 成功',
  `tax_end_time` date DEFAULT NULL COMMENT '报税截止时间',
  `tax_state` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '原始报税状态文案',
  `tax_status_id` bigint NOT NULL COMMENT '报税主表ID',
  `tax_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '报税类型/税种',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `deleted` int DEFAULT '0' COMMENT '是否删除：0 否 1 是',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报税状态子表（每条报税类型一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_account_sets_template` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_standard` enum('BUSINESS','BUSINESS20191','BUSINESS20192','FARMER','NONGOVERNMENTAL','SMALL_BUSINESS') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '会计准则',
  `encoding` json DEFAULT NULL COMMENT '编码规则',
  `last_update_time` datetime(6) DEFAULT NULL,
  `subject_category` json DEFAULT NULL COMMENT '科目类别',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目模板名称',
  `vat_type` enum('COMMONLY','SMALL_SCALE') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '增值税类型',
  `enabled` bit(1) DEFAULT b'1' COMMENT '是否启用',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_accounting_category` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `can_edit` bit(1) DEFAULT b'1' COMMENT '是否可编辑',
  `category_type` enum('CASH_FLOW','CUSTOMER','CUSTOMIZATION','DEPARTMENT','EMPLOYEE','ORGANIZATION','PROJECT','STOCKS','VENDOR') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '辅助类别',
  `columns` json DEFAULT NULL COMMENT '辅助项列',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '辅助核算类别',
  `system_default` bit(1) DEFAULT b'0' COMMENT '系统默认',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_accounting_category_details` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `cus_column_0` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_1` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_10` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_11` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_12` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_13` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_14` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_15` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_2` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_3` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_4` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_5` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_6` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_7` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_8` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `cus_column_9` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_admin` (
  `id` bigint NOT NULL COMMENT '主键',
  `create_time` datetime(6) DEFAULT NULL,
  `enabled` bit(1) DEFAULT b'1' COMMENT '是否超级管理员',
  `last_ip` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '最后登录IP',
  `last_login_time` datetime(6) DEFAULT NULL,
  `master` bit(1) DEFAULT b'0' COMMENT '是否超级管理员',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '管理员姓名',
  `password` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '管理员密码',
  `telephone` varchar(18) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '管理员电话',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `UK_lsseybko2svlk1tos914yrjuv` (`telephone`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_all_task` (
  `task_id` bigint NOT NULL COMMENT '任务id',
  `task_time` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '任务开始时间',
  `task_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '任务类型',
  `task_all_count` int DEFAULT NULL COMMENT '账套个数',
  `task_success_count` int DEFAULT NULL COMMENT '任务成功个数',
  `task_fail_count` int DEFAULT NULL COMMENT '任务失败个数',
  `task_creater_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '任务的发起人',
  PRIMARY KEY (`task_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_app_config` (
  `id` bigint NOT NULL COMMENT '主键',
  `about` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '关于我们',
  `company` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '公司名称',
  `copyright` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'Copyright',
  `home_logo` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '主页logo',
  `login_logo` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '登录界面Logo',
  `login_slogan` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '登录界面标语',
  `login_sub_slogan` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '登录界面子标语',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '系统名称',
  `qr_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客服二维码',
  `experience_days` int DEFAULT '30' COMMENT '账套默认体验天数',
  `register` bit(1) DEFAULT b'1' COMMENT '启用注册',
  `account_sets_num` int DEFAULT '2' COMMENT '用户默认授权账套数量',
  `icp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备案号',
  `notice` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT '' COMMENT '顶部公告',
  `user_num` int NOT NULL DEFAULT '2' COMMENT '用户默认可关联用户数量',
  `login_left_bg` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '登录页左侧背景',
  `login_left_ch` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '登录页左侧插画',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_assets` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `add_type` bigint DEFAULT '1' COMMENT '增加方式',
  `assets_clean_subject_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '资产清理科目',
  `assets_subject_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '资产科目',
  `assets_type_id` bigint DEFAULT NULL COMMENT '资产类别',
  `before_year_total_depreciation` decimal(38,2) DEFAULT NULL COMMENT '以前年度累计折旧',
  `code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '编码',
  `create_date_time` datetime(6) DEFAULT NULL,
  `current_month_depreciation` decimal(38,2) DEFAULT NULL COMMENT '每月折旧额',
  `depreciation_expense_subject_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '折旧费用科目',
  `depreciation_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '折旧方法',
  `dept_id` bigint DEFAULT NULL COMMENT '使用部门',
  `dispose_check_date` date DEFAULT NULL COMMENT '处置期间',
  `dispose_type` tinyint DEFAULT NULL COMMENT '处置类型',
  `entry_date` date DEFAULT NULL COMMENT '录入期间',
  `expect_residual_rate` decimal(38,2) DEFAULT NULL COMMENT '预计残值',
  `expect_use_month` int DEFAULT NULL COMMENT '预计使用月份',
  `is_period` bit(1) DEFAULT b'0' COMMENT '周期',
  `is_voucher` bit(1) DEFAULT b'0' COMMENT '是否生成凭证',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '资产名称',
  `original_value` decimal(38,2) DEFAULT NULL COMMENT '资产原值',
  `reduce_date` date DEFAULT NULL COMMENT '状态',
  `reduce_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '减少类型',
  `remaining_use_month` int DEFAULT NULL COMMENT '剩余使用月份',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `residual_rate` decimal(38,2) DEFAULT NULL COMMENT '残值率',
  `specification` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '型号规格',
  `start_date` date DEFAULT NULL COMMENT '购买日期',
  `status` int DEFAULT '1' COMMENT '状态',
  `supplier` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '供货商',
  `total_depreciation` decimal(38,2) DEFAULT NULL COMMENT '累计折旧',
  `total_depreciation_subject_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '累计折旧科目',
  `use_month` int DEFAULT NULL COMMENT '使用期限',
  `year_total_depreciation` decimal(38,2) DEFAULT NULL COMMENT '本年累计折旧',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `UKca1eots3eh6be8p2hrwu4cynh` (`account_sets_id`,`code`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_assets_change` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `after_change` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '变动后',
  `assets_id` bigint DEFAULT NULL COMMENT '固定资产ID',
  `before_change` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '变动前',
  `change_type` enum('使用年限调整','原值调整','折旧方法调整','新增','状态修改','科目调整','累计折旧调整','资产处置','部门转移') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '变动单类型',
  `check_date` date DEFAULT NULL COMMENT '期间年月',
  `check_month` int DEFAULT NULL COMMENT '期间月',
  `check_year` int DEFAULT NULL COMMENT '期间年',
  `create_date` date DEFAULT NULL,
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证id',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_assets_depreciation` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `cancel` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否可以取消',
  `check_date` date DEFAULT NULL COMMENT '期间日期',
  `check_month` int DEFAULT NULL COMMENT '期间月',
  `check_year` int DEFAULT NULL COMMENT '期间年',
  `status` int NOT NULL DEFAULT '1' COMMENT '是否已折旧',
  `voucher_id` bigint DEFAULT NULL COMMENT '关联凭证',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `UK7r8lpb30mrq4n9i31g513ojg` (`account_sets_id`,`check_date`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_assets_detail` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `assert_id` bigint DEFAULT NULL COMMENT '资产ID',
  `change_id` bigint DEFAULT NULL COMMENT '变更ID',
  `check_date` date DEFAULT NULL COMMENT '期间',
  `depreciation_balance` decimal(38,2) DEFAULT NULL COMMENT '折旧余额',
  `depreciation_credit` decimal(38,2) DEFAULT NULL COMMENT '贷方折旧',
  `depreciation_debit` decimal(38,2) DEFAULT NULL COMMENT '折旧值',
  `depreciation_id` bigint DEFAULT NULL COMMENT '折旧ID',
  `dept_id` bigint DEFAULT NULL COMMENT '部门Id',
  `dept_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '部门',
  `digest` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '摘要',
  `impairment_balance` decimal(38,2) DEFAULT NULL COMMENT '减值余额',
  `impairment_credit` decimal(38,2) DEFAULT NULL COMMENT '贷方减值',
  `impairment_debit` decimal(38,2) DEFAULT NULL COMMENT '减值准备',
  `net_value` decimal(38,2) DEFAULT NULL COMMENT '净值',
  `original_balance` decimal(38,2) DEFAULT NULL COMMENT '原余额',
  `original_credit` decimal(38,2) DEFAULT NULL COMMENT '借方原值',
  `original_debit` decimal(38,2) DEFAULT NULL COMMENT '原值',
  `use_state` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '使用状态',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证ID',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_assets_type` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '编码',
  `cost_account` bigint DEFAULT NULL COMMENT '费用科目 code',
  `depreciation_account` bigint DEFAULT NULL COMMENT '折旧科目  code',
  `depreciation_method` enum('不折旧','平均年限法') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '折旧方法',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `residual_rate` decimal(38,2) DEFAULT NULL COMMENT '残值率',
  `use_month` int DEFAULT NULL COMMENT '使用期限',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_attachment` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `bak_time` datetime(6) DEFAULT NULL COMMENT '文件上��时间',
  `file_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件类型',
  `path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件文件路径',
  `size` bigint DEFAULT NULL COMMENT '文件大小',
  `storage_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件存储标题',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件原始标题',
  `type` enum('voucher','journal') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '上传类型',
  `user_id` bigint DEFAULT NULL COMMENT '文件上传人',
  `source_id` bigint DEFAULT NULL COMMENT '来源ID',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='账套上传文件信息';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_auto_backup_config` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `backup_day` int DEFAULT NULL COMMENT '每月备份日',
  `enabled` bit(1) DEFAULT b'0' COMMENT '是否启用自动备份',
  `mail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备份发送邮箱',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_autobackupconfig` (`account_sets_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='自动备份配置';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_auxiliary_detail` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `cal_col` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '辅助项目组合值',
  `details` json DEFAULT NULL COMMENT '辅助项目组合值',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_auxiliarydetail` (`account_sets_id`,`cal_col`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_backup` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `bak_time` datetime(6) DEFAULT NULL COMMENT '备份时间',
  `bak_type` int DEFAULT NULL COMMENT '备份类型',
  `path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备份文件路径',
  `size` bigint DEFAULT NULL COMMENT '备份大小',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备份标题',
  `user_id` bigint DEFAULT NULL COMMENT '备份人',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_balance` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `adjust_period` int NOT NULL DEFAULT '0' COMMENT '调整期',
  `auxiliary_detail_id` bigint NOT NULL DEFAULT '0' COMMENT '辅助核算维度',
  `begin_balance` decimal(19,6) NOT NULL COMMENT '期初本币金额',
  `begin_balance_for` decimal(19,6) NOT NULL COMMENT '期初原币金额',
  `begin_credit_balance` decimal(19,6) NOT NULL COMMENT '期初贷方本币金额',
  `begin_credit_balance_for` decimal(19,6) NOT NULL COMMENT '期初贷方原币金额',
  `begin_debit_balance` decimal(19,6) NOT NULL COMMENT '期初借方本币金额',
  `begin_debit_balance_for` decimal(19,6) NOT NULL COMMENT '期初借方原币金额',
  `begin_quantity` decimal(19,6) NOT NULL COMMENT '期初数量',
  `credit` decimal(19,6) NOT NULL COMMENT '贷方本币金额',
  `credit_for` decimal(19,6) NOT NULL COMMENT '贷方原币金额',
  `credit_quantity` decimal(19,6) NOT NULL COMMENT '本期贷方累计数量',
  `currency_id` bigint NOT NULL DEFAULT '0' COMMENT '币别',
  `date` date NOT NULL COMMENT '期间年月',
  `debit` decimal(19,6) NOT NULL COMMENT '借方本币金额',
  `debit_for` decimal(19,6) NOT NULL COMMENT '借方原币金额',
  `debit_quantity` decimal(19,6) NOT NULL COMMENT '本期借方累计数量',
  `end_balance` decimal(19,6) NOT NULL COMMENT '期末本币金额',
  `end_balance_for` decimal(19,6) NOT NULL COMMENT '期末原币金额',
  `end_credit_balance` decimal(19,6) NOT NULL COMMENT '期末贷方本币金额',
  `end_credit_balance_for` decimal(19,6) NOT NULL COMMENT '期末贷方原币金额',
  `end_debit_balance` decimal(19,6) NOT NULL COMMENT '期末借方本币金额',
  `end_debit_balance_for` decimal(19,6) NOT NULL COMMENT '期末借方原币金额',
  `end_quantity` decimal(19,6) NOT NULL COMMENT '期末数量',
  `period` int NOT NULL COMMENT '期间',
  `subject_id` bigint NOT NULL COMMENT '科目',
  `year` int NOT NULL COMMENT '年',
  `year_total` decimal(19,6) NOT NULL COMMENT '年初本币金额',
  `year_total_begin_credit` decimal(19,6) NOT NULL COMMENT '年初贷方本币金额',
  `year_total_begin_credit_for` decimal(19,6) NOT NULL COMMENT '年初贷方外币金额',
  `year_total_begin_debit` decimal(19,6) NOT NULL COMMENT '年初借方本币金额',
  `year_total_begin_debit_for` decimal(19,6) NOT NULL COMMENT '年初借方外币金额',
  `year_total_credit` decimal(19,6) NOT NULL COMMENT '本年累计贷方本币金额',
  `year_total_credit_for` decimal(19,6) NOT NULL COMMENT '本年累计贷方原币金额',
  `year_total_credit_quantity` decimal(19,6) NOT NULL COMMENT '本年贷方累计数量',
  `year_total_debit` decimal(19,6) NOT NULL COMMENT '本年累计借方本币金额',
  `year_total_debit_for` decimal(19,6) NOT NULL COMMENT '本年累计借方原币金额',
  `year_total_debit_quantity` decimal(19,6) NOT NULL COMMENT '本年借方累计数量',
  `year_total_for` decimal(19,6) NOT NULL COMMENT '年初原币金额',
  `year_total_quantity` decimal(19,6) NOT NULL COMMENT '年初累计数量',
  `end_credit_quantity` decimal(19,6) NOT NULL COMMENT '本期期末贷方累计数量',
  `end_debit_quantity` decimal(19,6) NOT NULL COMMENT '本期期末借方累计数量',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_balance_asac` (`account_sets_id`,`subject_id`,`auxiliary_detail_id`,`currency_id`,`year`,`period`) USING BTREE,
  KEY `idx_balance_accountsets_year_period` (`account_sets_id`,`year`,`period`) USING BTREE,
  KEY `idx_balance_accountsets_date` (`account_sets_id`,`date`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_balance_cash_flow` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `adjust_period` int NOT NULL DEFAULT '0' COMMENT '调整期',
  `auxiliary_detail_id` bigint NOT NULL DEFAULT '0' COMMENT '辅助核算维度',
  `begin_balance` decimal(19,6) NOT NULL COMMENT '期初本币金额',
  `begin_balance_for` decimal(19,6) NOT NULL COMMENT '期初原币金额',
  `begin_credit_balance` decimal(19,6) NOT NULL COMMENT '期初贷方本币金额',
  `begin_credit_balance_for` decimal(19,6) NOT NULL COMMENT '期初贷方原币金额',
  `begin_debit_balance` decimal(19,6) NOT NULL COMMENT '期初借方本币金额',
  `begin_debit_balance_for` decimal(19,6) NOT NULL COMMENT '期初借方原币金额',
  `begin_quantity` decimal(19,6) NOT NULL COMMENT '期初数量',
  `credit` decimal(19,6) NOT NULL COMMENT '贷方本币金额',
  `credit_for` decimal(19,6) NOT NULL COMMENT '贷方原币金额',
  `credit_quantity` decimal(19,6) NOT NULL COMMENT '本期贷方累计数量',
  `currency_id` bigint NOT NULL DEFAULT '0' COMMENT '币别',
  `date` date NOT NULL COMMENT '期间年月',
  `debit` decimal(19,6) NOT NULL COMMENT '借方本币金额',
  `debit_for` decimal(19,6) NOT NULL COMMENT '借方原币金额',
  `debit_quantity` decimal(19,6) NOT NULL COMMENT '本期借方累计数量',
  `end_balance` decimal(19,6) NOT NULL COMMENT '期末本币金额',
  `end_balance_for` decimal(19,6) NOT NULL COMMENT '期末原币金额',
  `end_credit_balance` decimal(19,6) NOT NULL COMMENT '期末贷方本币金额',
  `end_credit_balance_for` decimal(19,6) NOT NULL COMMENT '期末贷方原币金额',
  `end_credit_quantity` decimal(19,6) NOT NULL COMMENT '本期期末贷方累计数量',
  `end_debit_balance` decimal(19,6) NOT NULL COMMENT '期末借方本币金额',
  `end_debit_balance_for` decimal(19,6) NOT NULL COMMENT '期末借方原币金额',
  `end_debit_quantity` decimal(19,6) NOT NULL COMMENT '本期期末借方累计数量',
  `end_quantity` decimal(19,6) NOT NULL COMMENT '期末数量',
  `period` int NOT NULL COMMENT '期间',
  `subject_id` bigint NOT NULL COMMENT '科目',
  `year` int NOT NULL COMMENT '年',
  `year_total` decimal(19,6) NOT NULL COMMENT '年初本币金额',
  `year_total_begin_credit` decimal(19,6) NOT NULL COMMENT '年初贷方本币金额',
  `year_total_begin_credit_for` decimal(19,6) NOT NULL COMMENT '年初贷方外币金额',
  `year_total_begin_debit` decimal(19,6) NOT NULL COMMENT '年初借方本币金额',
  `year_total_begin_debit_for` decimal(19,6) NOT NULL COMMENT '年初借方外币金额',
  `year_total_credit` decimal(19,6) NOT NULL COMMENT '本年累计贷方本币金额',
  `year_total_credit_for` decimal(19,6) NOT NULL COMMENT '本年累计贷方原币金额',
  `year_total_credit_quantity` decimal(19,6) NOT NULL COMMENT '本年贷方累计数量',
  `year_total_debit` decimal(19,6) NOT NULL COMMENT '本年累计借方本币金额',
  `year_total_debit_for` decimal(19,6) NOT NULL COMMENT '本年累计借方原币金额',
  `year_total_debit_quantity` decimal(19,6) NOT NULL COMMENT '本年借方累计数量',
  `year_total_for` decimal(19,6) NOT NULL COMMENT '年初原币金额',
  `year_total_quantity` decimal(19,6) NOT NULL COMMENT '年初累计数量',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_balance_cash_flow_asac` (`account_sets_id`,`subject_id`,`auxiliary_detail_id`,`currency_id`,`year`,`period`) USING BTREE,
  KEY `idx_balance_cash_flow_accountsets_year_period` (`account_sets_id`,`year`,`period`) USING BTREE,
  KEY `idx_balance_cash_flow_accountsets_date` (`account_sets_id`,`date`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_balance_initial` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `auxiliary_detail_id` bigint NOT NULL DEFAULT '0' COMMENT '辅助核算维度',
  `begin_balance` decimal(19,6) NOT NULL COMMENT '期初本币金额',
  `begin_balance_for` decimal(19,6) NOT NULL COMMENT '期初原币金额',
  `begin_quantity` decimal(19,6) NOT NULL COMMENT '期初数量',
  `currency_id` bigint NOT NULL DEFAULT '0' COMMENT '币别',
  `subject_id` bigint NOT NULL COMMENT '科目',
  `year_total` decimal(19,6) NOT NULL COMMENT '年初本币金额',
  `year_total_credit` decimal(19,6) NOT NULL COMMENT '本年累计贷方本币金额',
  `year_total_credit_for` decimal(19,6) NOT NULL COMMENT '本年累计贷方原币金额',
  `year_total_credit_quantity` decimal(19,6) NOT NULL COMMENT '本年贷方累计数量',
  `year_total_debit` decimal(19,6) NOT NULL COMMENT '本年累计借方本币金额',
  `year_total_debit_for` decimal(19,6) NOT NULL COMMENT '本年累计借方原币金额',
  `year_total_debit_quantity` decimal(19,6) NOT NULL COMMENT '本年借方累计数量',
  `year_total_for` decimal(19,6) NOT NULL COMMENT '年初原币金额',
  `year_total_quantity` decimal(19,6) NOT NULL COMMENT '本年借方累计数量',
  `credit_quantity` decimal(19,6) NOT NULL COMMENT '期初贷数量',
  `debit_quantity` decimal(19,6) NOT NULL COMMENT '期初借数量',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_balance_initial_asac` (`account_sets_id`,`subject_id`,`auxiliary_detail_id`,`currency_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bank_import_pattern` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `counterparty` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '对方户名（精确匹配）',
  `io_type_direction` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收支方向：收/支',
  `io_type_id` bigint DEFAULT NULL COMMENT '收支类别ID',
  `io_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收支类别名称（冗余，供AI直接读取）',
  `last_used_at` datetime(6) DEFAULT NULL COMMENT '最近使用时间',
  `match_count` int DEFAULT NULL COMMENT '匹配使用次数',
  `subject_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '对方科目编码（冗余，供AI直接读取）',
  `subject_id` bigint DEFAULT NULL COMMENT '对方科目ID',
  `subject_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '对方科目名称（冗余，供AI直接读取）',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `UKaetq0sesxg2oib8tu6kr2gw95` (`account_sets_id`,`counterparty`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='银行流水-AI学习规律表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bank_lib` (
  `id` bigint NOT NULL COMMENT '主键',
  `bank_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '银行编码',
  `bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '银行名称',
  `enabled` int DEFAULT NULL COMMENT '是否启用 0否 1是',
  `is_auto_recognize` int DEFAULT NULL COMMENT '是否自动识别 0否 1是',
  `is_delete` int DEFAULT '0' COMMENT '是否删除 0否 1是',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='银行库';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bank_opposite_subject_mapping` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `account_id` bigint NOT NULL COMMENT '本公司银行账户ID',
  `opposite_account_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '对方户名',
  `subject_id` bigint NOT NULL COMMENT '会计科目ID',
  `subject_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目名称',
  `subject_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目编码',
  `create_date` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `creator_id` bigint DEFAULT NULL COMMENT '创建人',
  `update_date` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_account_sets_account_opposite` (`account_sets_id`,`account_id`,`opposite_account_name`) USING BTREE,
  KEY `idx_account_sets_id` (`account_sets_id`) USING BTREE,
  KEY `idx_account_id` (`account_id`) USING BTREE,
  KEY `idx_subject_id` (`subject_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='银行对方科目映射表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bank_statement` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `create_id` bigint DEFAULT NULL COMMENT '创建人',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `is_delete` int DEFAULT NULL COMMENT '是否删除 0-否 1-是',
  `period` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '账期，格式 YYYY-MM，上传时由用户指定',
  `bank_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '银行名称（导入时识别或用户指定）',
  `cashier_account_id` bigint DEFAULT NULL COMMENT '关联系统银行账户ID',
  `detail_count` int DEFAULT NULL COMMENT '解析明细数',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '原始上传文件名',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='银行流水数据表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bank_statement_detail` (
  `id` bigint NOT NULL COMMENT '主键',
  `bank_name` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '银行名称',
  `bank_statement_id` bigint DEFAULT NULL COMMENT '流水ID',
  `business_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '业务类型',
  `currency_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '货币类型',
  `is_delete` int DEFAULT NULL COMMENT '是否删除 0-否 1-是',
  `pay_account_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '付款人账号',
  `pay_bank_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '付款人开户行名称',
  `pay_bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '付款人开户行号',
  `pay_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '付款人名称',
  `receive_account_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收款人账号',
  `receive_bank_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收款人开户行名称',
  `receive_bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收款人开户行号',
  `receive_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收款人名称',
  `remarks` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '备注',
  `trade_amount` decimal(20,4) DEFAULT NULL COMMENT '交易金额',
  `trade_date` datetime(6) DEFAULT NULL COMMENT '交易日期',
  `transaction_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '交易类型',
  `cashier_journal_id` bigint DEFAULT NULL COMMENT '关联日记账ID（AI处理后回写，null表示未处理）',
  `voucher_id` bigint DEFAULT NULL COMMENT '关联凭证ID（xiaowei生成凭证后回写，null表示未做账）',
  `account_number` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '本方账号（从流水文件提取）',
  `account_set_id` bigint DEFAULT NULL COMMENT '账套ID',
  `balance` decimal(20,4) DEFAULT NULL COMMENT '交易后账户余额',
  `cashier_account_id` bigint DEFAULT NULL COMMENT '关联系统银行账户ID',
  `io_type_id` bigint DEFAULT NULL COMMENT '收支类别ID（AI匹配系统现有类别后回填）',
  `serial_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '银行流水号（原始唯一编号，用于去重）',
  `subject_id` bigint DEFAULT NULL COMMENT '对方科目ID（仅销售收入/服务收入/购买材料/工资社保类别时填入）',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `ix_bsd_voucher_id` (`voucher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='银行流水数据明细表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bi_report` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `config` json DEFAULT NULL COMMENT '报表名称',
  `create_time` datetime(6) DEFAULT NULL,
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '报表名称',
  `pos` int DEFAULT NULL COMMENT '排序',
  `tag` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '分组标记',
  `update_time` datetime(6) DEFAULT NULL,
  `vars` json DEFAULT NULL COMMENT '变量列表',
  `cells` json DEFAULT NULL COMMENT '单元格配置',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_bookkeeping_run_record` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `config_init_summary` json DEFAULT NULL COMMENT '初始化结果',
  `created_at` datetime(6) NOT NULL COMMENT '记录创建时间',
  `failed_steps` json DEFAULT NULL COMMENT '失败步骤',
  `period` varchar(10) NOT NULL COMMENT '账期 YYYY-MM',
  `run_at` datetime(6) NOT NULL COMMENT '做账触发时间',
  `run_id` varchar(64) NOT NULL COMMENT 'xiaowei 端 job_id（全局唯一）',
  `status` varchar(32) NOT NULL COMMENT '状态：success / partial_failed / failed',
  `summary_cn` text COMMENT '中文概览',
  `total_amount` decimal(20,2) DEFAULT NULL COMMENT '本次凭证总金额',
  `total_vouchers` int NOT NULL DEFAULT '0' COMMENT '本次生成凭证总数',
  `triggered_by` varchar(64) DEFAULT NULL COMMENT '触发来源：xiaowei / manual / scheduled',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uk_run_id` (`run_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='做账运行记录';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_cash_flow` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `category` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '现金流类别',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_cashier_account` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `balance` decimal(38,2) DEFAULT NULL COMMENT '余额',
  `card_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '银行卡号',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '账户编码',
  `currency_id` bigint DEFAULT NULL COMMENT '关联币别',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '账户名称',
  `subject_id` bigint DEFAULT NULL COMMENT '关联科目',
  `type` enum('现金','银行存款') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '账户类型',
  `category_val` json DEFAULT NULL COMMENT '科目关联的辅助信息',
  `auto_created` bit(1) NOT NULL DEFAULT b'0' COMMENT 'AI自动创建待会计确认（1=待确认）',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_cashieraccount_type_name` (`type`,`name`,`account_sets_id`) USING BTREE,
  UNIQUE KEY `uc_cashieraccount_type_code` (`type`,`code`,`account_sets_id`) USING BTREE,
  UNIQUE KEY `uc_cashieraccount_type` (`type`,`card_number`,`account_sets_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_cashier_io_type` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `type` enum('支','收') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '收支类型',
  `match_words` json DEFAULT NULL COMMENT '智能匹配摘要关键字',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_cashieraccount_type_name` (`type`,`name`,`account_sets_id`) USING BTREE,
  UNIQUE KEY `uc_cashieraccount_type_code` (`type`,`code`,`account_sets_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_cashier_io_type_voucher_template` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `direction` enum('借','贷') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '借贷方向',
  `io_type_id` bigint DEFAULT NULL COMMENT '收支类型',
  `journal_type` tinyint DEFAULT NULL COMMENT '账户类型',
  `subject_id` bigint DEFAULT NULL COMMENT '科目',
  `type` tinyint DEFAULT NULL COMMENT '收支类型',
  `word_id` bigint DEFAULT NULL COMMENT '凭证字',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `UKmqwsap2al6q8fvqa9xl8lyudt` (`account_sets_id`,`journal_type`,`io_type_id`,`direction`),
  CONSTRAINT `fxy_financial_cashier_io_type_voucher_template_chk_1` CHECK ((`journal_type` between 0 and 1)),
  CONSTRAINT `fxy_financial_cashier_io_type_voucher_template_chk_2` CHECK ((`type` between 0 and 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_cashier_journal` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `account_id` bigint DEFAULT NULL COMMENT '账户ID',
  `accounting_category_details_id` bigint DEFAULT NULL COMMENT '往来单位id',
  `accounting_category_id` bigint DEFAULT NULL COMMENT '往来单位类别ID',
  `balance` decimal(38,2) DEFAULT NULL COMMENT '余额',
  `bill_date` date DEFAULT NULL COMMENT '单据日期',
  `bill_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单据号',
  `cashier_transfer_id` bigint DEFAULT NULL COMMENT '转账账户ID',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '流水号',
  `credit` decimal(38,2) DEFAULT NULL COMMENT '贷方金额',
  `debit` decimal(38,2) DEFAULT NULL COMMENT '借方金额',
  `dept_category_details_id` bigint DEFAULT NULL COMMENT '部门ID',
  `dept_category_id` bigint DEFAULT NULL COMMENT '部门分类ID',
  `digest` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '摘要',
  `init` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否期初',
  `io_type_id` bigint DEFAULT NULL COMMENT '收支类别Id',
  `project_category_details_id` bigint DEFAULT NULL COMMENT '项目ID',
  `project_category_id` bigint DEFAULT NULL COMMENT '项目分类ID',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `serial` int DEFAULT NULL COMMENT '序列',
  `serial_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '序列号',
  `settlement_type_id` bigint DEFAULT NULL COMMENT '结算类型',
  `type` enum('现金','银行存款') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '账户类型',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证ID',
  `bill_list` json DEFAULT NULL COMMENT '附件',
  `subject_id` bigint DEFAULT NULL COMMENT '对方科目ID',
  `auxiliary` json DEFAULT NULL COMMENT '辅助核算',
  `creator_id` bigint DEFAULT NULL COMMENT '创建人',
  `opposite_account_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '对方户名',
  `transaction_postscript` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '交易附言',
  `import_time` datetime(6) DEFAULT NULL COMMENT '导入时间',
  `trade_date` date DEFAULT NULL COMMENT '原始交易日期',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_cashier_transfer` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `amount` decimal(38,2) DEFAULT NULL COMMENT '金额',
  `create_time` datetime(6) DEFAULT NULL COMMENT '生成时间',
  `digest` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '摘要',
  `in_account_id` bigint DEFAULT NULL COMMENT '转入账户ID',
  `out_account_id` bigint DEFAULT NULL COMMENT '转出账户ID',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `transfer_date` date DEFAULT NULL COMMENT '记账日期',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证ID',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_checkout` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `check_date` date NOT NULL COMMENT '期间年月',
  `check_month` int NOT NULL COMMENT '期间月',
  `check_year` int NOT NULL COMMENT '期间年',
  `status` int NOT NULL DEFAULT '0' COMMENT '状态，0,未结转损益、未结账,1,已结转损益、未结账,2,已结转损益、已结账',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_checkout_accountsetsid` (`account_sets_id`,`check_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_checkout_template` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `items` json DEFAULT NULL COMMENT '科目项',
  `pos` int DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模板名称',
  `voucher_word_id` bigint DEFAULT NULL COMMENT '凭证字',
  `is_default` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否默认',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_currency` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `exchange_rate` decimal(19,6) DEFAULT NULL COMMENT '汇率',
  `local_currency` bit(1) DEFAULT b'0' COMMENT '是否本位币',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_customer` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '经营地址',
  `category` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客户类别',
  `contact` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '联系人',
  `credit_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '统一社会信用代码',
  `tel_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '手机',
  `bank` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '开户行（开票必填）',
  `bank_account` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '银行账号（开票必填）',
  `taxpayer_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '购买方纳税人类型 GENERAL/SMALL_SCALE/INDIVIDUAL',
  `default_invoice_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '默认发票类型 SPECIAL/NORMAL/DIGITAL_NORMAL',
  `industry` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '所属行业',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '邮箱（发送 PDF 用）',
  `wechat_external_userid` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '企微外部联系人 ID',
  PRIMARY KEY (`account_sets_id`,`id`),
  KEY `idx_customer_wechat_uid` (`wechat_external_userid`),
  CONSTRAINT `fxy_financial_customer_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_customer_group` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `wecom_chat_id` varchar(64) NOT NULL COMMENT '企微外部群 chat_id',
  `group_name` varchar(255) DEFAULT NULL COMMENT '群名',
  `customer_id` bigint NOT NULL COMMENT '客户 ID',
  `sales_employee_id` bigint DEFAULT NULL COMMENT '专属销售员工 ID',
  `cs_employee_id` bigint DEFAULT NULL COMMENT '专属客服员工 ID',
  `accountant_employee_id` bigint DEFAULT NULL COMMENT '专属会计员工 ID',
  `gov_employee_id` bigint DEFAULT NULL COMMENT '专属工商员工 ID',
  `is_active` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否启用',
  `created_at` datetime DEFAULT NULL COMMENT '创建时间',
  `updated_at` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_wecom_chat_id` (`wecom_chat_id`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_wecom` (`wecom_chat_id`),
  KEY `idx_sales_emp` (`sales_employee_id`),
  KEY `idx_cs_emp` (`cs_employee_id`),
  KEY `idx_accountant_emp` (`accountant_employee_id`),
  KEY `idx_gov_emp` (`gov_employee_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='企微客户群路由表（FN-09）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_customer_service_subscription` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `customer_id` bigint NOT NULL COMMENT '客户 ID',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `service_type` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '服务类型 bookkeeping/gov/invoice/loan/tax_check/report',
  `status` varchar(16) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'pending' COMMENT '状态 active/expired/pending',
  `start_date` date DEFAULT NULL COMMENT '生效日期',
  `end_date` date DEFAULT NULL COMMENT '到期日期',
  `plan_name` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '套餐名',
  `created_at` datetime NOT NULL COMMENT '创建时间',
  `updated_at` datetime NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_customer_service` (`customer_id`,`service_type`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='客户服务订阅（FN-NEW-03 mock）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_declare_task` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `customer_id` bigint NOT NULL COMMENT '客户 ID',
  `tax_type` varchar(32) NOT NULL COMMENT '税种：VAT/PIT/CIT/SURCHARGE/...',
  `period_year` int NOT NULL COMMENT '期间-年',
  `period_month` int DEFAULT NULL COMMENT '期间-月（季报留空）',
  `period_quarter` int DEFAULT NULL COMMENT '期间-季（月报留空）',
  `province` varchar(32) DEFAULT NULL COMMENT '省份代码',
  `status` varchar(32) NOT NULL DEFAULT 'PENDING' COMMENT '状态机：PENDING/PREPARING/EXECUTING/SUCCESS/FAILED/MANUAL',
  `executor` varchar(64) DEFAULT NULL COMMENT '当前执行者标识（worker name）',
  `dry_run` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否 dry_run（不真实提交税局）',
  `result_json` longtext COMMENT '结果 JSON',
  `error_msg` longtext COMMENT '错误信息',
  `version` bigint NOT NULL DEFAULT '0' COMMENT '乐观锁版本',
  `created_at` datetime NOT NULL COMMENT '创建时间',
  `updated_at` datetime NOT NULL COMMENT '更新时间',
  `submitted_at` datetime DEFAULT NULL COMMENT '提交时间（result 接口写入）',
  PRIMARY KEY (`id`),
  KEY `idx_status_executor` (`status`,`executor`),
  KEY `idx_customer_period` (`customer_id`,`period_year`,`period_month`),
  KEY `idx_account_sets` (`account_sets_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='申报任务（FN-03）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_department` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `end_date` date DEFAULT NULL COMMENT '撤销日期',
  `leader` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '负责人',
  `start_date` date DEFAULT NULL COMMENT '成立日期',
  `tel_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '手机',
  PRIMARY KEY (`account_sets_id`,`id`),
  CONSTRAINT `fxy_financial_department_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_employee` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `birth_date` date DEFAULT NULL COMMENT '出生日期',
  `department_id` bigint DEFAULT NULL COMMENT '部门',
  `dimission_date` date DEFAULT NULL COMMENT '离职日期',
  `gender` enum('女','男') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '性别',
  `job` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '岗位',
  `onboarding_date` date DEFAULT NULL COMMENT '入职日期',
  `post` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '职务',
  `tel_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '手机',
  `edu` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '学历',
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '邮箱',
  `id_card` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '身份证号码',
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '在职状态',
  `bank_account` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '银行账号',
  `bank_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '银行名称',
  `provision_id` bigint DEFAULT NULL COMMENT '计提ID',
  `purchase` bit(1) DEFAULT b'0' COMMENT '购买社保',
  `employee_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '人员状态',
  `birth_country` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '出生国家(地区)',
  `chinese_name` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '中文名',
  `employment_situation` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '入职年度就业情形',
  `employment_type` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '任职受雇从业类型',
  `expected_departure_date` date DEFAULT NULL COMMENT '预计离境时间',
  `first_entry_date` date DEFAULT NULL COMMENT '首次入境时间',
  `id_type` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '证件类型',
  `nationality` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '国籍(地区)',
  `other_id_number` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '其他证件号码',
  `other_id_type` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '其他证件类型',
  `person_type` varchar(255) COLLATE utf8mb4_bin DEFAULT '境内' COMMENT '人员类型：境内/境外',
  `tax_reason` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '涉税事由',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_code_accountSetsId` (`code`,`account_sets_id`),
  CONSTRAINT `fxy_financial_employee_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_employee_info` (
  `id` bigint NOT NULL,
  `account_sets_id` bigint DEFAULT NULL,
  `auth_status` varchar(255) DEFAULT NULL,
  `bank_account` varchar(255) DEFAULT NULL,
  `bank_card_status` varchar(255) DEFAULT NULL,
  `bank_name` varchar(255) DEFAULT NULL,
  `bank_province` varchar(255) DEFAULT NULL,
  `birth_date` datetime(6) DEFAULT NULL,
  `company_name` varchar(255) DEFAULT NULL,
  `contact_city` varchar(255) DEFAULT NULL,
  `contact_detail_address` varchar(255) DEFAULT NULL,
  `contact_district` varchar(255) DEFAULT NULL,
  `contact_province` varchar(255) DEFAULT NULL,
  `contact_street` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `disability_cert_number` varchar(255) DEFAULT NULL,
  `disability_cert_type` varchar(255) DEFAULT NULL,
  `education` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `employee_id` varchar(255) DEFAULT NULL,
  `employee_status` varchar(255) DEFAULT NULL,
  `employment_date` datetime(6) DEFAULT NULL,
  `employment_situation` varchar(255) DEFAULT NULL,
  `employment_type` varchar(255) DEFAULT NULL,
  `gender` varchar(255) DEFAULT NULL,
  `household_city` varchar(255) DEFAULT NULL,
  `household_detail_address` varchar(255) DEFAULT NULL,
  `household_district` varchar(255) DEFAULT NULL,
  `household_province` varchar(255) DEFAULT NULL,
  `household_street` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `id_number` varchar(255) DEFAULT NULL,
  `id_type` varchar(255) DEFAULT NULL,
  `investment_ratio` decimal(38,2) DEFAULT NULL,
  `is_deduction` bit(1) DEFAULT NULL,
  `is_disabled` bit(1) DEFAULT NULL,
  `is_martyr_family` bit(1) DEFAULT NULL,
  `is_orphan_or_elderly` bit(1) DEFAULT NULL,
  `martyr_family_cert_number` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `nationality` varchar(255) DEFAULT NULL,
  `other_remarks` varchar(255) DEFAULT NULL,
  `personal_investment` decimal(38,2) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `position` varchar(255) DEFAULT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  `report_status` varchar(255) DEFAULT NULL,
  `residence_city` varchar(255) DEFAULT NULL,
  `residence_detail_address` varchar(255) DEFAULT NULL,
  `residence_district` varchar(255) DEFAULT NULL,
  `residence_province` varchar(255) DEFAULT NULL,
  `residence_street` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `resignation_date` datetime(6) DEFAULT NULL,
  `taxpayer_id` varchar(255) DEFAULT NULL,
  `update_time` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_excel_mapping_bank_template` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `bank_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '银行编码',
  `template_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '映射模版名',
  `is_delete` int DEFAULT '0' COMMENT '是否删除 0否 1是',
  `template_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '每个银行对应的模板编码',
  `business_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '业务类型 bankStatement-银行流水文件',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_excel_mapping_field` (
  `id` bigint NOT NULL COMMENT '主键',
  `enabled` int DEFAULT NULL COMMENT '是否启用 0否 1是',
  `is_delete` int DEFAULT '0' COMMENT '是否删除 0否 1是',
  `mapping_field` varchar(50) DEFAULT NULL COMMENT '映射字段',
  `mapping_field_name` varchar(50) DEFAULT NULL COMMENT '映射字段名称',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Excel映射字段';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_excel_mapping_template` (
  `id` bigint NOT NULL COMMENT '主键',
  `business_code` varchar(50) DEFAULT NULL COMMENT '业务编码',
  `business_type` varchar(50) DEFAULT NULL COMMENT '业务类型 bankStatement-银行流水文件',
  `conditions` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '判断条件配置（JSON字符串）',
  `default_value` varchar(255) DEFAULT NULL COMMENT '默认值',
  `enabled` int DEFAULT NULL COMMENT '是否启用 0否 1是',
  `excel_fields` varchar(255) DEFAULT NULL COMMENT '映射字段列表（JSON字符串）',
  `is_delete` int DEFAULT '0' COMMENT '是否删除 0否 1是',
  `judgment_fields` varchar(255) DEFAULT NULL COMMENT '判断字段列表（JSON字符串）',
  `mapping_field` varchar(50) DEFAULT NULL COMMENT '映射字段',
  `mapping_field_id` varchar(255) DEFAULT NULL COMMENT '映射字段Id',
  `mapping_type` varchar(20) DEFAULT NULL COMMENT '映射类型：DIRECT-直接映射, COMBINE-组合映射, CONDITIONAL-条件映射（根据条件选择映射字段）, FIXED-固定值映射（不使用映射字段的值）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Excel映射模板';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_excel_recognize_template` (
  `id` bigint NOT NULL COMMENT '主键',
  `business_code` varchar(50) DEFAULT NULL COMMENT '业务编码',
  `business_type` varchar(50) DEFAULT NULL COMMENT '业务类型 bankStatement-银行流水文件',
  `enabled` int DEFAULT NULL COMMENT '是否启用 0否 1是',
  `is_delete` int DEFAULT '0' COMMENT '是否删除 0否 1是',
  `recognize_field` varchar(50) DEFAULT NULL COMMENT '识别字段',
  `recognize_type` varchar(30) DEFAULT NULL COMMENT '识别类型 header-数据表头 skip-数据跳过 end-数据结束',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Excel识别模板';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_export_file` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID',
  `file_name` varchar(255) DEFAULT NULL COMMENT '文件名称',
  `file_path` varchar(255) DEFAULT NULL COMMENT '文件全路径',
  `file_suffix` varchar(255) DEFAULT NULL COMMENT '文件类型',
  `file_url` varchar(255) DEFAULT NULL COMMENT '文件路径',
  `period` date DEFAULT NULL COMMENT '账期',
  `source` varchar(255) DEFAULT NULL COMMENT '类型',
  `type` varchar(255) DEFAULT NULL COMMENT '类型',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_field_work_photo` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `customer_id` bigint DEFAULT NULL COMMENT '关联客户 ID（可选）',
  `task_id` bigint DEFAULT NULL COMMENT '关联任务 ID（可选，可指向 declare_task / invoice_task / oc_task 等）',
  `file_name` varchar(255) NOT NULL COMMENT '原始文件名',
  `storage_name` varchar(255) NOT NULL COMMENT '服务端保存的文件名',
  `storage_path` varchar(512) NOT NULL COMMENT '相对 storage root 的路径',
  `file_suffix` varchar(16) DEFAULT NULL,
  `mime_type` varchar(64) DEFAULT NULL,
  `file_size` bigint DEFAULT NULL,
  `gps_lat` decimal(10,7) DEFAULT NULL,
  `gps_lng` decimal(10,7) DEFAULT NULL,
  `captured_at` datetime DEFAULT NULL COMMENT '拍照时间（前端传入）',
  `description` varchar(1024) DEFAULT NULL,
  `uploaded_by` bigint DEFAULT NULL COMMENT '上传人 user_id',
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_task` (`task_id`),
  KEY `idx_account_sets_customer` (`account_sets_id`,`customer_id`),
  KEY `idx_captured_at` (`captured_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='外勤拍照归档（FN-07）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_file_info` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `account_set_period` date DEFAULT NULL COMMENT '账期',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `file_name` varchar(255) DEFAULT NULL COMMENT '文件名称',
  `file_path` varchar(255) DEFAULT NULL COMMENT '文件路径',
  `file_suffix` varchar(255) DEFAULT NULL COMMENT '文件类型',
  `is_delete` int DEFAULT NULL COMMENT '是否删除',
  `original_file_name` varchar(255) DEFAULT NULL COMMENT '源文件名称',
  `type` varchar(255) DEFAULT NULL COMMENT '类型',
  `business_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '业务编码',
  `business_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '业务名称',
  `is_deal` int DEFAULT '0' COMMENT '是否已处理 0否 1是',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文件信息';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_financial_process` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `accounting_period` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '会计期间，格式示例：2025-09 或 2025-09-01',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `is_accounting_done` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否已做账：是/��',
  `is_individual_tax_completed` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否个税完成：是/否',
  `is_payroll_processed` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否已做工资：是/否',
  `is_personnel_info_synced` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否人员信息同步：是/否',
  `is_tax_filing_completed` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否完成申报：是/否',
  `is_tax_item_completed` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否税目完成：是/否',
  `is_ticket_obtained` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否已取票：是/否',
  `national_tax_verification_status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '国税验证状态：是/否',
  `payment_progress` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '缴款进度：是/否',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_account_period` (`account_sets_id`,`accounting_period`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='财务进度管理';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_autopilot` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL COMMENT '账套ID；0=全局总开关',
  `created_at` datetime(6) NOT NULL,
  `enabled` bit(1) NOT NULL DEFAULT b'0' COMMENT '自动做账+报税 开关',
  `updated_at` datetime(6) NOT NULL,
  `updated_by` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_account` (`account_set_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='无人值守自动做账+报税 开关/白名单';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_batch` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `created_by` varchar(64) DEFAULT NULL COMMENT '发起人标识',
  `period` varchar(7) NOT NULL COMMENT '账期 YYYY-MM',
  `source` varchar(24) DEFAULT NULL COMMENT '来源：desktop / server-autopilot',
  `total` int NOT NULL COMMENT '批次户数',
  PRIMARY KEY (`id`),
  KEY `ix_batch_period` (`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='桌面批量批次';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_batch_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL,
  `batch_id` bigint NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `current_stage` varchar(20) DEFAULT NULL COMMENT '当前所处步骤',
  `ended_at` datetime(6) DEFAULT NULL,
  `note` varchar(500) DEFAULT NULL,
  `period` varchar(7) NOT NULL,
  `started_at` datetime(6) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'queued' COMMENT 'queued/running/done/failed/manual',
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_batch_acc_period` (`batch_id`,`account_set_id`,`period`),
  KEY `ix_item_batch` (`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='批次内单户三态';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_claim` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL,
  `claimed_at` datetime(6) NOT NULL COMMENT '抢到锁时间',
  `expires_at` datetime(6) NOT NULL COMMENT '过期时间（claimed_at + TTL），到点后可被接管，防死锁',
  `owner` varchar(100) DEFAULT NULL COMMENT '占用者标识（进程/桌面会话/操作员）',
  `period` varchar(7) NOT NULL,
  `stage` varchar(64) NOT NULL COMMENT '锁维度：执行步骤 或 办税员登录指纹',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_claim` (`account_set_id`,`period`,`stage`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='跨进程执行锁/登录锁';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_collect_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL,
  `error_msg` text,
  `executed_at` datetime(6) DEFAULT NULL,
  `flow_period_id` bigint NOT NULL,
  `item_count` int DEFAULT NULL COMMENT '采到条数',
  `last_run_id` bigint DEFAULT NULL,
  `period` varchar(7) NOT NULL,
  `result_json` text,
  `screenshot_urls` text,
  `source` varchar(24) NOT NULL COMMENT 'invoice_out/invoice_in/bank/salary',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT 'pending/running/done/failed/skipped/na',
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_source` (`flow_period_id`,`source`),
  KEY `ix_col_period` (`flow_period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='采集明细（发票/银行/工资）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_declare_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL,
  `category` varchar(24) NOT NULL COMMENT 'vat/surcharge/cit/stamp/iit_comprehensive/iit_business_b/iit_business_c',
  `created_at` datetime(6) NOT NULL,
  `declare_deadline` date DEFAULT NULL,
  `declare_period` varchar(20) DEFAULT NULL COMMENT '申报所属期',
  `declared_amount` decimal(14,2) DEFAULT NULL COMMENT '申报税额，负=留抵',
  `dry_run` bit(1) NOT NULL DEFAULT b'0' COMMENT '预演=1/真报=0',
  `error_msg` text,
  `executed_at` datetime(6) DEFAULT NULL,
  `flow_period_id` bigint NOT NULL COMMENT '关联 flow_period.id',
  `last_run_id` bigint DEFAULT NULL COMMENT '最近一次 flow_run.id',
  `period` varchar(7) NOT NULL,
  `receipt_no` varchar(64) DEFAULT NULL COMMENT '税局回执号',
  `result_json` text COMMENT '申报表/回执原文',
  `screenshot_urls` text COMMENT 'JSON数组',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT 'pending/running/done/failed/skipped/exempt/manual',
  `tax_name` varchar(200) NOT NULL COMMENT '税局原始税种名',
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_cat_name` (`flow_period_id`,`category`,`tax_name`),
  KEY `ix_decl_period` (`flow_period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='申报明细（国税+个税，category 区分）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_login_lock` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `claimed_at` datetime(6) NOT NULL,
  `expires_at` datetime(6) NOT NULL COMMENT '过期时间（claimed_at + TTL）；过期可接管，heartbeat 续期',
  `lock_key` varchar(128) NOT NULL COMMENT '锁键：办税员登录指纹（如 手机号 / 代理账号 / 身份证）',
  `owner` varchar(100) DEFAULT NULL COMMENT '占用者标识（进程/会话）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_lock_key` (`lock_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='办税员登录锁（按登录指纹全局互斥）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_payment_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL,
  `flow_period_id` bigint NOT NULL,
  `last_run_id` bigint DEFAULT NULL,
  `paid_amount` decimal(14,2) DEFAULT NULL COMMENT '已缴',
  `pay_deadline` date DEFAULT NULL,
  `pay_status` varchar(20) DEFAULT NULL COMMENT 'paid/unpaid/partial/na',
  `period` varchar(7) NOT NULL,
  `queried_at` datetime(6) DEFAULT NULL,
  `receipt_no` varchar(64) DEFAULT NULL COMMENT '缴款回执号',
  `screenshot_urls` text,
  `tax_amount` decimal(14,2) DEFAULT NULL COMMENT '应缴',
  `tax_category` varchar(24) NOT NULL COMMENT '与 flow_declare_item.category 对齐',
  `tax_name` varchar(100) NOT NULL,
  `unpaid_amount` decimal(14,2) DEFAULT NULL COMMENT '未缴',
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_cat_name` (`flow_period_id`,`tax_category`,`tax_name`),
  KEY `ix_pay_period` (`flow_period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='缴款明细';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_period` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL COMMENT '账套ID',
  `checks_json` json DEFAULT NULL COMMENT '人工已核查标记，形如 {"verify":true,"book":false}',
  `created_at` datetime(6) NOT NULL,
  `current_stage` varchar(20) DEFAULT NULL COMMENT '当前所处步骤',
  `error_msg` text,
  `error_stage` varchar(20) DEFAULT NULL COMMENT '最近出错步骤',
  `period` varchar(7) NOT NULL COMMENT '账期 YYYY-MM',
  `predeclare_confirmed` bit(1) NOT NULL DEFAULT b'0' COMMENT '预申报已确认',
  `predeclare_confirmed_at` datetime(6) DEFAULT NULL,
  `predeclare_confirmed_by` varchar(64) DEFAULT NULL,
  `st_archive` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '归档',
  `st_book` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '做账',
  `st_carry` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '结转/关账',
  `st_collect` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '采集',
  `st_declare_iit` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '个税申报',
  `st_declare_vat` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '国税申报',
  `st_init` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '期初导入',
  `st_login` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '登录税局',
  `st_payment` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '缴款',
  `st_predeclare` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '预申报验证',
  `st_verify` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '核验',
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_acc_period` (`account_set_id`,`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='流程主轴-账套账期任务';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_flow_run` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_set_id` bigint NOT NULL,
  `attempt_no` int NOT NULL DEFAULT '1' COMMENT '第几次（重试）',
  `created_at` datetime(6) NOT NULL,
  `dry_run` bit(1) NOT NULL DEFAULT b'0',
  `ended_at` datetime(6) DEFAULT NULL,
  `error_msg` text,
  `flow_period_id` bigint NOT NULL,
  `log_excerpt` text COMMENT '关键日志/错误摘要',
  `period` varchar(7) NOT NULL,
  `ref_id` bigint DEFAULT NULL COMMENT '关联明细行 id',
  `ref_type` varchar(20) DEFAULT NULL COMMENT 'declare_item/payment_item/collect_item/null',
  `result_json` text COMMENT '本次结果（verify/init/book 无明细表者存这）',
  `screenshot_urls` text,
  `stage` varchar(20) NOT NULL COMMENT 'login/verify/init/collect/book/carry/predeclare/declare_vat/declare_iit/payment/archive',
  `started_at` datetime(6) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'running' COMMENT 'running/done/failed/timeout/skipped',
  PRIMARY KEY (`id`),
  KEY `ix_run_period_stage` (`flow_period_id`,`stage`),
  KEY `ix_run_ref` (`ref_type`,`ref_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行流水（每跑一次RPA一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_fxy_financial_industry_benchmark` (
  `id` bigint NOT NULL COMMENT '主键',
  `avg` decimal(20,6) DEFAULT NULL COMMENT '均值',
  `industry_code` varchar(32) DEFAULT NULL COMMENT '行业代码（国标 GB/T 4754，取自 account_sets.industry_code）',
  `metric_key` varchar(64) DEFAULT NULL COMMENT '指标键（与 119 computeMetricsFromBalances 输出键对齐，如 debtRatio/grossMargin）',
  `p25` decimal(20,6) DEFAULT NULL COMMENT '25 分位数',
  `p50` decimal(20,6) DEFAULT NULL COMMENT '中位数（50 分位）',
  `p75` decimal(20,6) DEFAULT NULL COMMENT '75 分位数',
  `sample_count` int DEFAULT NULL COMMENT '样本数（参与聚合的户数；<阈值的分组不入库）',
  `scale_band` varchar(16) DEFAULT NULL COMMENT '规模档：MICRO/SMALL/MEDIUM/ALL（词表对齐 finmaster READ；SELF 按年营收派生只产 MICRO/SMALL/MEDIUM，大型折叠 MEDIUM、无营收跳过；ALL 为 EXTERNAL/兜底桶）',
  `source` varchar(16) DEFAULT NULL COMMENT '来源：EXTERNAL 外部公开 / SELF 自建匿名聚合（本表恒 SELF）',
  `taxpayer_type` varchar(16) DEFAULT NULL COMMENT '纳税人类型：GENERAL/SMALL/ALL（TaxpayerType.fromAccountSets 推导后映射，词表对齐 finmaster READ）',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_bench_dim` (`industry_code`,`scale_band`,`taxpayer_type`,`metric_key`,`source`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='行业基准库（BENCH-BUILD 匿名聚合，仅聚合值无单户数据）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_image_payment` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='支付页面';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_individual_tax` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID',
  `failed_reason` varchar(255) DEFAULT NULL COMMENT '失败原因',
  `img_name` varchar(255) DEFAULT NULL COMMENT '截图名',
  `img_url` varchar(255) DEFAULT NULL COMMENT '截图名',
  `period` date DEFAULT NULL COMMENT '当前账期',
  `result` int DEFAULT NULL COMMENT '结果',
  `dayTime` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `audit_status` tinyint DEFAULT '0' COMMENT '审核状态: 0-未审核, 1-审核通过, 2-待更新',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_invoice` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `account` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客户卡号',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客户地址',
  `amount` decimal(38,2) NOT NULL COMMENT '发票金额',
  `category` tinyint DEFAULT NULL COMMENT '发票类型',
  `check_date` date DEFAULT NULL COMMENT '核定日��',
  `credit_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客户信用代码',
  `customer_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客户名称',
  `have_detail` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否有明细',
  `invoice_business_type_id` bigint DEFAULT NULL COMMENT '业务类型',
  `invoice_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '发票编码',
  `invoice_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '发票号',
  `note` varchar(1025) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '客户备注',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `state` tinyint DEFAULT NULL COMMENT '状态：正常, 作废',
  `tax_amount` decimal(38,2) NOT NULL COMMENT '税额',
  `tax_amount_excluded` decimal(38,2) NOT NULL COMMENT '不含税额',
  `trade_date` date DEFAULT NULL COMMENT '开票日期',
  `type` tinyint DEFAULT NULL COMMENT '发票类别',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证ID',
  `new_category` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '新发票类型',
  `pdf_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '发票pdf文件路径',
  `check_data` date DEFAULT NULL COMMENT '勾选日期',
  `check_ri_qi` date DEFAULT NULL COMMENT '勾选日期',
  `invoice_number1` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备用发票号',
  `is_verified` bit(1) DEFAULT NULL,
  `verification_notes` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `matched_subject_id` bigint DEFAULT NULL,
  `assignment_date` date DEFAULT NULL COMMENT '被指定日期',
  `show_status` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '展示状态',
  `flag` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '是否人工修改',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_invoice_invoice_number_unx` (`account_sets_id`,`invoice_number`) USING BTREE,
  KEY `FKayt2bpalltfbec49qawy9c8vo` (`account_sets_id`,`matched_subject_id`) USING BTREE,
  KEY `ix_invoice_acct_trade_date` (`account_sets_id`,`trade_date`) USING BTREE,
  KEY `ix_invoice_acct_assign_date` (`account_sets_id`,`assignment_date`) USING BTREE,
  KEY `ix_invoice_voucher_id` (`voucher_id`) USING BTREE,
  CONSTRAINT `FKayt2bpalltfbec49qawy9c8vo` FOREIGN KEY (`account_sets_id`, `matched_subject_id`) REFERENCES `fxy_financial_subject` (`account_sets_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_invoice_business_type` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `invoice_type` tinyint DEFAULT NULL COMMENT '发票类别',
  `items` json DEFAULT NULL COMMENT '模板明细',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '业务标题',
  `voucher_word` bigint DEFAULT NULL COMMENT '凭证字',
  `match_words` json DEFAULT NULL COMMENT '智能匹配商品关键字',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_invoice_collect_request` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）[FLYWAY_SOURCE]',
  `order_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '订单号（业务幂等键，UNIQUE）[FLYWAY_SOURCE]',
  `items_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '开票明细 JSON（PM 规范 11 字段：name/code/spec/unit/qty/price/amount/taxRate/discount/policy/coal）[FLYWAY_SOURCE]',
  `buyer_company` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '抬头-公司名（PENDING_HEADER 时为 NULL，补抬头时填）[FLYWAY_SOURCE]',
  `buyer_tax_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '抬头-税号（PENDING_HEADER 时为 NULL）[FLYWAY_SOURCE]',
  `buyer_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '抬头-电话（PENDING_HEADER 时为 NULL）[FLYWAY_SOURCE]',
  `buyer_email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '抬头-邮箱（PENDING_HEADER 时为 NULL）[FLYWAY_SOURCE]',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'INCOMPLETE' COMMENT '状态 3 态：INCOMPLETE 填写不完整 / PENDING_ISSUE 待开票 / ISSUED 开票完成[FLYWAY_SOURCE]',
  `receipt_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '回执号（PENDING_HEADER 时为 NULL，补抬头转 COLLECTED 时生成；uk_receipt_no UNIQUE 允许多 NULL）[FLYWAY_SOURCE]',
  `source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '来源 scan-h5/api/manual[FLYWAY_SOURCE]',
  `created_at` datetime(3) NOT NULL COMMENT '创建时间（毫秒精度）[FLYWAY_SOURCE]',
  `updated_at` datetime(3) NOT NULL COMMENT '更新时间[FLYWAY_SOURCE]',
  `account_sets_id` bigint DEFAULT NULL COMMENT '商家账套（扫码直开必填，由 invoice-print 在确认打印时带过来）；老数据兼容 NULL[FLYWAY_SOURCE]',
  `customer_id` bigint DEFAULT NULL COMMENT '购方客户 id（可选；bridge 按购方税号自动 match Customer.creditCode 时优先用此值）[FLYWAY_SOURCE]',
  `region_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '省份（BT 选哪个省电税局），从账套 province 来[FLYWAY_SOURCE]',
  `invoice_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '回写：发票代码（ISSUED 时）[FLYWAY_SOURCE]',
  `invoice_number` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '回写：发票号码（ISSUED 时）[FLYWAY_SOURCE]',
  `invoice_files` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '回写：一组文件路径 JSON 数组（首个=主发票 PDF，含 XML/明细清单等）[FLYWAY_SOURCE]',
  `issued_at` datetime DEFAULT NULL COMMENT '开票完成时间[FLYWAY_SOURCE]',
  `request_amount` decimal(18,2) DEFAULT NULL COMMENT '含税合计（待开票时按明细算；工作台统计/列表用）[FLYWAY_SOURCE]',
  `request_tax_amount` decimal(18,2) DEFAULT NULL COMMENT '税额合计 = Σ amount*rate/(1+rate)[FLYWAY_SOURCE]',
  `lock_owner` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '领取锁：谁领的（BT 实例标识）；ISSUED/失败后释放为 NULL[FLYWAY_SOURCE]',
  `locked_at` datetime DEFAULT NULL COMMENT '领取锁：领取时刻（超过 lock-timeout 自动可再领，防 BT 崩了卡死）[FLYWAY_SOURCE]',
  `fail_count` int NOT NULL DEFAULT '0' COMMENT '失败计数：累计到 max-fail 后不再被 tasks 列表选中（parked 转人工）[FLYWAY_SOURCE]',
  `last_error` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '最后一次开票失败原因（截断 512）[FLYWAY_SOURCE]',
  `last_attempt_at` datetime DEFAULT NULL COMMENT '最后一次尝试开票时刻（claim 时盖）[FLYWAY_SOURCE]',
  `buyer_address` varchar(100) DEFAULT NULL COMMENT '抬头-地址（选填）',
  `buyer_bank` varchar(100) DEFAULT NULL COMMENT '抬头-开户银行（选填）',
  `buyer_bank_account` varchar(50) DEFAULT NULL COMMENT '抬头-银行账号（选填）',
  `differential_tax` varchar(32) DEFAULT NULL COMMENT '差额征税（差额征税-全额开票/差额征税-差额开票，不选为 NULL，下发 BT differentialTax）',
  `face_auth_at` datetime(6) DEFAULT NULL COMMENT '248：进入待扫脸的时刻（供超时/过期判断）',
  `face_auth_qr_url` varchar(1024) DEFAULT NULL COMMENT '248：扫脸认证二维码图 URL（服务器截图上传后绑定；桌面端取此显示给操作员手机扫）',
  `invoice_type` varchar(16) NOT NULL DEFAULT 'GENERAL' COMMENT '票种 GENERAL 普票(默认)/SPECIAL 专票（整单级，下发 BT invoiceType）',
  `issued_brief_json` longtext COMMENT '开票成功页 发票简要信息+额度信息 原样JSON快照',
  `qr_url` varchar(1024) DEFAULT NULL COMMENT '回写：电税官方下载链接（qrUrl，客户交付备用）',
  `quota_after_issue` decimal(18,2) DEFAULT NULL COMMENT '本票开具后剩余可开票额度（162 成功页抓取）',
  `special_business` varchar(32) DEFAULT NULL COMMENT '特定业务（BT 8 项中文枚举，不选为 NULL，下发 BT specialBusiness）',
  `evidence_url` varchar(1024) DEFAULT NULL COMMENT '268/270：开票存证截图 URL（258/266 截图，上传成功回写）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_order_no` (`order_no`) USING BTREE,
  UNIQUE KEY `uk_receipt_no` (`receipt_no`) USING BTREE,
  KEY `idx_status_created` (`status`,`created_at`) USING BTREE,
  KEY `idx_status_lock` (`status`,`fail_count`,`locked_at`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='开票收集请求（FN-LIVE-T3，扫码 H5 提交后 invoice-print 转调存进来；今日只存不开票，状态固定 COLLECTED）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_invoice_items` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `amount` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '商品金额',
  `goods_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '商品名称',
  `invoice_id` bigint DEFAULT NULL COMMENT '发票ID',
  `quantity` double DEFAULT NULL COMMENT '商品数量',
  `specification` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '商品型号',
  `tax` decimal(38,2) DEFAULT NULL COMMENT '税',
  `tax_calculation_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '计算方法',
  `tax_rate` int DEFAULT NULL COMMENT '税率',
  `taxed_items` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '征税项目',
  `unit` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '商品单位',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_invoice_keyword_rule` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `enabled` bit(1) DEFAULT NULL COMMENT '是否启用',
  `keyword` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '关键词',
  `priority` int DEFAULT NULL COMMENT '优先级，越大越优先',
  `subject_id` bigint DEFAULT NULL COMMENT '目标科目ID',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  KEY `idx_rule_account_keyword` (`account_sets_id`,`keyword`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_invoice_task` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `customer_id` bigint DEFAULT NULL COMMENT '客户 id（扫码场景 bridge 按购方税号 match 不到时 fallback NULL；旧流程仍必传）[FLYWAY_SOURCE]',
  `invoice_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'NORMAL' COMMENT 'NORMAL/SPECIAL/ELECTRONIC/...',
  `is_red_invoice` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否红字发票',
  `original_invoice_id` bigint DEFAULT NULL COMMENT '红字关联的原蓝字发票 id',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CUSTOMER_REQUESTED' COMMENT '状态机',
  `request_amount` decimal(18,2) DEFAULT NULL COMMENT '申请金额',
  `request_tax_amount` decimal(18,2) DEFAULT NULL COMMENT '申请税额',
  `items_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '明细 JSON（货物/服务/单价/数量/税率）',
  `ai_classification` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'AI 推断结果 JSON（goodsCode/taxRate/invoiceType/reason）',
  `draft_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '开票草稿 JSON（18 字段，用户审核前）',
  `purchaser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '购买方名称',
  `purchaser_credit_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '购买方统一社会信用代码',
  `request_remark` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '申请备注',
  `reviewer_id` bigint DEFAULT NULL COMMENT '审核员',
  `reviewed_at` datetime DEFAULT NULL COMMENT '审核时间',
  `review_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '审核意见',
  `executor` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'RPA worker 标识',
  `invoice_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '开成功后回填发票代码',
  `invoice_number` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '开成功后回填发票号码',
  `error_msg` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '失败原因',
  `red_pending_reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'RED_PENDING 原因',
  `version` bigint NOT NULL DEFAULT '0' COMMENT '乐观锁版本',
  `created_at` datetime NOT NULL COMMENT '创建时间',
  `updated_at` datetime NOT NULL COMMENT '更新时间',
  `submitted_at` datetime DEFAULT NULL COMMENT '提交执行时间（进入 EXECUTING 时回填）',
  `issued_at` datetime DEFAULT NULL COMMENT '真提交开票时间（RPA 成功后回填）',
  `rpa_run_log` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'RPA 执行日志 JSON（步骤/截图/错误）',
  `pdf_url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'PDF URL（BT 开票成功后回写）',
  `order_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '关联 invoice_collect_request.order_no；扫码直开任务必填；历史 WX/审核流任务允许 NULL[FLYWAY_SOURCE]',
  `region_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '账套省份代码（如"四川"/"广东"/...，由账套 AccountSets.province 解析）；BT 据此选电税局[FLYWAY_SOURCE]',
  `source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '任务来源 scan-direct（扫码直开）/cs-review（旧审核流）/null（历史）；GET ?source= 过滤防开错票[FLYWAY_SOURCE]',
  `applicant_email` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '申请人邮箱（邮件通知用，可带 PDF 链接）',
  `applicant_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '申请人姓名（短信/邮件抬头用）',
  `applicant_phone` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '申请人手机号（短信通知用）',
  `is_red_invoice_requested` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否已发起红冲申请',
  `item_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '商品和服务税收分类编码 19 位',
  `item_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '开票项目名（来自 invoice-print 字典）',
  `notified_at` datetime(6) DEFAULT NULL COMMENT '申请人通知发送时刻（幂等用 FN-T5）',
  `red_invoice_number` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '红字发票号',
  `red_letter_of_task_id` bigint DEFAULT NULL COMMENT '红冲源任务 id（红字发票任务指向被红冲的蓝字任务）',
  `red_pdf_url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '红字发票 PDF URL',
  `tax_rate` decimal(5,4) DEFAULT NULL COMMENT '税率（小数，如 0.0600 = 6%）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_task_order_no` (`order_no`) USING BTREE,
  KEY `idx_status` (`status`) USING BTREE,
  KEY `idx_customer` (`customer_id`) USING BTREE,
  KEY `idx_account_sets_status` (`account_sets_id`,`status`) USING BTREE,
  KEY `idx_red_original` (`original_invoice_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='开票任务（FN-04）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_loan_application` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `customer_id` bigint NOT NULL COMMENT '客户 ID',
  `loan_type` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '贷款类型 credit/mortgage/discount',
  `apply_amount` decimal(15,2) DEFAULT NULL COMMENT '申请金额',
  `evaluated_amount` decimal(15,2) DEFAULT NULL COMMENT '评估金额',
  `interest_rate` decimal(5,2) DEFAULT NULL COMMENT '利率（%）',
  `term_months` int DEFAULT NULL COMMENT '期限（月）',
  `purpose` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '贷款用途',
  `status` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'pending_evaluation' COMMENT '状态机：pending_evaluation→evaluated→submitted→under_review→approved/rejected',
  `materials_json` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '申请材料 JSON',
  `rejection_reason` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '拒绝原因',
  `bank_partner` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '合作银行',
  `contract_no` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '合同号',
  `created_at` datetime NOT NULL COMMENT '创建时间',
  `updated_at` datetime NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_status` (`status`),
  KEY `idx_account_sets_status` (`account_sets_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='贷款申请（FN-NEW-01 mock）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_matching_rule` (
  `account_sets_id` bigint NOT NULL,
  `id` bigint NOT NULL,
  `confidence` double DEFAULT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `is_active` bit(1) DEFAULT NULL,
  `keyword` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `last_used` datetime(6) DEFAULT NULL,
  `pattern` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `usage_count` int DEFAULT NULL,
  `subject_id` bigint DEFAULT NULL,
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  KEY `FKiitg6bqv4ht3plg5ky576f5rk` (`account_sets_id`,`subject_id`) USING BTREE,
  CONSTRAINT `FKiitg6bqv4ht3plg5ky576f5rk` FOREIGN KEY (`account_sets_id`, `subject_id`) REFERENCES `fxy_financial_subject` (`account_sets_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_oc_captcha_request` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_set_id` bigint NOT NULL COMMENT '账套 ID',
  `code` varchar(64) DEFAULT NULL COMMENT '用户填写的内容（验证码文字；二维码场景为空，confirmed 即可）',
  `created_at` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `expires_at` datetime(6) DEFAULT NULL COMMENT '超时时间，默认创建后 5 分钟',
  `image_data` text COMMENT '验证码图片（Base64 或 URL），二维码场景传二维码图片',
  `message` varchar(255) DEFAULT NULL COMMENT '提示信息（如请输入短信验证码，已发送至 138****0000）',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending（待填写）/ submitted（已提交）/ expired（已超时）',
  `submitted_at` datetime(6) DEFAULT NULL COMMENT '用户提交时间',
  `task_id` bigint DEFAULT NULL COMMENT '关联的 oc_task.id，可为空（OC 未绑定任务时）',
  `type` varchar(20) NOT NULL COMMENT '类型：captcha（图形验证码）/ sms（短信验证码）/ qrcode（二维码扫码）',
  `province` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '省份（代理通道验证码时展示用）',
  `proxy_username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '代理通道用户名/手机号（验证码提交后存入 Redis 的 key）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='OpenClaw验证码/二维码交互请求';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_oc_operation_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `login_credential` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '登录凭证',
  `operation_time` datetime(6) NOT NULL COMMENT '操作时间，自动取当前时间',
  `operation_type` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '操作类型：login（登录）/ switch_identity（切换身份）',
  `province` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '省份',
  PRIMARY KEY (`id`),
  KEY `idx_oc_op_log_credential_province_time` (`login_credential`,`province`,`operation_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='OC运行日志';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_oc_task` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增，OpenClaw回调时携带',
  `account_set_id` bigint NOT NULL COMMENT '目标客户账套ID',
  `created_at` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `finished_at` datetime(6) DEFAULT NULL COMMENT '完成时间',
  `oc_instance_id` varchar(32) DEFAULT NULL COMMENT '指定的 OpenClaw 实例编号（如 OC-01、OC-02），为空则由任意可用实例处理',
  `payload_json` text COMMENT '任务附加参数（JSON），各任务类型字段不同',
  `period` varchar(7) NOT NULL COMMENT '账期，格式 YYYY-MM',
  `result_json` text COMMENT 'OpenClaw回写的结果（JSON）',
  `retry_count` int NOT NULL DEFAULT '0' COMMENT '已重试次数，默认0',
  `screenshot_url` varchar(512) DEFAULT NULL COMMENT 'OpenClaw上传的截图URL（适用申报类任务）',
  `status` varchar(20) NOT NULL DEFAULT 'queued' COMMENT '队列状态：queued / running / done / failed',
  `task_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务类型：verify_tax / download_invoice / vat_declare / iit_declare / query_payment',
  `task_period_id` bigint DEFAULT NULL COMMENT '关联的 task_period.id',
  `started_at` datetime(6) DEFAULT NULL COMMENT '进入 running（被 OC 领取启动）的时刻；queued 阶段为空。用于 running 超时回收计时——只从“真正开始执行”算起，不含排队等待时间，避免误杀排队中的任务',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='OpenClaw任务队列';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_organization` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '经营地址',
  PRIMARY KEY (`account_sets_id`,`id`),
  CONSTRAINT `fxy_financial_organization_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_permissions` (
  `id` bigint NOT NULL,
  `identify` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '权限标识',
  `key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '权限码',
  `level` int DEFAULT NULL COMMENT '级别',
  `name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '名称',
  `parent_id` bigint DEFAULT NULL COMMENT '上级',
  `pos` int DEFAULT NULL COMMENT '显示位置',
  `relate` json DEFAULT NULL COMMENT '关联权限',
  `full_name` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '全名称',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='权限';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_project` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `acceptance_date` date DEFAULT NULL COMMENT '验收日期',
  `department_id` bigint DEFAULT NULL COMMENT '负责部门',
  `leader` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '��责人',
  `start_date` date DEFAULT NULL COMMENT '开始日期',
  `tel_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '手机',
  PRIMARY KEY (`account_sets_id`,`id`),
  CONSTRAINT `fxy_financial_project_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_renewal_code` (
  `id` bigint NOT NULL,
  `code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '续期码',
  `agent_id` bigint DEFAULT NULL COMMENT '代理商编号',
  `month` int DEFAULT NULL COMMENT '续期月数',
  `use_time` datetime(6) DEFAULT NULL COMMENT '续期时间',
  `user_id` bigint DEFAULT NULL COMMENT '续期用户',
  `as_id` bigint DEFAULT NULL COMMENT '续期账套',
  `type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '类型',
  `channel` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '发放渠道',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK_oia8gleq5wjlxk67hafl2ivht` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_report` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `dimensions` json DEFAULT NULL COMMENT '报表维度',
  `is_default` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否默认',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '报表名称',
  `pos` int NOT NULL DEFAULT '0' COMMENT '显示位置',
  `report_cols` json DEFAULT NULL COMMENT '报表列',
  `template_key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '报表标识',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_report` (`account_sets_id`,`template_key`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_report_cash_flow_draft` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `access_rules` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公式项取数规则',
  `amount` decimal(38,2) DEFAULT NULL COMMENT '底稿金额',
  `calculation` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公式项计算方式',
  `from_tag` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公式项关联的科目id',
  `parent_id` bigint DEFAULT NULL COMMENT '报表项ID',
  `period` date DEFAULT NULL COMMENT '会计期间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='现金流量表底稿';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_report_items` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `edit_formulas` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否允许编辑公式',
  `formulas` json DEFAULT NULL COMMENT '报表公式',
  `is_bolder` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否加粗标题',
  `is_classified` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是归类项，归类项没有行号',
  `is_folding` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否可以折叠',
  `level` int NOT NULL DEFAULT '0' COMMENT '级别',
  `parent_id` bigint DEFAULT NULL COMMENT '上级',
  `pos` int NOT NULL DEFAULT '0' COMMENT '显示位置',
  `row_num` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '行号',
  `template_id` bigint DEFAULT NULL COMMENT '报表ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '标题',
  `item_type` json DEFAULT NULL COMMENT '行类型',
  `greater_zero` bit(1) NOT NULL DEFAULT b'0' COMMENT '取值大于0',
  `col_init_amount` json DEFAULT NULL COMMENT '列期初数据',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_role` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `ast_admin` bit(1) NOT NULL DEFAULT b'0' COMMENT '账套管理员',
  `authorities` json DEFAULT NULL COMMENT '角色权限',
  `describe` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '角色说明',
  `enabled` bit(1) NOT NULL DEFAULT b'1' COMMENT '状态',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '角色名称',
  `system_default` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是系统默认角色',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='角色';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `create_date` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `month` int DEFAULT NULL COMMENT '会计月',
  `period` date DEFAULT NULL COMMENT '期间',
  `state` bit(1) NOT NULL DEFAULT b'0' COMMENT '状态：未复合/已复核',
  `year` int DEFAULT NULL COMMENT '会计年',
  `field_value` json DEFAULT NULL COMMENT '工资字段合计值',
  `update_date` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `salary_fields` json DEFAULT NULL COMMENT '工资项',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary_field` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `data_type` enum('字符','数值','计算') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '数据类型',
  `edit` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否可编辑',
  `enabled` bit(1) NOT NULL DEFAULT b'1' COMMENT '状态',
  `field_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '名称',
  `field_type` enum('系统项目','自定义项目') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '字段类型',
  `formula` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT '计算方案',
  `weight` int NOT NULL DEFAULT '1' COMMENT '权重',
  `social_field_id` bigint DEFAULT NULL COMMENT '社保字段ID',
  `social_field_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '取值：个人或企业',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_salaryfield_accountsetsid_code` (`account_sets_id`,`field_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary_field_value` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `emp_id` bigint DEFAULT NULL COMMENT '员工ID',
  `field_value` json DEFAULT NULL COMMENT '工资字段值',
  `period` date DEFAULT NULL COMMENT '期间',
  `salary_id` bigint DEFAULT NULL COMMENT '薪资ID',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '工资条查看密码',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_empId_accountsetsid_period` (`account_sets_id`,`emp_id`,`period`,`salary_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary_social` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `company_ratio` decimal(19,3) DEFAULT NULL COMMENT '公司比例',
  `deposit_base` decimal(38,2) DEFAULT NULL COMMENT '缴存基数',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '名称',
  `person_ratio` decimal(19,3) DEFAULT NULL COMMENT '个人比例',
  `company_num` decimal(38,2) DEFAULT NULL COMMENT '公司金额',
  `person_num` decimal(38,2) DEFAULT NULL COMMENT '个人金额',
  `type` enum('公积金','社保') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '类型：社保、公积金',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_name_accountSetsId` (`name`,`account_sets_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary_social_employee` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `company_num` decimal(38,2) DEFAULT NULL COMMENT '公司金额',
  `company_ratio` decimal(19,3) DEFAULT NULL COMMENT '公司比例',
  `deposit_base` decimal(38,2) DEFAULT NULL COMMENT '缴存基数',
  `emp_id` bigint NOT NULL COMMENT '员工',
  `person_num` decimal(38,2) DEFAULT NULL COMMENT '个人金额',
  `person_ratio` decimal(19,3) DEFAULT NULL COMMENT '个人比例',
  `social_id` bigint DEFAULT NULL COMMENT '默认社保项目ID',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_empId_securityId_accountSetsId` (`emp_id`,`social_id`,`account_sets_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary_voucher` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `amount` decimal(38,2) DEFAULT NULL COMMENT '凭证金额',
  `create_time` datetime(6) DEFAULT NULL,
  `month` int DEFAULT NULL COMMENT '月',
  `period` date DEFAULT NULL COMMENT '期间',
  `template_id` bigint DEFAULT NULL COMMENT '凭证ID',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证ID',
  `year` int DEFAULT NULL COMMENT '年',
  `salary_id` bigint DEFAULT NULL COMMENT '薪资ID',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `UK90xx6ebqpuvggkj1m27gth8ns` (`template_id`,`account_sets_id`,`salary_id`,`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_salary_voucher_template` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `is_accrual` bit(1) DEFAULT NULL COMMENT '是否计提',
  `is_system` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是系统模板（不可修��/删除）',
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模板类型：ACCRUAL-计提工资，PAYMENT-发放工资，ACCRUAL_PAYMENT-计提发放工资',
  `items` json DEFAULT NULL COMMENT '模板明细',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '业务标题',
  `voucher_word` bigint DEFAULT NULL COMMENT '凭证字',
  `def` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是默认模板',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_settlement_type` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '结算方式',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_sms_config` (
  `id` bigint NOT NULL COMMENT '主键',
  `access_key_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'accessKeyId',
  `access_key_secret` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'accessKeySecret',
  `captcha_template_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '验证码模板ID',
  `notice_template_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '注册通知模板ID',
  `sdk_app_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '腾讯短信SdkAppId',
  `sender` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '华为短信发送方',
  `signature` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '签名',
  `vendor` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '厂商',
  `invoice_delivered_template_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '发票送达短信模板ID',
  `invoice_rejected_template_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '开票被驳回短信模板ID[FLYWAY_SOURCE]',
  `red_letter_template_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '发票红冲短信模板ID[FLYWAY_SOURCE]',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='短信配置';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_stocks` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `category` enum('低值易耗品','半成品','原材料','在产品','库存商品') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '存货类别',
  `end_date` date DEFAULT NULL COMMENT '停用日期',
  `specification` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '规格型号',
  `start_date` date DEFAULT NULL COMMENT '启用日期',
  `unit` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '计量单位',
  PRIMARY KEY (`account_sets_id`,`id`),
  CONSTRAINT `fxy_financial_stocks_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_subject` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `adjustments` bit(1) NOT NULL DEFAULT b'0' COMMENT '期末调汇',
  `auxiliary_accounting` json DEFAULT NULL COMMENT '辅助核算',
  `balance_direction` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '余额方向',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目编码',
  `currency_accounting` json DEFAULT NULL COMMENT '外币核算',
  `full_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目全称',
  `leaf` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否是根节点',
  `level` int NOT NULL DEFAULT '1' COMMENT '所在级别',
  `mnemonic_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目名称',
  `parent_id` bigint NOT NULL DEFAULT '0' COMMENT '上级科目',
  `query_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '查询码',
  `status` bit(1) NOT NULL DEFAULT b'1' COMMENT '状态',
  `system_default` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否为系统默认',
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '科目类型',
  `unit` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单位',
  `cash_flow_in` bigint DEFAULT NULL COMMENT '流入对应现金流量项目',
  `cash_flow_out` bigint DEFAULT NULL COMMENT '流出对应现金流量项目',
  `cash` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否现金及现金等价物',
  `non_auxiliary_accounting` json DEFAULT NULL COMMENT '非必填辅助核算',
  `category` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `auto_created` bit(1) NOT NULL DEFAULT b'0' COMMENT 'AI自动创建待会计确认（1=待确认）',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `uc_subject_accountsetsid_code` (`account_sets_id`,`code`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_sync_employee_information` (
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套id',
  `id` bigint NOT NULL AUTO_INCREMENT,
  `result` int DEFAULT NULL COMMENT '结果',
  `failed_reason` varchar(255) DEFAULT NULL COMMENT '失败原因',
  `img_name` varchar(255) DEFAULT NULL COMMENT '截图名',
  `img_url` varchar(255) DEFAULT NULL COMMENT '截图名',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_sync_individual_tax_emplpoyee` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID',
  `period` date DEFAULT NULL COMMENT '账期',
  `result` int DEFAULT NULL COMMENT '结果',
  `source` varchar(255) DEFAULT NULL COMMENT '类型',
  `type` varchar(255) DEFAULT NULL COMMENT '类型',
  `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '同步人员信息结果',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_bookkeep_sub` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `error_msg` text COMMENT '错误信息',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '执行时间',
  `source_count` int DEFAULT NULL COMMENT '处理明细数量（处理了多少条发票/流水/工资行/资产）',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending / running / done / error / skipped（如本期无此类数据则跳过）',
  `sub_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '子任务类型：invoice / bank / salary / asset',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  `voucher_count` int DEFAULT NULL COMMENT '生成凭证数量（done 后填入）',
  `oc_task_id` bigint DEFAULT NULL COMMENT '对应 oc_task.id（用于追溯执行记录）',
  `msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '结果描述（如：关键词匹配5张，AI匹配3张，生成凭证8张）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKk76ma9lblaat52gjpcegx0f7y` (`task_period_id`,`sub_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='做账子任务-步骤4详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_data_sub` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `error_msg` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '错误信息',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '最后执行时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行此子任务的 oc_task.id，用于追溯 OC 实例、原始结果、重试记录',
  `result_json` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '结果摘要（JSON），各子任务字段不同。invoice：{count}；bank：{count}；salary：{count}',
  `screenshot_urls` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT 'OC 截图URL列表（JSON数组，如 ["url1","url2"]）',
  `status` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'pending' COMMENT '子任务状态：pending / running / done / error / skipped',
  `sub_type` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '子任务类型：invoice（下载发票）/ bank（银行流水）/ salary（工资）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKdlouq7oadl33ffpaigwyhg85f` (`task_period_id`,`sub_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='获取数据子任务-步骤3详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_execute_list` (
  `id` bigint NOT NULL COMMENT '主键',
  `sponsor` varchar(255) DEFAULT NULL,
  `task_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `task_execution_time` datetime(6) DEFAULT NULL,
  `task_number` varchar(255) DEFAULT NULL,
  `task_result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `task_status` varchar(255) DEFAULT NULL,
  `task_type` int DEFAULT NULL,
  `province` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '省份',
  `sort` int DEFAULT NULL COMMENT '排序',
  `account_sets_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_iit_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `created_at` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `declare_result` text COMMENT '申报结果（JSON），由 OC 回调时写入，原始保留',
  `declare_status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '申报状态：pending / running / done / error / skipped',
  `error_msg` text COMMENT '错误信息（error 时填入）',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '执行时间',
  `iit_type` varchar(20) NOT NULL COMMENT '申报类型：salary（工资薪金所得）/ business（经营所得）',
  `oc_task_id` bigint DEFAULT NULL COMMENT '关联 oc_task.id（申报任务），用于追溯 OC 实例和原始结果',
  `screenshot_urls` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '申报截图URL列表（JSON数组，如 ["url1",\r\n       "url2"]）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKcq3y8ost0sa9fnanp665qjjhl` (`task_period_id`,`iit_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='个税申报记录-步骤6详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_iit_sub` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `declare_result` text COMMENT '申报结果（JSON），OC 回调写入',
  `error_msg` text COMMENT '错误信息',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '执行时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行此申报的 oc_task.id，用于追溯 OC 实例和原始结果',
  `screenshot_url` varchar(512) DEFAULT NULL COMMENT '申报截图URL',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '申报状态：pending / running / done / failed / skipped / na（不适用，如本账套无此税种）',
  `sub_type` varchar(30) NOT NULL COMMENT '子任务类型：comprehensive（综合所得A表）/ business_b（经营所得B表）/ business_c（经营所得C表）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK6ju92h88c0afqaifjhxhwhlp8` (`task_period_id`,`sub_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='个税申报子任务-步骤6详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_init_result` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `balance_count` int DEFAULT NULL COMMENT '导入余额条数',
  `error_msg` text COMMENT '错误原因详情（失败时填入）',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '执行时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '关联 oc_task.id（OC推送时填入，人工上传为null）',
  `source` varchar(20) DEFAULT NULL COMMENT '文件来源：manual（人工上传）/ oc（OC推送）',
  `subject_count` int DEFAULT NULL COMMENT '导入科目数',
  `success` bit(1) DEFAULT NULL COMMENT '是否导入成功',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id，唯一',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK_2x59bocysb5q46max3rqks6ce` (`task_period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='期初导入结果-步骤2详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_item` (
  `task_item_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务单体id',
  `task_id` bigint DEFAULT NULL COMMENT '所属任务的id',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套id',
  `company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '账套名称',
  `task_item_log` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '任务单体的执行日志',
  `task_item_status` int DEFAULT NULL COMMENT '任务执行是否成功',
  `task_params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `invoice_start_date` date DEFAULT NULL COMMENT '任务下载发票的开始日期',
  `invoice_end_date` date DEFAULT NULL COMMENT '任务下载发票的结束日期',
  `invoice_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '发票类型',
  PRIMARY KEY (`task_item_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_payment_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行缴费查询的 oc_task.id，用于追溯 OC 实例和原始结果',
  `paid_amount` decimal(14,2) DEFAULT NULL COMMENT '已缴税额（元）',
  `pay_deadline` date DEFAULT NULL COMMENT '缴款截止日期（税局显示的最后缴款日）',
  `pay_status` varchar(20) DEFAULT NULL COMMENT '缴款状态：paid / unpaid / partial / na',
  `queried_at` datetime(6) DEFAULT NULL COMMENT '最后查询时间',
  `screenshot_url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'OC 截图URL（缴费查询结果页截图）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  `tax_amount` decimal(14,2) DEFAULT NULL COMMENT '应缴税额（元）',
  `tax_code` varchar(50) NOT NULL COMMENT '税种编码（与 task_tax_item.tax_code 一致）',
  `tax_name` varchar(100) NOT NULL COMMENT '税种名称',
  `unpaid_amount` decimal(14,2) DEFAULT NULL COMMENT '未缴税额（元）= tax_amount - paid_amount',
  `screenshot_urls` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'OC 截图URL列表（JSON数组，缴费查询结果页截图）',
  PRIMARY KEY (`id`),
  KEY `ix_payment_item_tp` (`task_period_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='缴费查询税款明细-步骤7详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_period` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `account_set_id` bigint NOT NULL COMMENT '账套ID，关联 account_sets.id',
  `created_at` datetime(6) DEFAULT NULL COMMENT '记录创建时间',
  `error_msg` text COMMENT '最近错误信息',
  `error_step` varchar(32) DEFAULT NULL COMMENT '最近出错的步骤名称（如 step_data），用于界面高亮',
  `oc_instance_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '指定的 OpenClaw 实例编号（如 OC-01），覆盖账套默认配置；为空则使用账套绑定值',
  `period` varchar(7) NOT NULL COMMENT '账期，格式 YYYY-MM，如 2025-12',
  `step_bookkeep` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '做账状态',
  `step_data` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '获取数据整体状态（由3个子任务聚合，取最差值）',
  `step_init` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '导入期初状态（done/skipped/na/pending/error）',
  `step_payment` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '缴费查询状态',
  `step_tax_iit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '个税申报状态',
  `step_tax_vat` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '国税申报状态',
  `step_verify` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '核验税务状态',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  `init_uploaded` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '期初是否已上传（核验结果写入）：yes / no / unknown',
  `step_annual_report` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'na' COMMENT '工商年报状态。对应 OC 任务类型 annual_business_report。工商年报按自然年申报，非每月必做，不需要时置 na',
  `step_tax_national` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '国税申报整体状态。明细见 task_tax_item。首先执行 fetch_tax_items 收集税目，再逐个申报',
  `tax_items_fetched` varchar(5) DEFAULT 'no' COMMENT '国税税目是否已收集：yes / no。fetch_tax_items 任务完成后置 yes，之后才逐个下发申报任务',
  `declare_completed` bit(1) NOT NULL DEFAULT b'0' COMMENT '本征期申报是否完成（人工标记）：false=未完成，true=已完成',
  `step_bookkeep_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '做账-已核查标记（人工）',
  `step_data_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '获取数据-已核查标记（人工）',
  `step_init_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '导入期初-已核查标记（人工）',
  `step_payment_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '缴费-已核查标记（人工）',
  `step_tax_annual` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '税务年报状态（财务报表年报 + 企业所得税年报）。税务年报按自然年申报，任意月份可下发。明细见 task_tax_annual_item',
  `step_tax_annual_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '税务年报-已核查标记（人工）',
  `step_tax_iit_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '个税申报-已核查标记（人工）',
  `step_tax_national_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '国税申报-已核查标记（人工）',
  `step_verify_checked` bit(1) NOT NULL DEFAULT b'0' COMMENT '核验税务-已核查标记（人工）：false=未核查，true=已核查',
  `pre_declare_confirmed` bit(1) NOT NULL DEFAULT b'0' COMMENT '预申报财务已确认（报税前 gate 持久化/防重报）',
  `pre_declare_confirmed_at` datetime(6) DEFAULT NULL COMMENT '预申报确认时间',
  `pre_declare_confirmed_by` varchar(64) DEFAULT NULL COMMENT '预申报确认操作人（BT 传入或系统标识；@SaIgnore 端点取不到登录人时回退）',
  `step_archive` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '月度归档完成（报税后归档；pending/running/done/error/skipped）',
  `step_carry` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '结转/关账完成（pending/running/done/error/skipped）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKpwpcp58mium5scjovarqefxr0` (`account_set_id`,`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='任务工作台-账期任务主表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_tax_annual_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_set_id` bigint NOT NULL COMMENT '关联 account_sets.id',
  `created_at` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `declare_result` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '申报结果（JSON），由 OC 回调时写入，原始保留',
  `declare_status` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'pending' COMMENT '申报状态：pending / running / done / error / skipped',
  `error_msg` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '错误信息（error 时填入）',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '执行时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '关联 oc_task.id（申报任务），用于追溯 OC 实例��原始结果',
  `report_type` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'all' COMMENT '年报类型：all（财务报表+企业所得税合并下发，当前默认） / financial_statement / enterprise_income_tax',
  `screenshot_urls` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '申报截图URL列表（JSON数组，如 ["url1","url2"]）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  `tax_items` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT 'OC 回调 result.tax_items JSON（企业所得税应纳税额等，格式：[{"税种名称":"企业所得税","应纳税额":"12345.00","滞纳金":"0.00"}]）',
  `tax_year` varchar(4) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '申报所属税年，如 2025',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKakbyxgbq0q2q6i9wx34yq7884` (`account_set_id`,`tax_year`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='税务年报记录-财务报表年报+企业所得税年报';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_tax_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `declare_cycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '申报频率：monthly（月报）/ quarterly（季报）/ annual（年报）',
  `declare_deadline` date DEFAULT NULL COMMENT '申报截止日期（税局显示，如 2026-01-15）',
  `declare_period` varchar(20) DEFAULT NULL COMMENT '申报所属期（如 2025-12，可能与账期不同）',
  `declare_result` text COMMENT '申报结果（JSON），由 OC 回调时写入，原始保留。{result_text, form_no, ...}',
  `declare_status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '申报状态：pending（待申报）/ running（申报中）/ done（申报成功）/ failed（申报失败）/ skipped（免申报/跳过）/ exempt（本期无需申报）',
  `declared_amount` decimal(14,2) DEFAULT NULL COMMENT '申报税额（元，done 后填入；负数表示留抵）',
  `error_msg` text COMMENT '错误信息（failed 时填入）',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '申报完成时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行申报的 oc_task.id（declare_tax_item 任务），用于追溯 OC 实例和原始结果',
  `screenshot_url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '申报截图URL',
  `sort_order` int DEFAULT '0' COMMENT '显示排序（fetch_tax_items 返回的顺序）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  `tax_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '税种编码（由 fetch_tax_items 收集后填入，以税局实际数据为准）',
  `tax_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '税种名称（税局原始文本，如增值税）',
  `screenshot_urls` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '申报截图URL列表（JSON数组，如 ["url1","url2"]），每个税种可有多张截图',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK6fdddrqsk59sls4i708sgb4p1` (`task_period_id`,`tax_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='国税申报税目-步骤5详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_unchecked_invoice` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `amount` decimal(18,2) DEFAULT NULL COMMENT '金额（不含税）',
  `business_type` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '业务类型',
  `buyer_tax_no` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '购买方识别号',
  `check_time` varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '勾选时间',
  `deductible_tax_amount` decimal(18,2) DEFAULT NULL COMMENT '有效抵扣税额',
  `difference_deduction_flag` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '差额扣除标识',
  `domestic_sales_cert_no` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '转内销证明编号',
  `invoice_code` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '发票代码',
  `invoice_number` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '发票号码',
  `invoice_source` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '发票来源',
  `invoice_state` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '发票状态',
  `invoice_type` varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '票种',
  `net_invoice_number` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '数电发票号码',
  `oc_task_id` bigint DEFAULT NULL COMMENT '关联 fxy_financial_oc_task.id，记录本批数据来源的 OC 任务',
  `red_lock_flag` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '红字锁定标志',
  `risk_level` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '发票风险等级',
  `risk_status` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '风险状态',
  `seller_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '销售方名称',
  `seller_tax_no` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '销售方纳税人识别号',
  `show_status` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'unchecked' COMMENT '显示状态：unchecked / checking / checked',
  `tax_amount` decimal(18,2) DEFAULT NULL COMMENT '票面税额',
  `trade_date` date DEFAULT NULL COMMENT '开票日期',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_vat_pre` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `declare_date` date DEFAULT NULL COMMENT '申报日期',
  `error_msg` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '错误信息',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '写入时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '关联 oc_task.id',
  `payment_deadline` date DEFAULT NULL COMMENT '缴款期限',
  `result_json` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT 'OC 原始回调结果（JSON）',
  `seq_no` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '税局序号（与 task_period_id 联合唯一，用于幂等写入）',
  `status` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT 'done' COMMENT '状态：done / error',
  `surcharge` decimal(14,2) DEFAULT NULL COMMENT '滞纳金、利息、违约金、加罚款（元）',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  `tax_item` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '税（品）目',
  `tax_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '税（费）种名称（税局原始文本，如 增值税、城市维护建设税）',
  `tax_paid` decimal(14,2) DEFAULT NULL COMMENT '实缴税额（元）',
  `tax_payable` decimal(14,2) DEFAULT NULL COMMENT '应缴税额（元）',
  `tax_period_end` date DEFAULT NULL COMMENT '税款所属期止',
  `tax_period_start` date DEFAULT NULL COMMENT '税款所属期起',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKa8l7a8smcs3tknf2shrkqgq0b` (`task_period_id`,`seq_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='做账前国税预申报税费明细';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_verify_result` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `error_msg` varchar(500) DEFAULT NULL COMMENT '失败原因',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '结果写入时间',
  `has_arrears` bit(1) DEFAULT NULL COMMENT '是否有欠税',
  `has_should_declare` bit(1) DEFAULT NULL COMMENT '是否有应申报税种',
  `has_unreported` bit(1) DEFAULT NULL COMMENT '是否有未申报税种',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行此核验的 oc_task.id',
  `qualification_status` varchar(50) DEFAULT NULL COMMENT '纳税人资格，来自 verify_items.qualification.qualification_type，如：增值税一般纳税人',
  `raw_data` text COMMENT '原始HTML和文本内容（JSON，仅用于排查）',
  `screenshots` text COMMENT '各页面截图URL（JSON对象，key：qualification/taxpayer_status/should_declare_taxes/current_unreported_taxes/tax_arrears）',
  `status` varchar(20) DEFAULT NULL COMMENT '核验状态：success / failed',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id，唯一',
  `taxpayer_status` varchar(20) DEFAULT NULL COMMENT '纳税人状态：normal正常 / cancelled注销 / abnormal非正常',
  `updated_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '最后更新时间',
  `verify_items` text COMMENT '核验结果详情（JSON），包含资质/纳税人状态/应申报/未申报/欠税',
  `verify_time` datetime(6) DEFAULT CURRENT_TIMESTAMP(6) COMMENT 'OC执行核验的时间',
  `arrears_detail` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '欠税明细（JSON数组），格式：[{tax_name, amount, deadline}]',
  `company_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司性质：general（一般纳税人）/ small_scale（小规模纳税人）/ sole（个体工商户）/ other',
  `company_type_label` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司性质描述（税局原始文本）',
  `raw_result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'OC 核验原始结果（JSON），完整保留供排查用',
  `screenshot_urls` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '核验截图URL列表（JSON数组）',
  `tax_types` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '企业税种列表（JSON数组），格式：[{tax_code, tax_name, declare_cycle, start_date, end_date}]',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK_fq5c5a1np95leaa9k41wbqqpf` (`task_period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='核验税务结果-步骤1详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_verify_result_old` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `arrears_detail` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '欠税明细（JSON数组），格式：[{tax_name,\r\n        amount,\r\n        deadline}]',
  `company_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司性质：general（一般纳税人）/ small_scale（小规模纳税人）/ sole（个体工商户）/ other',
  `company_type_label` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司性质描述（税局原始文本，如一般纳税人）',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '核验完成时间',
  `has_arrears` bit(1) DEFAULT NULL COMMENT '是否有未结清欠税：true/false',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行此核验的 oc_task.id，用于追溯 OC 实例、原始结果、重试记录',
  `raw_result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'OC 核验原始结果（JSON），完整保留供排查用',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id，唯一',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  `taxpayer_status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '纳税人状态：normal（正常）/ cancelled（注销）/ abnormal（非正常）',
  `screenshot_urls` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '核验截图URL列表（JSON数组）',
  `tax_types` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '企业税种列表（JSON数组）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `UK_fq5c5a1np95leaa9k41wbqqpf` (`task_period_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='核验税务结果-步骤1详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_verify_result_old1` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `error_msg` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '失败原因',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '结果写入时间',
  `has_arrears` bit(1) DEFAULT NULL COMMENT '是否有欠税',
  `has_should_declare` bit(1) DEFAULT NULL COMMENT '是否有应申报税种',
  `has_unreported` bit(1) DEFAULT NULL COMMENT '是否有未申报税种',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行此核验的 oc_task.id',
  `qualification_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '纳税人资格，来自 verify_items.qualification.qualification_type，如：增值税一般纳税人',
  `raw_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '原始HTML和文本内容（JSON，仅用于排查）',
  `screenshots` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '各页面截图URL（JSON对象，key：qualification/taxpayer_status/should_declare_taxes/current_unreported_taxes/tax_arrears）',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '核验状态：success / failed',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id，唯一',
  `taxpayer_status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '纳税人状态：normal正常 / cancelled注销 / abnormal非正常',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  `verify_items` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '核验结果详情（JSON），包含资质/纳税人状态/应申报/未申报/欠税',
  `verify_time` datetime(6) DEFAULT NULL COMMENT 'OC执行核验的时间',
  `arrears_detail` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '欠税明细（JSON数组），格式：[{tax_name, amount, deadline}]',
  `company_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司性质：general（一般纳税人）/ small_scale（小规模纳税人）/ sole（个体工商户）/ other',
  `company_type_label` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司性质描述（税局原始文本）',
  `raw_result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'OC 核验原始结果（JSON），完整保留供排查用',
  `screenshot_urls` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '核验截图URL列表（JSON数组）',
  `tax_types` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '企业税种列表（JSON数组），格式：[{tax_code, tax_name, declare_cycle, start_date, end_date}]',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `UK_fq5c5a1np95leaa9k41wbqqpf` (`task_period_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='核验税务结果-步骤1详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_task_verify_sub` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `error_msg` text COMMENT '错误信息',
  `executed_at` datetime(6) DEFAULT NULL COMMENT '最后执行时间',
  `oc_task_id` bigint DEFAULT NULL COMMENT '执行此子任务的 oc_task.id',
  `result_json` text COMMENT '结果数据（JSON），各子任务字段不同',
  `screenshot_url` text COMMENT 'OC 截图URL',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '子任务状态：pending / running / done / error',
  `sub_type` varchar(40) NOT NULL COMMENT '子任务类型：verify_taxpayer / verify_arrears / verify_undeclared / verify_required_taxes',
  `task_period_id` bigint NOT NULL COMMENT '关联 task_period.id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKs6c9x0yw9j36l4f2kggov2l4q` (`task_period_id`,`sub_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='核验税务子任务-步骤1详情';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_bureau_address` (
  `id` int NOT NULL,
  `pin_yin` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `city` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `city_tax_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `min_first_sort_one` bigint DEFAULT NULL COMMENT '最小先执行1',
  `execute_count_one` bigint DEFAULT NULL COMMENT '计算执行次数1',
  `max_execute_count_one` bigint DEFAULT NULL COMMENT '最大执行次数1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='税局地址表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_check_report` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `customer_id` bigint NOT NULL COMMENT '客户 ID',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `period_start` date DEFAULT NULL COMMENT '检查期起',
  `period_end` date DEFAULT NULL COMMENT '检查期止',
  `overall_score` int DEFAULT NULL COMMENT '总分（0-100）',
  `risk_level` varchar(16) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '风险等级 green/yellow/red',
  `dimensions_json` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '9 维度评分 JSON',
  `findings_json` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '风险点 JSON',
  `recommendations_json` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '建议 JSON',
  `report_pdf_url` varchar(512) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT 'PDF URL（导出后回填）',
  `created_at` datetime NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_account_sets_period` (`account_sets_id`,`period_start`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='税务检查报告（FN-NEW-02 mock）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_classification` (
  `code` varchar(20) NOT NULL COMMENT '分类编码（9-19 位）',
  `name` varchar(200) NOT NULL COMMENT '商品/服务名称',
  `category` varchar(100) DEFAULT NULL COMMENT '大类（如"信息技术服务"）',
  `default_tax_rate` decimal(5,4) DEFAULT NULL COMMENT '默认适用税率/征收率（如 0.13/0.09/0.06/0.03）',
  `applicable_taxpayer_type` varchar(20) DEFAULT NULL COMMENT '适用纳税人类型 GENERAL/SMALL_SCALE/BOTH',
  `remark_required` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否备注必填（不动产/建筑服务）',
  `parent_code` varchar(20) DEFAULT NULL COMMENT '上级编码（层级关系）',
  PRIMARY KEY (`code`),
  KEY `idx_category` (`category`),
  KEY `idx_parent_code` (`parent_code`),
  FULLTEXT KEY `ft_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='商品税收分类编码（FN-INVOICE-03）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_classification_code` (
  `serial_no` int NOT NULL COMMENT '序号 1-4205[FLYWAY_SOURCE]',
  `code_pian` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-篇[FLYWAY_SOURCE]',
  `code_lei` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-类[FLYWAY_SOURCE]',
  `code_zhang` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-章[FLYWAY_SOURCE]',
  `code_jie` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-节[FLYWAY_SOURCE]',
  `code_tiao` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-条[FLYWAY_SOURCE]',
  `code_kuan` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-款[FLYWAY_SOURCE]',
  `code_xiang` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-项[FLYWAY_SOURCE]',
  `code_mu` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-目[FLYWAY_SOURCE]',
  `code_zimu` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-子目[FLYWAY_SOURCE]',
  `code_ximu` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '编码-细目[FLYWAY_SOURCE]',
  `merged_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '合并编码 19 位（开票实际填这个）[FLYWAY_SOURCE]',
  `goods_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '货物和劳务名称[FLYWAY_SOURCE]',
  `short_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '商品和服务分类简称[FLYWAY_SOURCE]',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '说明[FLYWAY_SOURCE]',
  `parent_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '父节点 merged_code；篇=NULL[FLYWAY_SOURCE]',
  `level` tinyint NOT NULL DEFAULT '0' COMMENT '层级 1=篇 2=类 3=章 4=节 5=条 6=款 7=项 8=目 9=子目 10=细目[FLYWAY_SOURCE]',
  PRIMARY KEY (`serial_no`) USING BTREE,
  UNIQUE KEY `uk_merged_code` (`merged_code`) USING BTREE,
  KEY `idx_goods_name` (`goods_name`) USING BTREE,
  KEY `idx_short_name` (`short_name`) USING BTREE,
  KEY `idx_parent` (`parent_code`) USING BTREE,
  KEY `idx_level` (`level`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='商品和服务税收分类编码原始码表（FN-NEW-T1）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_declare` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID，关联 fxy_financial_account_sets.id',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `declare_period` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '申报期限',
  `is_effective` bit(1) DEFAULT NULL COMMENT '是否实际有该税费认定：1=有，0=无（占位记录）',
  `main_add_flag` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '主附税标志',
  `tax_item` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '税目',
  `tax_period` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '纳税（费）期限',
  `tax_subitem` varchar(64) DEFAULT NULL COMMENT '子目',
  `tax_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '税（费）种',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间（用户可据此判断是否重新抓取）',
  `valid_from` date DEFAULT NULL COMMENT '认定有效期起',
  `valid_to` date DEFAULT NULL COMMENT '认定有效期止',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='应申报税费种信息';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_filing_annual` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `account_set_id` bigint NOT NULL COMMENT '账套ID，关联 account_sets.id',
  `annual_remark` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '年报备注',
  `created_at` datetime(6) DEFAULT NULL COMMENT '记录创建时间',
  `enterprise_annual_report` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '企业年报',
  `industry_commercial_annual_report` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '工商年报',
  `tax_year` int NOT NULL COMMENT '报税年份，如 2026',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKfq357hj89wvfa8kegpgeeii2m` (`account_set_id`,`tax_year`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='报税情况-年报';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_filing_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `account_set_id` bigint NOT NULL COMMENT '账套ID，关联 account_sets.id；账套唯一',
  `business_income_enabled` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否办理经营所得',
  `created_at` datetime(6) DEFAULT NULL COMMENT '记录创建时间',
  `nature` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '性质',
  `remark` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '备注',
  `remark1` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '备注1',
  `remark2` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '备注2',
  `remark3` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '备注3',
  `remark4` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '备注4',
  `salary_wages_enabled` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否办理工资薪金',
  `tax_handling_old_account` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '办税+旧账（合并描述）',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKt7ijopoy4pyyhb0dpiw7ppkra` (`account_set_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='报税信息';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_filing_status` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `account_set_id` bigint NOT NULL COMMENT '账套ID，关联 account_sets.id',
  `business_income` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '经营所得（文字说明）',
  `business_income_tax` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '经营所得税款（自由文本）',
  `created_at` datetime(6) DEFAULT NULL COMMENT '记录创建时间',
  `salary_wages` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '工资薪金（文字说明）',
  `salary_wages_tax` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '工资薪金税款（自由文本）',
  `state_tax` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '国税（文字说明）',
  `state_tax_amount` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '国税税款（自由文本）',
  `tax_period` varchar(7) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '报税账期，格式 YYYY-MM，如 2026-05',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '最后更新时间',
  `iit_screenshot_sent` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否已把个税截图发给客户',
  `iit_screenshot_sent_at` datetime(6) DEFAULT NULL COMMENT '标记已发送时间',
  `iit_screenshot_sent_by` bigint DEFAULT NULL COMMENT '操作人 user id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKh9vj3ioq5f2vl0sml78sgcq09` (`account_set_id`,`tax_period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='报税情况';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_login_account` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `login_type` varchar(20) NOT NULL DEFAULT 'PASSWORD' COMMENT '登录类型：PASSWORD-办税员密码',
  `password` varchar(255) NOT NULL COMMENT '密码（加密存储）',
  `phone_number` varchar(20) NOT NULL COMMENT '手机号',
  `status` varchar(20) DEFAULT 'ACTIVE' COMMENT '状态：ACTIVE-激活, INACTIVE-停用',
  `update_time` datetime(6) DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='办税员管理表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_login_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_sets_id` bigint NOT NULL COMMENT '账套ID',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `error_message` text COMMENT '错误信息',
  `login_status` varchar(20) DEFAULT NULL COMMENT '登录状态：SUCCESS-成功, FAILED-失败',
  `login_time` datetime(6) NOT NULL COMMENT '登录时间',
  `login_type` varchar(20) NOT NULL COMMENT '登录类型：PASSWORD-办税员密码, SMS-短信验证码, QRCODE-扫码登录',
  `phone_number` varchar(20) DEFAULT NULL COMMENT '手机号',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='税务登录记录表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_officer` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account_set_id` bigint NOT NULL COMMENT '所属账套ID',
  `created_at` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `is_default` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否默认使用（每个账套只有一个默认，下发时优先使用）',
  `login_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'password' COMMENT '登录方式：password（账号密码）/ ca（CA证书）',
  `name` varchar(50) NOT NULL COMMENT '办税员姓名',
  `password` varchar(100) DEFAULT NULL COMMENT '电税密码',
  `phone` varchar(20) DEFAULT NULL COMMENT '登录手机号 / 办税员账号',
  `remark` varchar(200) DEFAULT NULL COMMENT '备注',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `id_card` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '法人身份证号（loginType=legal_person 时使用）',
  `is_system` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否系统内���办税员（不可删除）',
  `proxy_tax_no` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '代理机构税号（loginType=proxy 时使用）',
  `login_mode` varchar(10) NOT NULL DEFAULT 'auto' COMMENT '登录方式：auto(自动:办税员/代理)/manual(手动:BT内RPA+用户实时交互 扫码/短信)',
  `manual_method` varchar(10) DEFAULT NULL COMMENT '手动登录子方式：qrcode(扫码)/sms(短信)，仅 login_mode=manual 时有意义',
  `status` varchar(20) NOT NULL DEFAULT 'ACTIVE' COMMENT '启用状态：ACTIVE 启用 / INACTIVE 停用',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='办税员';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_payer` (
  `account_sets_id` bigint NOT NULL COMMENT '账套id',
  `mobile1` varchar(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '18963408530',
  `mobile2` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '19906406841',
  `mobile3` varchar(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '18006443296',
  PRIMARY KEY (`account_sets_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='办税人，账套表所添加的办税人';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_payment` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套id',
  `company_name` varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '账套名',
  `tax_payment_name` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '支付截图路径',
  `tax_payment_flag` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '是否需要支付',
  `account_set_id` bigint DEFAULT NULL COMMENT '账套id',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_report_result` (
  `account_set_id` bigint DEFAULT NULL COMMENT '账套id',
  `tax_time` date DEFAULT NULL COMMENT '报税时间yyyy-mm',
  `all_count` int DEFAULT NULL COMMENT '申报总数',
  `success_count` int DEFAULT NULL COMMENT '成功数量',
  `img_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '图片路径',
  `id` bigint NOT NULL AUTO_INCREMENT,
  `flag` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ax_report_result_account_set_id` (`account_set_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报税项目结果表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_table` (
  `tax_id` bigint NOT NULL COMMENT '税表id',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套id',
  `company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '账套名称',
  `img_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '报税情况截图',
  `flag` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '获取标记',
  `check_date` date DEFAULT NULL COMMENT '核验日期（最近一次成功核验的日期）',
  `tax_type` varchar(100) DEFAULT NULL COMMENT '报税类型',
  `tax_state` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '报税状态',
  `tax_end_time` date DEFAULT NULL COMMENT '报税截止时间',
  PRIMARY KEY (`tax_id`),
  KEY `idx_tax_table_account_sets_id` (`account_sets_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报税';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_tax_table_sort` (
  `id` bigint NOT NULL COMMENT '主键',
  `tax_type` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '报税类型',
  `sort` int DEFAULT NULL COMMENT '排序',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报税条目排序';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_sets_id` bigint DEFAULT NULL,
  `check_date` datetime(6) NOT NULL,
  `failure_reason` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `result` bit(1) NOT NULL,
  `state` bit(1) NOT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_declare_self_inspection` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `credit_code` varchar(100) DEFAULT NULL COMMENT '统一社会信用代码',
  `img_url` varchar(100) DEFAULT NULL COMMENT '自检结果截图',
  `problem_description` text COMMENT '问题描述',
  `period` date DEFAULT NULL COMMENT '自检账期',
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套id',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_invoice` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID',
  `check_date` datetime(6) DEFAULT NULL COMMENT '任务时间',
  `failure_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `result` int DEFAULT NULL,
  `state` int DEFAULT NULL,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `end_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '执行结束时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_invoice_copy1` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_sets_id` bigint DEFAULT NULL COMMENT '账套ID',
  `check_date` datetime(6) DEFAULT NULL COMMENT '任务时间',
  `failure_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `result` bit(1) DEFAULT NULL,
  `state` bit(1) DEFAULT NULL,
  `crete_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_invoice_result` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `timed_task_invoice_id` bigint DEFAULT NULL COMMENT '发票任务ID',
  `invoice_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '发票类型 已勾选，未勾选，普票',
  `reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '任务结果',
  `count` int DEFAULT NULL COMMENT '发票数量',
  `amount` decimal(16,4) DEFAULT NULL COMMENT '发票金额',
  `tax_amount` decimal(16,4) DEFAULT NULL COMMENT '发票税额',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_online_tasks` (
  `id` bigint NOT NULL,
  `account_sets id` bigint DEFAULT NULL COMMENT '账套id',
  `implementation_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '执行内容',
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '任务类型',
  `initiator` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '发起人',
  `is_finish` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '是否执行完成',
  `electricity_tax_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '税局手机号',
  `electricity_tax_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '税局密码',
  `account_sets_id` bigint DEFAULT NULL,
  `electricity_tax_password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_payment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_sets_id` bigint DEFAULT NULL,
  `img_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `total_taxes` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `check_date` date DEFAULT NULL,
  `tax_payment_html` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `result` int DEFAULT NULL,
  `state` int DEFAULT '0',
  `failure_reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `flag` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_tax` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_sets_id` bigint DEFAULT NULL,
  `failure_reason` varchar(255) DEFAULT NULL,
  `img_url` text,
  `result` int DEFAULT NULL,
  `state` int DEFAULT '0',
  `tax_type` varchar(255) DEFAULT NULL,
  `check_date` date DEFAULT NULL,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_task_tax_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_sets_id` bigint DEFAULT NULL,
  `failure_reason` varchar(255) DEFAULT NULL,
  `img_url` text,
  `result` int DEFAULT NULL,
  `state` int DEFAULT '0',
  `check_date` date DEFAULT NULL,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_timed_tax_name` (
  `id` int NOT NULL,
  `tax_Name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_user` (
  `id` bigint NOT NULL COMMENT '主键',
  `account_sets_num` int NOT NULL DEFAULT '99999' COMMENT '可创建账套数',
  `avatar_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '头像',
  `create_date` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '邮箱',
  `last_update` datetime(6) DEFAULT NULL COMMENT '最后活跃时间',
  `mobile` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '电话',
  `nickname` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '昵称',
  `open_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '微信 openId',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密码',
  `real_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '真实姓名',
  `union_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '微信 unionId',
  `user_num` int NOT NULL DEFAULT '99999' COMMENT '可关联用户数',
  `verify_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '获取验证码的口令',
  `can_assign_account_sets` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否可在分配账套页将账套分配给自己',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `UK_mjnjw22ovfqbufb26nnho9xum` (`mobile`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_user_account_sets` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `creator` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否是创建者',
  `current` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否是当前账套',
  `role_type` enum('Cashier','Director','Making','Manager','View') CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `user_id` bigint DEFAULT NULL COMMENT '用户ID',
  `role_id` bigint DEFAULT NULL COMMENT '角色ID',
  PRIMARY KEY (`account_sets_id`,`id`) USING BTREE,
  UNIQUE KEY `UKa1ubq21wn3lcj3qvw8w1dpwdl` (`account_sets_id`,`user_id`) USING BTREE,
  KEY `ix_uas_user_id` (`user_id`,`account_sets_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_user_image_storage_config` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `created_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '创建时间',
  `storage_root` varchar(500) NOT NULL COMMENT '图片存储根路径',
  `storage_type` tinyint NOT NULL DEFAULT '1' COMMENT '存储类型: 1-本地, 2-OSS, 3-CDN',
  `updated_at` datetime(6) DEFAULT NULL COMMENT '更新时间',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `purpose` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '路径用途说明',
  PRIMARY KEY (`id`),
  KEY `类型` (`storage_type`,`user_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户本地图片存储配置表';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_user_message` (
  `id` bigint NOT NULL COMMENT '主键',
  `last_login_time` datetime(6) DEFAULT NULL,
  `message_content` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '接收的短信内容',
  `receiver_phone_number` varchar(18) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '接收者电话',
  `sender_phone_number` varchar(255) DEFAULT NULL COMMENT '发送者电话',
  `timestamp` datetime(6) DEFAULT NULL COMMENT '发送时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK_bu414i8nms526j9xe78wy2a33` (`receiver_phone_number`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='添加用户短信信息';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_vendor` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint DEFAULT NULL COMMENT '所属辅助类别',
  `category_type` tinyint DEFAULT NULL COMMENT '所属辅助类类型',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '编码',
  `create_time` datetime(6) DEFAULT NULL,
  `enable` bit(1) DEFAULT b'1' COMMENT '是否启用',
  `mnemonics` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '助记码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注',
  `update_time` datetime(6) DEFAULT NULL,
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '经营地址',
  `category` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '供应商类别',
  `contact` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '联系人',
  `credit_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '统一社会信用代码',
  `tel_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '手机',
  PRIMARY KEY (`account_sets_id`,`id`),
  CONSTRAINT `fxy_financial_vendor_chk_1` CHECK ((`category_type` between 0 and 8))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_versions` (
  `id` bigint NOT NULL COMMENT '主键',
  `admin_id` bigint DEFAULT NULL COMMENT '管理员ID',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '更新内容',
  `create_date` date DEFAULT NULL COMMENT '创建时间',
  `publish_date` date DEFAULT NULL COMMENT '版本发布时间',
  `version_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '版本号',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `audit_date` datetime(6) DEFAULT NULL COMMENT '审核时间',
  `audit_member_id` bigint DEFAULT NULL COMMENT '审核人 ID',
  `bill_list` json DEFAULT NULL COMMENT '附件',
  `carry_forward` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是结转凭证',
  `check_tpl_id` bigint DEFAULT NULL COMMENT '结转凭证模板',
  `code` int DEFAULT NULL COMMENT '凭证号',
  `create_date` datetime(6) DEFAULT NULL COMMENT '创建时间',
  `create_member` bigint DEFAULT NULL COMMENT '制单人',
  `credit_amount` decimal(38,2) DEFAULT NULL COMMENT '贷方总金额',
  `debit_amount` decimal(38,2) DEFAULT NULL COMMENT '借方总金额',
  `locked` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否锁定',
  `month` int DEFAULT NULL COMMENT '期间月',
  `receipt_num` int DEFAULT NULL COMMENT '附单据数量',
  `remark` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '备注',
  `source_ref` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '原始单据引用（自由文本，xiaowei 自标 / BT 显示）',
  `voucher_date` date DEFAULT NULL COMMENT '凭证日期',
  `word` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '凭证字',
  `year` int DEFAULT NULL COMMENT '期间年',
  `year_month` date DEFAULT NULL COMMENT '期间年月',
  `reverse_voucher_id` bigint DEFAULT NULL COMMENT '冲销凭证ID',
  `last_update_date` datetime(6) DEFAULT NULL COMMENT '最后修改时间',
  `last_update_member` bigint DEFAULT NULL COMMENT '最后修改人',
  `cashier_id` bigint DEFAULT NULL COMMENT '出纳',
  `is_sys_auto` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否系统自动生成',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher_audit_log` (
  `id` bigint NOT NULL COMMENT '主键（雪花 ID）',
  `voucher_id` bigint NOT NULL COMMENT '凭证 ID',
  `account_sets_id` bigint NOT NULL COMMENT '账套 ID',
  `period` varchar(7) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '账期 yyyy-MM',
  `action` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT 'REJECT / EDIT / TEACHING_RULE_DRAFT',
  `ai_original_data` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT 'AI 生成的原始凭证 JSON（首次创建时存档）',
  `before` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '修改前快照（EDIT/REJECT）',
  `after` longtext CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '修改后快照（EDIT/REJECT）',
  `diff_summary` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '变更摘要（人类可读，如 "remark: A→B; reviewStatus: PENDING→APPROVED"）',
  `reason_category` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL COMMENT '拒绝/修改原因分类（SUBJECT_WRONG / AMOUNT_WRONG / FORMAT_ISSUE / ...）',
  `reason_text` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '原因描述',
  `teaching_rule` text CHARACTER SET utf8 COLLATE utf8_general_ci COMMENT '教学规则草稿（给 AI 学习）',
  `modified_by` bigint DEFAULT NULL COMMENT '操作者（user.id；0=SYSTEM）',
  `modified_at` datetime NOT NULL COMMENT '操作时间',
  PRIMARY KEY (`id`),
  KEY `idx_voucher` (`voucher_id`),
  KEY `idx_account_sets_period` (`account_sets_id`,`period`),
  KEY `idx_action_modified_at` (`action`,`modified_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='凭证审核日志（FN-NEW-AUDIT-LOG）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher_change_log` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `update_date` datetime(6) DEFAULT NULL COMMENT '修改时间',
  `update_member` bigint DEFAULT NULL COMMENT '修改人',
  `voucher` json DEFAULT NULL COMMENT '凭证明细',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证ID',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher_details` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `auxiliary_detail_id` bigint DEFAULT NULL COMMENT '辅助核算维度',
  `carry_forward` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否是结转明细',
  `credit_amount` decimal(19,6) DEFAULT NULL COMMENT '贷方金额',
  `credit_amount_for` decimal(19,6) DEFAULT NULL COMMENT '贷方原币金额',
  `credit_num` decimal(19,6) DEFAULT NULL COMMENT '贷方数量',
  `currency_id` bigint DEFAULT NULL COMMENT '币别ID',
  `debit_amount` decimal(19,6) DEFAULT NULL COMMENT '借方金额',
  `debit_amount_for` decimal(19,6) DEFAULT NULL COMMENT '借方原币金额',
  `debit_num` decimal(19,6) DEFAULT NULL COMMENT '借方数量',
  `exchange_rate` decimal(19,6) DEFAULT NULL COMMENT '汇率',
  `month` int DEFAULT NULL COMMENT '期间月',
  `num` decimal(19,6) DEFAULT NULL COMMENT '数量',
  `price` decimal(19,6) DEFAULT NULL COMMENT '单价',
  `subject_id` bigint DEFAULT NULL COMMENT '科目编码',
  `summary` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '摘要',
  `voucher_date` date DEFAULT NULL COMMENT '凭证日期',
  `voucher_id` bigint DEFAULT NULL COMMENT '关联凭证',
  `year` int DEFAULT NULL COMMENT '期间年',
  `cash_flow` bit(1) NOT NULL DEFAULT b'0' COMMENT '现金流',
  PRIMARY KEY (`account_sets_id`,`id`),
  KEY `idx_voucher_details_year_month` (`account_sets_id`,`year`,`month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher_reasoning_record` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `applied_prompts` json DEFAULT NULL COMMENT '应用的 LLM 提示词',
  `applied_rules` json DEFAULT NULL COMMENT '应用的账套规则',
  `confidence` decimal(3,2) DEFAULT NULL COMMENT '置信度 0.00-1.00',
  `created_at` datetime(6) NOT NULL COMMENT '记录创建时间',
  `data_sources` json DEFAULT NULL COMMENT '数据来源',
  `entries` json DEFAULT NULL COMMENT '借贷分录',
  `formula_cn` text COMMENT '中文计算公式',
  `period` varchar(10) NOT NULL COMMENT '账期 YYYY-MM（冗余）',
  `produced_by` varchar(32) DEFAULT NULL COMMENT '产出方：xiaowei_rule / xiaowei_llm / accountant_manual 等 7 种',
  `reasoning_text` text COMMENT '中文推理文本',
  `run_id` varchar(64) NOT NULL COMMENT '关联 bookkeeping_run_record.run_id',
  `source_invoices` json DEFAULT NULL COMMENT '关联单据 ID 列表',
  `voucher_id` bigint DEFAULT NULL COMMENT '凭证 ID — post 后回写；推理阶段为 null',
  `voucher_kind` varchar(32) NOT NULL COMMENT '凭证类型：sales / cost_carry / surtax / income_tax 等',
  `voucher_title` varchar(255) DEFAULT NULL COMMENT '凭证摘要 / 标题',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='凭证推理记录';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher_template` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `details` json DEFAULT NULL COMMENT '模板明细',
  `title` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '模板标题',
  PRIMARY KEY (`account_sets_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='凭证模板';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_voucher_word` (
  `account_sets_id` bigint NOT NULL DEFAULT '0' COMMENT '账套',
  `id` bigint NOT NULL COMMENT '主键',
  `is_default` bit(1) NOT NULL DEFAULT b'1' COMMENT '是否默认',
  `print_title` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打印标题',
  `word` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '凭证字',
  PRIMARY KEY (`account_sets_id`,`id`),
  UNIQUE KEY `uc_voucherword_accountsetsid` (`account_sets_id`,`word`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fxy_financial_wx_group_chat_message_collect` (
  `id` bigint NOT NULL COMMENT '主键',
  `chat_name` varchar(255) DEFAULT NULL COMMENT '群聊名称（finmaster 推送时的群名）',
  `content` longtext COMMENT '消息内容（命中前后约10分钟的聚合聊天文本；体量可能很大，采用 LONGTEXT）',
  `create_time` datetime(6) DEFAULT NULL COMMENT '创建时间（入库时间，由 service 端 LocalDateTime.now() 填入）',
  `deleted` int DEFAULT NULL COMMENT '是否删除：0=未删除（默认）/ 1=已删除（逻辑删除位）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='企业微信群聊采集（命中关键词的前后10分钟聊天，一次命中一行）';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `newtable` (
  `credit_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `id` int NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sms` (
  `id` int NOT NULL AUTO_INCREMENT,
  `sender_phone_number` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `receiver_phone_number` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `message_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `timestamp` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `temporary_company` (
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '公司名',
  `credit_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;



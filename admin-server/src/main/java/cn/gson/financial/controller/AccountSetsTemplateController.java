package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.common.SubjectExcelUtils;
import cn.gson.financial.kernel.config.AccountSetsProcessor;
import cn.gson.financial.kernel.config.BackupProcessor;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.exception.ServiceException;
import cn.gson.financial.kernel.model.entity.AccountSetsTemplate;
import cn.gson.financial.kernel.model.entity.Report;
import cn.gson.financial.kernel.model.entity.Subject;
import cn.gson.financial.kernel.model.vo.SubjectVo;
import cn.gson.financial.kernel.service.AccountSetsTemplateService;
import cn.gson.financial.kernel.service.ReportService;
import cn.hutool.core.bean.BeanUtil;
import cn.hutool.core.bean.copier.CopyOptions;
import cn.hutool.core.io.FileUtil;
import cn.hutool.core.lang.Assert;
import cn.hutool.core.util.StrUtil;
import cn.hutool.core.util.ZipUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年05月12日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequestMapping("/ast")
@RequiredArgsConstructor
@SaCheckLogin
public class AccountSetsTemplateController {

    private final AccountSetsTemplateService templateService;

    private final SubjectExcelUtils excelUtils;

    private final ReportService reportService;

    private final List<BackupProcessor> backupProcessors;

    private final List<AccountSetsProcessor> accountSetsProcessors;

    @GetMapping
    public JsonResult list() {
        return JsonResult.successful(templateService.list());
    }

    @PostMapping
    public JsonResult save(@RequestBody AccountSetsTemplate accountSetsTemplate) {
        boolean isNew = accountSetsTemplate.getId() == null;
        AccountSetsTemplate setsTemplate = templateService.save(accountSetsTemplate);
        if (isNew) {
            //初始化默认模板
            List<Report> list = reportService.list(0L);
            list.forEach(report -> {
                Report bean = BeanUtil.toBean(report, Report.class, CopyOptions.create().setIgnoreProperties("id", "accountSetsId"));
                bean.setAccountSetsId(setsTemplate.getId());
                reportService.save(bean);
            });
        }
        return JsonResult.successful();
    }

    @PostMapping("encoding/{templateId}")
    public JsonResult updateEncoding(@PathVariable Long templateId, @RequestBody List<Integer> encoding) {
        templateService.updateEncoding(templateId, encoding);
        return JsonResult.successful();
    }

    @GetMapping("items/{templateId}")
    public JsonResult itemList(@PathVariable Long templateId, String type) {
        return JsonResult.successful(templateService.itemList(templateId, type));
    }

    @PostMapping("items")
    public JsonResult saveItem(@RequestBody Subject item) {
        templateService.saveItem(item);
        return JsonResult.successful();
    }

    @DeleteMapping("{templateId:\\d+}")
    public JsonResult deleteAstTemplate(@PathVariable Long templateId) {
        templateService.delete(templateId);
        return JsonResult.successful();
    }

    @DeleteMapping("items/{templateId}/{itemId:\\d+}")
    public JsonResult deleteItem(@PathVariable Long templateId, @PathVariable Long itemId) {
        templateService.deleteItem(templateId, itemId);
        return JsonResult.successful();
    }

    @DeleteMapping("items/{templateId}")
    public JsonResult delete(@PathVariable Long templateId) {
        templateService.delete(templateId);
        return JsonResult.successful();
    }

    @PostMapping("/import/{templateId}")
    public JsonResult importVoucher(@RequestParam("file") MultipartFile multipartFile, @PathVariable Long templateId) {
        try {
            AccountSetsTemplate accountSetsTemplate = templateService.load(templateId);
            List<SubjectVo> voucherList = excelUtils.readExcel(multipartFile.getInputStream(), accountSetsTemplate.getEncoding(), accountSetsTemplate.getSubjectCategory(), templateId);
            templateService.importVoucher(templateId, voucherList);
            return JsonResult.successful();
        } catch (ServiceException e) {
            return JsonResult.failure(e.getMessage());
        } catch (Exception e) {
            log.error("导入失败", e);
            return JsonResult.failure("导入失败~");
        }
    }

    /**
     * 导入模板数据
     *
     * @param multipartFile
     * @param templateId
     * @return
     */
    @PostMapping("/import/data/{templateId}")
    @Transactional
    public JsonResult importData(@RequestParam("file") MultipartFile multipartFile, @PathVariable Long templateId) {
        AccountSetsTemplate accountSetsTemplate = templateService.load(templateId);

        Assert.isTrue(multipartFile.getOriginalFilename().startsWith(accountSetsTemplate.getTitle()), "请选择【" + accountSetsTemplate.getTitle() + "-模板数据.zip】数据进行导入～");

        try {
            File bakTempRoot = new File(FileUtil.getTmpDir(), "ast-" + templateId + "/backup/tem" + System.currentTimeMillis());
            bakTempRoot.mkdirs();

            ZipUtil.unzip(multipartFile.getInputStream(), bakTempRoot, StandardCharsets.UTF_8);
            List<File> files = FileUtil.loopFiles(bakTempRoot);
            Map<String, String> dataJson = new HashMap<>();
            files.forEach(file -> dataJson.put(FileUtil.mainName(file), FileUtil.readString(file, StandardCharsets.UTF_8)));

            accountSetsProcessors.forEach(p -> p.clear(templateId));

            for (BackupProcessor bp : backupProcessors) {
                if (StrUtil.isNotEmpty(dataJson.get(bp.backupType().getSimpleName()))) {
                    bp.recover(templateId, dataJson.get(bp.backupType().getSimpleName()));
                }
            }
            FileUtil.del(bakTempRoot);
            return JsonResult.successful();
        } catch (Exception e) {
            log.error("导入失败", e);
            return JsonResult.failure("导入失败~");
        }
    }

    /**
     * 导出模板数据
     *
     * @param templateId
     * @return
     */
    @GetMapping("/export/data/{templateId}")
    public ResponseEntity<byte[]> importData(@PathVariable Long templateId) {
        File bakTempRoot = new File(FileUtil.getTmpDir(), "ast-" + templateId + "/backup/tem" + System.currentTimeMillis());
        bakTempRoot.mkdirs();

        backupProcessors.forEach(s -> {
            String jsonData = s.backup(templateId);
            if (!"[]".equals(jsonData)) {
                String bakType = s.backupType().getSimpleName();
                File backData = new File(bakTempRoot, StrUtil.toCamelCase(bakType, '.') + ".json");
                FileUtil.writeString(jsonData, backData, StandardCharsets.UTF_8);
            }
        });

        AccountSetsTemplate setsTemplate = templateService.load(templateId);
        File bakTempZip = new File(FileUtil.getTmpDir(), "ast-" + templateId + "/backup/" + setsTemplate.getTitle() + "-模板数据.zip");
        ZipUtil.zip(bakTempRoot.getAbsolutePath(), bakTempZip.getAbsolutePath());

        FileUtil.del(bakTempRoot);

        HttpHeaders headers = new HttpHeaders();
        headers.setContentDispositionFormData("attachment", URLEncoder.encode(bakTempZip.getName(), StandardCharsets.UTF_8));
        return ResponseEntity.ok()
                .headers(headers)
                .contentLength(bakTempZip.length())
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(FileUtil.readBytes(bakTempZip));
    }
}

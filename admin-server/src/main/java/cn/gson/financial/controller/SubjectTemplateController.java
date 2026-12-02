package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.common.SubjectExcelUtils;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.exception.ServiceException;
import cn.gson.financial.kernel.model.entity.AccountSetsTemplate;
import cn.gson.financial.kernel.model.entity.Subject;
import cn.gson.financial.kernel.model.vo.SubjectVo;
import cn.gson.financial.kernel.service.AccountSetsTemplateService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequestMapping("/subject/template")
@RequiredArgsConstructor
@SaCheckLogin
public class SubjectTemplateController {

    private final AccountSetsTemplateService templateService;

    private final SubjectExcelUtils excelUtils;

    @GetMapping
    public JsonResult list() {
        return JsonResult.successful(templateService.list());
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

    @DeleteMapping("items/{templateId}/{itemId:\\d+}")
    public JsonResult deleteItem(@PathVariable Long templateId, @PathVariable Long itemId) {
        templateService.deleteItem(templateId, itemId);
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
            throw new ServiceException("导入失败~", e);
        }
    }
}

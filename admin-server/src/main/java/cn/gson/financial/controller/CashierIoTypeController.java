package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.CashierIoType;
import cn.gson.financial.kernel.model.entity.CashierIoTypeVoucherTemplate;
import cn.gson.financial.kernel.service.CashierIoTypeService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月26日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("/cashier/io")
@RequiredArgsConstructor
public class CashierIoTypeController {

    private final CashierIoTypeService cashierIoTypeService;

    @GetMapping("{accountSetsId}")
    public JsonResult list(@PathVariable Long accountSetsId, String filter) {
        return JsonResult.successful(cashierIoTypeService.list(accountSetsId, filter));
    }

    @PostMapping
    public JsonResult create(@RequestBody CashierIoType cashierIoType) {
        cashierIoTypeService.save(cashierIoType);
        return JsonResult.successful();
    }

    @DeleteMapping
    public JsonResult delete(Long accountSetsId, Long id) {
        cashierIoTypeService.delete(accountSetsId, id);
        return JsonResult.successful();
    }

    @GetMapping("template")
    public JsonResult templateList(Long accountSetsId) {
        return JsonResult.successful(cashierIoTypeService.templateList(accountSetsId, null, null));
    }

    @PostMapping("template")
    public JsonResult createTemplate(@RequestBody List<CashierIoTypeVoucherTemplate> cashierIoTypeVoucherTemplateList) {
        cashierIoTypeVoucherTemplateList.forEach(cashierIoTypeService::saveTemplate);
        return JsonResult.successful();
    }

    @DeleteMapping("template")
    public JsonResult deleteTemplate(Long[] templateId, Long accountSetsId) {
        cashierIoTypeService.deleteTemplate(accountSetsId, templateId);
        return JsonResult.successful();
    }
}

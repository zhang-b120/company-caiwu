package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.Report;
import cn.gson.financial.kernel.model.entity.ReportItems;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2019开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2019年09月05日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("/report/template/{accountSetsId}")
@RequiredArgsConstructor
public class ReportController {

    private final ReportService reportService;

    @GetMapping
    public JsonResult list(@PathVariable Long accountSetsId) {
        return JsonResult.successful(reportService.list(accountSetsId));
    }

    @GetMapping("items/{templateId}")
    public JsonResult items(@PathVariable Long templateId, @PathVariable Long accountSetsId) {
        return JsonResult.successful(reportService.items(templateId, accountSetsId, null));
    }

    @PostMapping("items")
    public JsonResult saveItems(@RequestBody ReportItems reportItems, @PathVariable Long accountSetsId) {
        reportItems.setAccountSetsId(accountSetsId);
        reportService.saveItems(reportItems);
        return JsonResult.successful();
    }

    @PostMapping("items/formula")
    public JsonResult saveItemsFormula(@RequestBody ReportItems reportItems, @PathVariable Long accountSetsId) {
        reportItems.setAccountSetsId(accountSetsId);
        reportService.saveItemsFormula(reportItems);
        return JsonResult.successful();
    }

    @GetMapping("byKey")
    public JsonResult listByKey(String templateKey, Long templateId, @PathVariable Long accountSetsId) {
        return JsonResult.successful(reportService.listByKey(templateKey, templateId));
    }

    @PostMapping
    public JsonResult save(@RequestBody Report report, @PathVariable Long accountSetsId) {
        report.setAccountSetsId(accountSetsId);
        reportService.save(report);
        return JsonResult.successful();
    }

    @PutMapping
    public JsonResult update(@RequestBody Report report, @PathVariable Long accountSetsId) {
        report.setAccountSetsId(accountSetsId);
        reportService.save(report);
        return JsonResult.successful();
    }


    @GetMapping("/{id:\\d+}")
    public JsonResult load(@PathVariable Long id, @PathVariable Long accountSetsId) {
        return JsonResult.successful(reportService.getOne(id, accountSetsId));
    }

    @DeleteMapping("/{id:\\d+}")
    public JsonResult delete(@PathVariable Long id, @PathVariable Long accountSetsId) {
        reportService.delete(new PrimaryKey(id, accountSetsId));
        return JsonResult.successful();
    }

    @DeleteMapping("items/{id:\\d+}")
    public JsonResult deleteItems(@PathVariable Long id, @PathVariable Long accountSetsId) {
        reportService.deleteItems(new PrimaryKey(id, accountSetsId));
        return JsonResult.successful();
    }
}

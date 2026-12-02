package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.SalaryField;
import cn.gson.financial.kernel.model.entity.SalarySocial;
import cn.gson.financial.kernel.model.entity.SalaryVoucherTemplate;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.SalaryFiledService;
import cn.gson.financial.kernel.service.SalarySocialService;
import cn.gson.financial.kernel.service.SalaryVoucherTemplateService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年09月20日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("salary")
@RequiredArgsConstructor
public class SalaryController {

    private final SalarySocialService socialSecurityService;

    private final SalaryVoucherTemplateService svts;

    private final SalaryFiledService salaryFieldService;

    @GetMapping("social")
    private JsonResult socialList(Long accountSetsId) {
        return JsonResult.successful(socialSecurityService.list(accountSetsId));
    }

    @PostMapping("social")
    private JsonResult socialSave(@RequestBody SalarySocial socialSecurity, Long accountSetsId) {
        socialSecurity.setAccountSetsId(accountSetsId);
        socialSecurityService.save(socialSecurity);
        return JsonResult.successful();
    }

    @DeleteMapping("/social/delete/{id:\\d+}")
    public JsonResult socialDelete(@PathVariable Long id, Long accountSetsId) {
        socialSecurityService.delete(accountSetsId, id);
        return JsonResult.successful();
    }


    @GetMapping("voucher/template")
    public JsonResult voucherTemplateList(Long accountSetsId) {
        return JsonResult.successful(svts.list(accountSetsId));
    }

    @PostMapping("voucher/template")
    public JsonResult voucherTemplateCreate(@RequestBody SalaryVoucherTemplate salaryVoucherTemplate, Long accountSetsId) {
        salaryVoucherTemplate.setAccountSetsId(accountSetsId);
        return JsonResult.successful(svts.save(salaryVoucherTemplate));
    }

    @DeleteMapping("voucher/template/{templateId:\\d+}")
    public JsonResult voucherTemplateDelete(@PathVariable Long templateId, Long accountSetsId) {
        svts.delete(new PrimaryKey(templateId, accountSetsId));
        return JsonResult.successful();
    }

    @PostMapping("field")
    private JsonResult fieldSave(@RequestBody List<SalaryField> salaryField, Long accountSetsId) {
        salaryFieldService.save(accountSetsId, salaryField);
        return JsonResult.successful();
    }

    @GetMapping("field")
    private JsonResult list(Long accountSetsId) {
        return JsonResult.successful(salaryFieldService.list(accountSetsId, new SalaryFiledService.Query()));
    }

    @DeleteMapping("/field/{id:\\d+}")
    public JsonResult delete(Long accountSetsId, @PathVariable Long id) {
        salaryFieldService.delete(new PrimaryKey(id, accountSetsId));
        return JsonResult.successful();
    }
}

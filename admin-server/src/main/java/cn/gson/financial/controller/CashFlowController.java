package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.CashFlow;
import cn.gson.financial.kernel.model.enums.AccountingCategoryType;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.CashFlowService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;


/**
 * 
 * <p><b>Copyright © 2010-2021开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : (CashFlow)</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023-04-05 15:26:13</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("/cashFlow")
public class CashFlowController {

    private final CashFlowService cashFlowService;

    @GetMapping
    public JsonResult list(Long accountSetsId) {
        return JsonResult.successful(cashFlowService.loadData(accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody CashFlow cashFlow) {
        cashFlow.setCategoryType(AccountingCategoryType.CASH_FLOW);
        cashFlow.setCategoryId((long) AccountingCategoryType.CASH_FLOW.ordinal());
        return JsonResult.successful(cashFlowService.save(cashFlow));
    }

    @DeleteMapping("{accountSetsId}/{cashFlowId:\\d+}")
    public JsonResult delete(@PathVariable Long accountSetsId, @PathVariable Long cashFlowId) {
        cashFlowService.delete(new PrimaryKey(cashFlowId, accountSetsId));
        return JsonResult.successful();
    }
}


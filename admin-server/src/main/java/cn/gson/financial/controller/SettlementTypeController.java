package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.SettlementType;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.SettlementTypeService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年08月08日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("settlement/type")
@RequiredArgsConstructor
public class SettlementTypeController {
    private final SettlementTypeService settlementTypeService;

    @GetMapping("{accountSetsId}")
    public JsonResult list(@PathVariable Long accountSetsId) {
        return JsonResult.successful(settlementTypeService.list(accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody SettlementType settlementType) {
        settlementTypeService.save(settlementType);
        return JsonResult.successful();
    }

    @DeleteMapping("{accountSetsId}/{settlementTypeId:\\d+}")
    public JsonResult delete(@PathVariable Long settlementTypeId, @PathVariable Long accountSetsId) {
        settlementTypeService.delete(new PrimaryKey(settlementTypeId, accountSetsId));
        return JsonResult.successful();
    }
}

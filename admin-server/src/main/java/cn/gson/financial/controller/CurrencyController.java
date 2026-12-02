package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.Currency;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.CurrencyService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2019开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2019年07月30日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("/currency")
@RequiredArgsConstructor
public class CurrencyController {
    private final CurrencyService currencyService;

    @GetMapping("{accountSetsId}")
    public JsonResult list(@PathVariable Long accountSetsId) {
        return JsonResult.successful(currencyService.list(accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody Currency currency) {
        if (currency.getLocalCurrency() == null) {
            currency.setLocalCurrency(false);
        }
        currency = currencyService.save(currency);
        if (currency.getLocalCurrency()) {
            currencyService.updateLocalCurrency(currency);
        }
        return JsonResult.successful();
    }

    @DeleteMapping("{accountSetsId}/{currencyId:\\d+}")
    public JsonResult delete(@PathVariable Long currencyId, @PathVariable Long accountSetsId) {
        currencyService.delete(new PrimaryKey(currencyId, accountSetsId));
        return JsonResult.successful();
    }
}

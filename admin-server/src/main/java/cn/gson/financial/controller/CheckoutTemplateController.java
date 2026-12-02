package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.CheckoutTemplate;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.CheckoutTemplateService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年04月18日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("/checkout/template")
@RequiredArgsConstructor
public class CheckoutTemplateController {
    private final CheckoutTemplateService checkoutTemplateService;

    @GetMapping("{accountSetsId}")
    public JsonResult list(@PathVariable Long accountSetsId) {
        return JsonResult.successful(checkoutTemplateService.list(accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody CheckoutTemplate checkoutTemplate) {
        checkoutTemplate.setIsDefault(true);
        return JsonResult.successful(checkoutTemplateService.save(checkoutTemplate));
    }

    @DeleteMapping("{accountSetsId}/{checkoutTemplateId:\\d+}")
    public JsonResult delete(@PathVariable Long checkoutTemplateId, @PathVariable Long accountSetsId) {
        checkoutTemplateService.delete(new PrimaryKey(checkoutTemplateId, accountSetsId));
        return JsonResult.successful();
    }
}

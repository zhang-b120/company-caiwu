package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.InvoiceBusinessType;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.InvoiceBusinessTypeService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;


/**
 * 
 * <p><b>Copyright © 2010-2021开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : (InvoiceBusinessType)</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022-12-21 15:40:17</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("/invoice/business")
public class InvoiceBusinessTypeController {

    private final InvoiceBusinessTypeService invoiceBusinessTypeService;

    @GetMapping
    public JsonResult list(Long accountSetsId) {
        return JsonResult.successful(invoiceBusinessTypeService.list(null, accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody InvoiceBusinessType invoiceBusinessType) {
        return JsonResult.successful(invoiceBusinessTypeService.save(invoiceBusinessType));
    }

    @DeleteMapping("{accountSetId}/{invoiceBusinessTypeId:\\d+}")
    public JsonResult delete(@PathVariable Long invoiceBusinessTypeId, @PathVariable Long accountSetId) {
        invoiceBusinessTypeService.delete(new PrimaryKey(invoiceBusinessTypeId, accountSetId));
        return JsonResult.successful();
    }
}


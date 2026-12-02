package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.AssetsType;
import cn.gson.financial.kernel.service.AssetsTypeService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2019开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : 固定资产类别管理</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2019年07月30日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("/assets/type")
@RequiredArgsConstructor
public class AssetsTypeController {

    private final AssetsTypeService assetsTypeService;

    @GetMapping
    public JsonResult list(Long accountSetsId) {

        return JsonResult.successful(assetsTypeService.list(accountSetsId));
    }

    @PostMapping
    public JsonResult save(@RequestBody AssetsType entity) {
        assetsTypeService.save(entity);
        return JsonResult.successful(entity);
    }

    @DeleteMapping("{accountSetsId}/{assetsTypeId:\\d+}")
    public JsonResult delete(@PathVariable Long assetsTypeId, @PathVariable Long accountSetsId) {
        assetsTypeService.delete(accountSetsId, assetsTypeId);
        return JsonResult.successful();
    }
}

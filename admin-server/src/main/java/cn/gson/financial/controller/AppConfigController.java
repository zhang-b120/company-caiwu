package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.AppConfig;
import cn.gson.financial.kernel.service.AppConfigService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年07月25日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequestMapping("/config")
@RequiredArgsConstructor
@SaCheckLogin
public class AppConfigController {

    private final AppConfigService appConfigService;

    @GetMapping
    public JsonResult load() {
        return JsonResult.successful(appConfigService.load());
    }

    @PostMapping
    public JsonResult save(@RequestBody AppConfig appConfig) {
        appConfigService.save(appConfig);
        return JsonResult.successful();
    }
}

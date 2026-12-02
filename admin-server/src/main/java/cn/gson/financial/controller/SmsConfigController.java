package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.SmsConfig;
import cn.gson.financial.kernel.service.SmsConfigService;
import cn.gson.financial.kernel.service.SmsService;
import cn.hutool.core.util.RandomUtil;
import cn.hutool.json.JSONUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dromara.sms4j.api.entity.SmsResponse;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <ul style="margin:15px;">
 * <li>Description : 短信配置</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2024年05月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("sms/config")
public class SmsConfigController {

    private final SmsConfigService smsConfigService;

    private final SmsService smsService;

    @GetMapping
    public JsonResult load() {
        return JsonResult.successful(smsConfigService.load());
    }

    /**
     * 发送测试短信
     *
     * @param phone
     * @return
     */
    @GetMapping("test")
    public JsonResult test(String phone) {
        SmsResponse smsResponse = smsService.sendCaptcha(phone, RandomUtil.randomNumbers(4));
        if (smsResponse.isSuccess()) {
            return JsonResult.successful();
        }
        log.error("{}", JSONUtil.toJsonStr(smsResponse.getData()));
        return JsonResult.failure(smsResponse.getData().toString());
    }

    @PostMapping
    public JsonResult save(@RequestBody SmsConfig smsConfig) {
        smsConfigService.save(smsConfig);
        return JsonResult.successful();
    }
}

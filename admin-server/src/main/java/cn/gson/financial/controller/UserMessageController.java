package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.Admin;
import cn.gson.financial.kernel.model.entity.UserMessage;
import cn.gson.financial.kernel.service.UserMessageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@Slf4j
@RestController
@RequiredArgsConstructor
public class UserMessageController {
    private final UserMessageService userMessageService;

    @PostMapping("sms")
    public JsonResult save(@RequestBody UserMessage userMessage) {
        userMessage.setId(null);
        userMessage.setTimestamp(LocalDateTime.now());
        userMessageService.save(userMessage);
        return JsonResult.successful(userMessage);
    }

}

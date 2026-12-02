package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.controller.Page;
import cn.gson.financial.kernel.model.entity.User;
import cn.gson.financial.kernel.service.AccountSetsService;
import cn.gson.financial.kernel.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.codec.digest.DigestUtils;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年10月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequestMapping("/user")
@RequiredArgsConstructor
@SaCheckLogin
public class UserController {

    private final UserService userService;

    private final AccountSetsService accountSetsService;

    @GetMapping
    private JsonResult list(Page page, UserService.UserQuery query) {
        return JsonResult.successful(userService.pageList(page, query));
    }

    @PostMapping
    private JsonResult save(@RequestBody User user) {
        if (this.userService.countByMobile(user.getMobile()) > 0) {
            return JsonResult.failure("此手机号已被注册！");
        }
        user.setNickname(user.getRealName());
        user.setPassword(DigestUtils.sha256Hex(user.getMobile().substring(5)));
        userService.save(user);
        return JsonResult.successful();
    }

    @GetMapping("accountSets/{userId}")
    private JsonResult accountSets(@PathVariable Long userId) {
        return JsonResult.successful(userService.getAccountSetsList(userId));
    }

    @GetMapping("/update/accountSets/effectiveDate/{asId}")
    private JsonResult updateEffectiveDate(@PathVariable Long asId, LocalDate effectiveDate) {
        accountSetsService.updateEffectiveDate(asId, effectiveDate);
        return JsonResult.successful();
    }

    @PostMapping("authAccountSets/{userId}")
    private JsonResult authAccountSets(@PathVariable Long userId, @RequestBody User user) {
        return JsonResult.successful(userService.update(userId, user));
    }
}

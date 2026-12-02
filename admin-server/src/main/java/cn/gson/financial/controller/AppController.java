package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.dev33.satoken.session.SaSession;
import cn.dev33.satoken.stp.StpUtil;
import cn.gson.financial.annotation.SaAdmin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.dto.AdminDto;
import cn.gson.financial.kernel.model.entity.Admin;
import cn.gson.financial.kernel.service.*;
import cn.gson.financial.kernel.tool.IPUtils;
import cn.hutool.core.lang.Assert;
import cn.hutool.crypto.digest.DigestUtil;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import static cn.gson.financial.resolver.SessionUserHandlerMethodArgumentResolver.SESSION_ADMIN;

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
@RequiredArgsConstructor
public class AppController {

    private final AdminService adminService;
    private final AppConfigService appConfigService;
    private final AccountSetsTemplateService accountSetsTemplateService;
    private final UserService userService;
    private final AccountSetsService accountSetsService;

    @GetMapping("/")
    public JsonResult index() {
        return JsonResult.successful();
    }

    @GetMapping("init")
    public JsonResult init() {
        if (StpUtil.isLogin()) {
            AdminDto adminDto = StpUtil.getSession().getModel(SESSION_ADMIN, AdminDto.class);
            return JsonResult.successful()
                    .data("admin", adminDto)
                    .data("webConfig", appConfigService.load());
        }
        return JsonResult.failure().data("webConfig", appConfigService.load());
    }

    @GetMapping("logout")
    @SaCheckLogin
    public JsonResult logout(HttpSession session) {
        StpUtil.logout();
        session.invalidate();
        return JsonResult.successful();
    }

    @GetMapping("statistics")
    @SaCheckLogin
    public JsonResult statistics() {
        return JsonResult.successful()
                .data("activeCount", userService.activeCount())
                .data("regCount", userService.regCount())
                .data("userCount", userService.count())
                .data("expire7Count", accountSetsService.expire7Count())
                .data("accountSetsCount", accountSetsService.count());
    }

    @GetMapping("chart/nums")
    @SaCheckLogin
    public JsonResult chartNums() {
        accountSetsService.chart30NewNum();
        return JsonResult.successful()
                .data("userChart", userService.chart30RegNum())
                .data("astChart", accountSetsService.chart30NewNum());
    }

    @PostMapping("login")
    public JsonResult login(@RequestParam String username, @RequestParam String password, HttpServletRequest request) {
        AdminDto admin = adminService.login(username, password, IPUtils.getIPAddress(request));

        StpUtil.login(admin.getTelephone());

        SaSession session = StpUtil.getSession();

        session.set(SESSION_ADMIN, admin);

        return JsonResult.successful();
    }

    @PostMapping("/update/password")
    @SaCheckLogin
    public JsonResult updatePassword(@SaAdmin AdminDto adminDto, @RequestParam String newPassword, @RequestParam String password, @RequestParam String oldPassword, HttpServletRequest request) {
        Admin admin = adminService.load(adminDto.getId());

        Assert.isTrue(DigestUtil.bcryptCheck(oldPassword, admin.getPassword()), "原密码错误~");
        Assert.isTrue(newPassword.equals(password), "两次密码不一致~");
        Assert.isTrue(password.length() >= 6, "密码长度需大于等于6位~");

        adminService.updatePassword(admin.getId(), password);

        return JsonResult.successful();
    }
}

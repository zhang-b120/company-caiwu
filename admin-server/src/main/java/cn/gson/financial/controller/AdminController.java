package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.Admin;
import cn.gson.financial.kernel.service.AdminService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2022开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.ladder.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年09月23日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequestMapping("/admin")
@RequiredArgsConstructor
@SaCheckLogin
public class AdminController {

    private final AdminService adminService;

    @GetMapping
    public JsonResult list() {
        return JsonResult.successful(adminService.list());
    }

    @PostMapping
    public JsonResult save(@RequestBody Admin admin) {
        admin.setMaster(false);
        admin.setId(null);
        adminService.save(admin);
        return JsonResult.successful();
    }

    @PutMapping
    public JsonResult update(@RequestBody Admin admin) {
        adminService.save(admin);
        return JsonResult.successful();
    }

    @PutMapping("/reset/password/{adminId:\\d+}")
    public JsonResult resetPassword(@PathVariable Long adminId) {
        adminService.resetPassword(adminId);
        return JsonResult.successful();
    }

    @DeleteMapping("{adminId:\\d+}")
    public JsonResult delete(@PathVariable Long adminId) {
        adminService.delete(adminId);
        return JsonResult.successful();
    }

    @PostConstruct
    public void initAdmin() {
        if (!adminService.hasMaster()) {
            adminService.initAdmin();
            log.info("管理员账号已创建，账号：{},密码：{}", "18888888888", "888888");
        }
    }
}

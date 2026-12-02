package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.annotation.SaAdmin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.dto.AdminDto;
import cn.gson.financial.kernel.model.entity.Versions;
import cn.gson.financial.kernel.service.VersionsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * <p>****************************************************************************</p >
 * <p><b>Copyright  2013-2023-09-01 开发公司 All Rights Reserved<b></p >
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023-09-01</li>
 * <li>@author     : 超豪</li>
 * </ul>
 * <p>****************************************************************************</p >
 */
@Slf4j
@RestController
@RequestMapping("/versions")
@RequiredArgsConstructor
@SaCheckLogin
public class VersionsController {
    private final VersionsService versionsService;

    @PostMapping
    private JsonResult save(@SaAdmin AdminDto adminDto, @RequestBody Versions versions) {
        versions.setAdminId(adminDto.getId());
        versionsService.save(versions);
        return JsonResult.successful();
    }


    @PutMapping
    private JsonResult update(@SaAdmin AdminDto adminDto, @RequestBody Versions versions) {
        versions.setAdminId(adminDto.getId());
        versionsService.save(versions);
        return JsonResult.successful();
    }

    @GetMapping("{id:\\d+}")
    private JsonResult load(@PathVariable Long id) {
        return JsonResult.successful(versionsService.load(id));
    }

    @DeleteMapping("{id:\\d+}")
    private JsonResult delete(@PathVariable Long id) {
        versionsService.delete(id);
        return JsonResult.successful();
    }

    @GetMapping
    private JsonResult list() {
        return JsonResult.successful(versionsService.list());
    }

}
package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.dto.RoleDto;
import cn.gson.financial.kernel.model.entity.Permissions;
import cn.gson.financial.kernel.service.PermissionsServices;
import cn.gson.financial.kernel.service.RoleService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年10月13日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("/permissions")
public class PermissionsController {

    private final PermissionsServices permissionsServices;
    private final RoleService roleService;

    /**
     * 权限列表
     *
     * @return
     */
    @GetMapping
    public JsonResult list() {
        return JsonResult.successful(permissionsServices.list());
    }


    /**
     * 新建权限
     *
     * @return
     */
    @PostMapping
    public JsonResult save(@RequestBody Permissions permissions) {
        return JsonResult.successful(permissionsServices.save(permissions));
    }

    /**
     * 更新权限
     *
     * @return
     */
    @PutMapping
    public JsonResult update(@RequestBody Permissions permissions) {
        return JsonResult.successful(permissionsServices.save(permissions));
    }

    /**
     * 删除权限
     *
     * @return
     */
    @DeleteMapping("/{permissionsId}")
    public JsonResult delete(@PathVariable Long permissionsId) {
        permissionsServices.delete(permissionsId);
        return JsonResult.successful();
    }

    /**
     * 角色列表
     *
     * @return
     */
    @GetMapping("role")
    public JsonResult roleList() {
        return JsonResult.successful(roleService.list(0L));
    }


    /**
     * 新建角色
     *
     * @return
     */
    @PostMapping("role")
    public JsonResult saveRole(@RequestBody RoleDto role) {
        role.setAccountSetsId(0L);
        return JsonResult.successful(roleService.save(role));
    }

    /**
     * 更新角色
     *
     * @return
     */
    @PutMapping("role")
    public JsonResult updateRole(@RequestBody RoleDto role) {
        role.setAccountSetsId(0L);
        return JsonResult.successful(roleService.save(role));
    }

    /**
     * 删除角色
     *
     * @return
     */
    @DeleteMapping("/role/{roleId}")
    public JsonResult deleteRole(@PathVariable Long roleId) {
        roleService.deleteAny(0L, roleId);
        return JsonResult.successful();
    }

    /**
     * 初始化角色
     *
     * @return
     */
    @GetMapping("/initRole")
    public JsonResult initRole() {
        roleService.initAllAs();
        return JsonResult.successful();
    }
}

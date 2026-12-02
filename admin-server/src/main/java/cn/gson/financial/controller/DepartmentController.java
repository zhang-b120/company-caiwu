package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.Department;
import cn.gson.financial.kernel.model.enums.AccountingCategoryType;
import cn.gson.financial.kernel.model.hibernate.PrimaryKey;
import cn.gson.financial.kernel.service.DepartmentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;


/**
 * 
 * <p><b>Copyright © 2010-2021开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : (Department)</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023-04-05 15:25:45</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("/department")
public class DepartmentController {

    private final DepartmentService departmentService;

    @GetMapping
    public JsonResult list(Long accountSetsId) {
        return JsonResult.successful(departmentService.loadData(accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody Department department) {
        department.setCategoryType(AccountingCategoryType.DEPARTMENT);
        department.setCategoryId((long) AccountingCategoryType.DEPARTMENT.ordinal());
        return JsonResult.successful(departmentService.save(department));
    }

    @DeleteMapping("{accountSetsId}/{departmentId:\\d+}")
    public JsonResult delete(@PathVariable Long accountSetsId, @PathVariable Long departmentId) {
        departmentService.delete(new PrimaryKey(departmentId, accountSetsId));
        return JsonResult.successful();
    }
}


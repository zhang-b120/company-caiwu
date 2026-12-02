package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.VoucherWord;
import cn.gson.financial.kernel.service.VoucherWordService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 
 * <p><b>Copyright © 2010-2021开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : 凭证字(VoucherWord)</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022-10-19 14:49:38</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("/voucher-word")
public class VoucherWordController {

    private final VoucherWordService voucherWordService;

    @GetMapping
    public JsonResult list(Long accountSetsId) {
        return JsonResult.successful(voucherWordService.list(accountSetsId));
    }

    @PostMapping
    public JsonResult create(@RequestBody VoucherWord voucherWord) {
        VoucherWord word = voucherWordService.save(voucherWord);
        voucherWordService.updateDefault(word);
        return JsonResult.successful();
    }

    @DeleteMapping("{accountSetsId:\\d+}/{voucherWordId:\\d+}")
    public JsonResult delete(@PathVariable Long voucherWordId, @PathVariable Long accountSetsId) {
        voucherWordService.remove(voucherWordId, accountSetsId);
        return JsonResult.successful();
    }
}


package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.controller.Page;
import cn.gson.financial.kernel.model.dto.RenewalCodeDownloadDto;
import cn.gson.financial.kernel.service.RenewalCodeService;
import cn.hutool.poi.excel.ExcelUtil;
import cn.hutool.poi.excel.ExcelWriter;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.List;


/**
 * 
 * <p><b>Copyright © 2010-2021开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : (RenewalCode)</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022-12-05 20:01:07</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequiredArgsConstructor
@RequestMapping("/renewalCode")
public class RenewalCodeController {

    private final RenewalCodeService renewalCodeService;

    @GetMapping
    public JsonResult list(Page page, RenewalCodeService.RenewalCodeQuery query) {
        return JsonResult.successful(renewalCodeService.list(page, query));
    }

    @GetMapping("download")
    public void download(RenewalCodeService.RenewalCodeQuery query, HttpServletResponse response) throws IOException {
        List<RenewalCodeDownloadDto> renewalCodes = renewalCodeService.list(query);
        ExcelWriter writer = ExcelUtil.getWriter(true);
        writer.write(renewalCodes);

        response.setContentType(ExcelUtil.XLSX_CONTENT_TYPE);
        ExcelWriter flush = writer.flush(response.getOutputStream());
        flush.close();
    }

    @DeleteMapping("{renewalCodeId:\\d+}")
    public JsonResult delete(@PathVariable Long renewalCodeId) {
        renewalCodeService.delete(renewalCodeId);
        return JsonResult.successful();
    }

    @GetMapping("generate")
    public JsonResult generate(String type, String channel, Integer num, Integer month) {
        renewalCodeService.generate(type, num, month, channel);
        return JsonResult.successful();
    }
}


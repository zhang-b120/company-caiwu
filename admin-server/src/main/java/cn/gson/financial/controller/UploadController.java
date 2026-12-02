package cn.gson.financial.controller;

import cn.gson.financial.kernel.config.AppConfig;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.hutool.core.io.FileUtil;
import cn.hutool.core.io.file.FileNameUtil;
import cn.hutool.core.lang.Assert;
import cn.hutool.core.lang.UUID;
import cn.hutool.core.util.StrUtil;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;

/**
 * 
 * <p><b>Copyright © 2010-2020开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : share</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022/3/23 11:24</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@Controller
@RequestMapping
@RequiredArgsConstructor
public class UploadController {

    private final AppConfig appConfig;

    @PostMapping("/upload/{type}")
    @ResponseBody
    public JsonResult uploadPhoto(@RequestParam("file") MultipartFile file, @RequestParam(value = "name", required = false) String name, @PathVariable String type) {
        try {
            File photoDir = new File(appConfig.getUploadRoot("assets"), type);
            if (!photoDir.exists()) {
                Assert.isTrue(photoDir.mkdirs(), "附件目录创建失败~");
            }
            if (StrUtil.isEmpty(name)) {
                name = UUID.fastUUID() + "." + FileNameUtil.getSuffix(file.getOriginalFilename());
            }
            file.transferTo(new File(photoDir, name));
            return JsonResult.successful()
                    .data("filename", file.getOriginalFilename())
                    .data("path", "/assets/" + type + "/" + name);
        } catch (IOException e) {
            log.error("上传图片失败,请检查配置路径~", e);
            return JsonResult.failure(e.getMessage());
        }
    }

    @GetMapping("/assets/**")
    public ResponseEntity<byte[]> attachment(HttpServletRequest request, String name) {
        try {
            File file = new File(appConfig.getUploadRoot(), request.getServletPath());
            HttpHeaders headers = new HttpHeaders();
            headers.add("Cache-Control", "max-age=2592000");
            if (file.exists()) {
                ResponseEntity.BodyBuilder bodyBuilder = ResponseEntity.ok();
                String fileName = URLEncoder.encode(StrUtil.emptyToDefault(name, FileNameUtil.getName(file)), StandardCharsets.UTF_8);
                String mimeType = Files.probeContentType(file.toPath());
                if (mimeType != null) {
                    try {
                        MediaType mediaType = MediaType.parseMediaType(mimeType);
                        switch (mediaType.toString()) {
                            case MediaType.IMAGE_JPEG_VALUE, MediaType.IMAGE_PNG_VALUE, MediaType.IMAGE_GIF_VALUE, MediaType.APPLICATION_PDF_VALUE -> bodyBuilder.contentType(mediaType);
                            default -> headers.setContentDispositionFormData("attachment", fileName);
                        }
                    } catch (Exception e) {
                        headers.setContentDispositionFormData("attachment", fileName);
                    }
                } else {
                    headers.setContentDisposition(ContentDisposition.attachment().filename(fileName).build());
                }

                return bodyBuilder
                        .headers(headers)
                        .contentLength(file.length())
                        .body(FileUtil.readBytes(file));
            }
        } catch (Exception e) {
            log.error("文件读取失败~", e);
        }
        return ResponseEntity.notFound().build();
    }
}

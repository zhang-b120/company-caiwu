package cn.gson.financial.resolver;

import cn.dev33.satoken.session.SaSession;
import cn.dev33.satoken.stp.StpUtil;
import cn.gson.financial.annotation.SaAdmin;
import cn.gson.financial.annotation.SaAdminId;
import cn.gson.financial.kernel.config.SessionHandlerMethodArgumentResolver;
import cn.gson.financial.kernel.model.dto.AdminDto;
import org.springframework.core.MethodParameter;
import org.springframework.stereotype.Component;
import org.springframework.web.bind.support.WebDataBinderFactory;
import org.springframework.web.context.request.NativeWebRequest;
import org.springframework.web.method.support.ModelAndViewContainer;

/**
 * 
 * <p><b>Copyright © 2010-2018开发公司All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.flyemu.resolver</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2022年3月09日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Component
public class SessionUserHandlerMethodArgumentResolver implements SessionHandlerMethodArgumentResolver {
    public final static String SESSION_ADMIN = "financial_admin";

    @Override
    public boolean supportsParameter(MethodParameter parameter) {
        return ((parameter.getParameterType().isAssignableFrom(AdminDto.class)) && parameter.hasParameterAnnotation(SaAdmin.class))
                || ((parameter.getParameterType().isAssignableFrom(Long.class)) && parameter.hasParameterAnnotation(SaAdminId.class));
    }


    @Override
    public Object resolveArgument(MethodParameter parameter, ModelAndViewContainer mavContainer, NativeWebRequest webRequest, WebDataBinderFactory binderFactory) {
        SaSession session = StpUtil.getSession(false);

        AdminDto adminDto = session.getModel(SESSION_ADMIN, AdminDto.class);

        if (parameter.hasParameterAnnotation(SaAdmin.class)) {
            return adminDto;
        }

        if (parameter.hasParameterAnnotation(SaAdminId.class)) {
            return adminDto.getId();
        }

        return null;
    }
}

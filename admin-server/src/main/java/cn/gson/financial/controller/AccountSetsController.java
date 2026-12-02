package cn.gson.financial.controller;

import cn.dev33.satoken.annotation.SaCheckLogin;
import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.controller.Page;
import cn.gson.financial.kernel.controller.PageResults;
import cn.gson.financial.kernel.model.dto.AccountSetsDto;
import cn.gson.financial.kernel.model.entity.QAccountSets;
import cn.gson.financial.kernel.model.entity.QUser;
import cn.gson.financial.kernel.model.entity.QVoucher;
import cn.gson.financial.kernel.model.hibernate.BlazeJPAQueryFactory;
import cn.hutool.core.bean.BeanUtil;
import cn.hutool.core.util.NumberUtil;
import cn.hutool.core.util.StrUtil;
import com.blazebit.persistence.PagedList;
import com.blazebit.persistence.querydsl.BlazeJPAQuery;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import jakarta.annotation.Resource;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Lazy;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年09月22日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@Slf4j
@RestController
@RequestMapping("/as")
@RequiredArgsConstructor
@SaCheckLogin
public class AccountSetsController {

    private final QAccountSets qAccountSets = QAccountSets.accountSets;
    private final QUser qUser = QUser.user;
    private final QVoucher qVoucher = QVoucher.voucher;

    @Resource
    @Lazy
    protected BlazeJPAQueryFactory bqf;

    @GetMapping
    public JsonResult list(Page page, String filterVal) {
        BooleanBuilder builder = new BooleanBuilder();

        if (StrUtil.isNotEmpty(filterVal)) {
            builder.and(qAccountSets.companyName.contains(filterVal)
                    .or(qUser.mobile.eq(filterVal)));
            if (NumberUtil.isNumber(filterVal)) {
                builder.or(qAccountSets.id.eq(NumberUtil.parseLong(filterVal)));
            }
        }

        BlazeJPAQuery<Long> voucherCount = bqf.selectFrom(qVoucher)
                .select(qVoucher.count())
                .where(qVoucher.accountSetsId.eq(qAccountSets.id));

        PagedList<Tuple> accountSets = bqf.selectFrom(qAccountSets)
                .select(qAccountSets, qUser.realName.coalesce(qUser.nickname), qUser.mobile, voucherCount)
                .leftJoin(qUser).on(qAccountSets.creatorId.eq(qUser.id))
                .where(builder)
                .orderBy(qAccountSets.createDate.desc(), qAccountSets.id.desc())
                .fetchPage(page.getOffset(), page.getOffsetEnd());

        return JsonResult.successful(new PageResults(accountSets.stream().map(tuple -> {
            AccountSetsDto as = BeanUtil.toBean(tuple.get(qAccountSets), AccountSetsDto.class);
            as.setCreatorName(tuple.get(qUser.realName.coalesce(qUser.nickname)));
            as.setCreatorMobile(tuple.get(qUser.mobile));
            as.setVoucherCount(tuple.get(voucherCount));
            return as;
        }).toList(), page, accountSets.getTotalSize()));
    }

}

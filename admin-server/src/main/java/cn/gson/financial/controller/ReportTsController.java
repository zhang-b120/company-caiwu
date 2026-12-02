package cn.gson.financial.controller;

import cn.gson.financial.kernel.controller.JsonResult;
import cn.gson.financial.kernel.model.entity.QSubject;
import cn.gson.financial.kernel.model.entity.ReportItems;
import cn.gson.financial.kernel.model.entity.ReportItemsFormula;
import cn.gson.financial.kernel.model.enums.AccessRules;
import cn.gson.financial.kernel.model.enums.FormulaSource;
import cn.gson.financial.kernel.model.hibernate.BlazeJPAQueryFactory;
import cn.gson.financial.kernel.service.ReportService;
import cn.hutool.core.collection.CollUtil;
import cn.hutool.core.io.resource.ResourceUtil;
import cn.hutool.core.lang.tree.Tree;
import cn.hutool.core.lang.tree.TreeNodeConfig;
import cn.hutool.core.lang.tree.TreeUtil;
import cn.hutool.core.util.StrUtil;
import com.alibaba.fastjson.JSON;
import jakarta.annotation.Resource;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Lazy;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 
 * <p><b>Copyright © 2010-2023 开发公司 All Rights Reserved<b></p>
 * <ul style="margin:15px;">
 * <li>Description : cn.gson.financial.controller</li>
 * <li>Version     : 1.0</li>
 * <li>Creation    : 2023年04月16日</li>
 * <li>@author     : 开发者</li>
 * </ul>
 * 
 */
@RestController
@RequestMapping("rts")
@RequiredArgsConstructor
public class ReportTsController {

    @Resource
    @Lazy
    protected BlazeJPAQueryFactory bqf;

    private QSubject qSubject = QSubject.subject;

    private final ReportService reportService;

    @GetMapping("zcfz")
    public JsonResult zcfz() {
        Map<String, Long> subjectMap = new HashMap<>();
        bqf.selectFrom(qSubject)
                .select(qSubject.id, qSubject.name)
                .where(qSubject.accountSetsId.eq(432597845602734082L))
                .fetch().forEach(tuple -> {
                    subjectMap.put(tuple.get(qSubject.name), tuple.get(qSubject.id));
                });
        List<Zcfz> zcfzList = JSON.parseArray(ResourceUtil.readStr("zcfz.json", StandardCharsets.UTF_8), Zcfz.class);
        TreeNodeConfig.DEFAULT_CONFIG.setIdKey("LineID").setParentIdKey("ParentID");
        List<Tree<Integer>> asset = TreeUtil.build(zcfzList, 0, TreeNodeConfig.DEFAULT_CONFIG, (object, treeNode) -> {
            treeNode.setId(object.LineID);
            treeNode.setParentId(object.ParentID);
            treeNode.setName(StrUtil.trim(object.AssetProName));
            treeNode.setWeight(object.getAssetNumber());
            if (StrUtil.isNotEmpty(object.getAssetNote()) && object.getAssetNote().split("\\|").length > 0) {
                treeNode.putExtra("ext", Arrays.stream(object.getAssetNote().split("\\|")[0]
                        .replace("+", "+p")
                        .replace("-", "-s")
                        .split("[+-]")).map(it -> {

                    String a = StrUtil.subBefore(it, "(", false);
                    String b = StrUtil.subBetween(it, "(", "，");
                    ReportItemsFormula formula = new ReportItemsFormula();
                    formula.setCalculation("+");
                    if (StrUtil.isNotEmpty(b)) {
                        formula.setAccessRules(AccessRules.valueOf(b.replace("期末", "")));
                    }

                    if (StrUtil.startWith(a, "p")
                            || StrUtil.startWith(a, "s")) {
                        String s = a.substring(0, 1);
                        formula.setCalculation("p".equals(s) ? "+" : "-");
                        String substring = a.substring(1);
                        Long id = subjectMap.get(substring);
                        if (id != null) {
                            formula.setFromTag(String.valueOf(id));
                            formula.setSource(FormulaSource.SUBJECTS);
                        } else {
                            formula.setFromTag(substring);
                        }
                    } else {
                        Long id = subjectMap.get(a);
                        if (id != null) {
                            formula.setFromTag(String.valueOf(id));
                            formula.setSource(FormulaSource.SUBJECTS);
                        } else {
                            formula.setFromTag(a);
                        }
                    }
                    return formula;
                }).collect(Collectors.toList()));
            }
        });
        List<Tree<Integer>> debts = TreeUtil.build(zcfzList, 0, TreeNodeConfig.DEFAULT_CONFIG, (object, treeNode) -> {
            treeNode.setId(object.LineID);
            treeNode.setParentId(object.ParentID);
            treeNode.setName(StrUtil.trim(object.DebtsProName));
            treeNode.setWeight(object.getDebtsNumber());
            if (StrUtil.isNotEmpty(object.getDebtsNote()) && object.getDebtsNote().split("\\|").length > 0) {
                treeNode.putExtra("ext", Arrays.stream(object.getDebtsNote().split("\\|")[0]
                        .replace("+", "+p")
                        .replace("-", "-s")
                        .split("[+-]")).map(it -> {

                    String a = StrUtil.subBefore(it, "(", false);
                    String b = StrUtil.subBetween(it, "(", "，");
                    ReportItemsFormula formula = new ReportItemsFormula();
                    formula.setCalculation("+");
                    if (StrUtil.isNotEmpty(b)) {
                        formula.setAccessRules(AccessRules.valueOf(b.replace("期末", "")));
                    }

                    if (StrUtil.startWith(a, "p")
                            || StrUtil.startWith(a, "s")) {
                        String s = a.substring(0, 1);
                        formula.setCalculation("p".equals(s) ? "+" : "-");
                        String substring = a.substring(1);
                        Long id = subjectMap.get(substring);
                        if (id != null) {
                            formula.setFromTag(String.valueOf(id));
                            formula.setSource(FormulaSource.SUBJECTS);
                        } else {
                            formula.setFromTag(substring);
                        }
                    } else {
                        Long id = subjectMap.get(a);
                        if (id != null) {
                            formula.setFromTag(String.valueOf(id));
                            formula.setSource(FormulaSource.SUBJECTS);
                        } else {
                            formula.setFromTag(a);
                        }
                    }
                    return formula;
                }).collect(Collectors.toList()));
            }
        });
        createNode(asset, 438138099860951041L);
        createNode(debts, 438138184355205122L);
        return JsonResult.successful()
                .data("asset", asset)
                .data("debts", debts);
    }


    @GetMapping("lr")
    public JsonResult lr() {
        Map<String, Long> subjectMap = new HashMap<>();
        bqf.selectFrom(qSubject)
                .select(qSubject.id, qSubject.name)
                .where(qSubject.accountSetsId.eq(432597845602734082L))
                .fetch().forEach(tuple -> {
                    subjectMap.put(tuple.get(qSubject.name), tuple.get(qSubject.id));
                });
        List<Lr> zcfzList = JSON.parseArray(ResourceUtil.readStr("lr.json", StandardCharsets.UTF_8), Lr.class);
        List<ReportItems> items = zcfzList.stream().map(lr -> {
            ReportItems reportItems = new ReportItems();
            reportItems.setTemplateId(438136434176999426L);
            reportItems.setTitle(lr.ProName.trim());
            reportItems.setIsBolder(false);
            reportItems.setIsFolding(false);
            reportItems.setIsClassified(false);
            reportItems.setPos(lr.getLineNumber());
            reportItems.setAccountSetsId(432597845602734082L);
            ReportItems loaded = reportService.loadByName(reportItems);
            if (loaded != null) {
                reportItems = loaded;
            }
            if (StrUtil.isNotEmpty(lr.getNote())) {
                List<ReportItemsFormula> formulas = Arrays.stream(lr.getNote().split("\\|")[0]
                        .replace("+", "+p")
                        .replace("-", "-s")
                        .split("[+-]")).map(it -> {
                    String a = StrUtil.subBefore(it, "(", false);
                    String b = StrUtil.subBetween(it, "(", "，");
                    ReportItemsFormula formula = new ReportItemsFormula();
                    formula.setCalculation("+");
                    if (StrUtil.isNotEmpty(b)) {
                        formula.setAccessRules(AccessRules.valueOf(b.replace("期末", "")));
                    }

                    if (StrUtil.startWith(a, "p")
                            || StrUtil.startWith(a, "s")) {
                        String s = a.substring(0, 1);
                        formula.setCalculation("p".equals(s) ? "+" : "-");
                        String substring = a.substring(1);
                        Long id = subjectMap.get(substring);
                        if (id != null) {
                            formula.setFromTag(String.valueOf(id));
                            formula.setSource(FormulaSource.SUBJECTS);
                        } else {
                            formula.setFromTag(substring);
                        }
                    } else {
                        Long id = subjectMap.get(a);
                        if (id != null) {
                            formula.setFromTag(String.valueOf(id));
                            formula.setSource(FormulaSource.SUBJECTS);
                        } else {
                            formula.setFromTag(a);
                        }
                    }
                    return formula;
                }).filter(Objects::nonNull).collect(Collectors.toList());
                reportItems.setFormulas(formulas);
            }
            reportService.saveItems(reportItems);
            return reportItems;
        }).collect(Collectors.toList());

        return JsonResult.successful(items);
    }

    public void createNode(List<Tree<Integer>> nodes, Long parentId) {
        nodes.forEach(node -> {
            ReportItems reportItems = new ReportItems();
            reportItems.setTemplateId(438136317982195713L);
            reportItems.setTitle(node.getName().toString());
            reportItems.setParentId(parentId);
            reportItems.setIsBolder(false);
            reportItems.setIsFolding(false);
            reportItems.setIsClassified(false);
            reportItems.setPos((Integer) node.getWeight());
            reportItems.setAccountSetsId(432597845602734082L);
            List<ReportItemsFormula> formulas = (List<ReportItemsFormula>) node.get("ext");
            if (CollUtil.isNotEmpty(formulas)) {
                reportItems.setFormulas(formulas);
            }
            ReportItems entity = reportService.saveItems(reportItems);

            if (CollUtil.isNotEmpty(node.getChildren())) {
                createNode(node.getChildren(), entity.getId());
            }
        });
    }

    @Data
    public static class Zcfz {
        private int StatementID;
        private int LineID;
        private int AssertLineType;
        private int PID;
        private int Expand;
        private int Fold;
        private int SortLineID;
        private String AssetProName;
        private int AssetNumber;
        private String AssetTotal;
        private String AssertInital;
        private String AssetNote;
        private int ParentID;
        private int DebtsLineID;
        private int DebitsLineType;
        private String DebtsProName;
        private int DebtsNumber;
        private String DebtsTotal;
        private String DebtsInital;
        private String DebtsNote;
        private String DebtsParentId;
        private List<Zcfz> children;
    }

    @Data
    public static class Lr {
        private int ASID;
        private int StatementId;
        private String ProName;
        private int Expand;
        private int Fold;
        private int LineNumber;
        private int MonthTotal;
        private int YearTotal;
        private int LineID;
        private int lineType;
        private String Note;
    }
}

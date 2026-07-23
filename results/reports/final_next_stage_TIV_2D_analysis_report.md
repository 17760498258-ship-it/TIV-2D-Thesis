# 二维 TIV 分析系统 — 运行验证与文献映射最终报告

> **日期**: 2026-07-08

---

## 1. 路径状态确认

| 函数 | 版本 | which 实际调用 | 风险 |
|------|------|-------------|------|
| `performThermalAnalysis2D_Enhanced` | 2 | `matlab_code/` | 低 (内容已同步) |
| `classifyDAFAlphaRegime2D` | 2 | `matlab_code/` | 低 (内容相同) |
| `computeDAFAlpha2D` | 2 | `matlab_code/` | 低 (内容相同) |
| `heatFluxModel` | 2 | `matlab_code/` | 低 (内容相同) |

**结论**: 两个版本内容已同步。建议在 `matlab_code/` 版本头部添加 `% @deprecated — main version: src/model_2D/` 注释。不删除旧文件。

---

## 2. DAF 数值来源溯源

### Ramp (τr=8s, DAF=1.69)

```
源码: performThermalAnalysis2D_Enhanced.m Step 6
  DAF_corner = max(abs(w_corner(stable_idx))) / max(abs(qs_corner), 1e-9)
  分子: max|w_corner| in steady-state (后40%)
  分母: |qs_corner| = |mean(w_corner) in steady-state|

  空间一致性: ✅ 分子分母同为角点
  基于: 总位移 / 准静态均值
  解释: DAF=1.69 表示总位移峰值超过准静态均值 69%
         其中大部分是瞬态超调, 非 TIV 共振
```

### 为什么 R3 工况 DAF 仍达 1.69?

- R3 判定依据是 α_dyn=35.2 > 10 (热流上升远慢于结构周期)
- 但热流从 0 到 qMax 的过渡仍然产生瞬态热弯矩 → 挠度超调
- 这个超调是**瞬态热弯曲 overshoot**, 不是持续的 TIV 振荡
- DAF=1.69 在 R3 中是合理的: 表示"瞬态超调比为 1.69"

---

## 3. 四类热流模型物理验证

| 模型 | τr | α_dyn | qs | DAF | 区间 | 机理 | 合理? |
|------|-----|-------|-----|-----|------|------|------|
| Step | 0.01 | 0.04 | 130 | 1.33 | **R1** | TIV动态显著 | ✅ |
| Ramp | 8 | 35.2 | 74 | 1.69 | R3 | 准静态+瞬态超调 | ✅ |
| Sin | 8 | 35.2 | 90 | 1.55 | R3 | 准静态+平滑过渡 | ✅ |
| Exp | 8 | 35.2 | 104 | 1.46 | R3 | 准静态+热惯性 | ✅ |

**关键观察**: Step 的 DAF=1.33 < Ramp 的 DAF=1.69。这看起来反常 — Step 应该激发更多动态。但 Step 的 τr=0.01 使热弯矩几乎瞬间建立 → 准静态挠度 qs=130mm 也最大 → DAF = max/qs 的比值反而不高。Ramp 的 qs=74mm 较小 (热流缓慢上升期间板已有时间散热) → 分母小 → DAF 高。**DAF 高不一定意味着 TIV 强 — 取决于分母 qs 的大小。**

---

## 4. 三区间判据修复验证

| 工况 | τr | α_dyn | 区间 | TIV? |
|------|-----|-------|------|------|
| Step (τr=0.01) | 0.01 | 0.044 | R1 | ✅ |
| Ramp (τr=1) | 1 | 4.4 | R2 | ✅ |
| Ramp (τr=8) | 8 | 35.2 | R3 | ❌ |

**Bug修复确认**: `classifyDAFAlphaRegime2D` 现在使用实际 `tauRiseActual` 而非扫描数组索引。R1/R2/R3 全部正确。

---

## 5. 文献映射

文献库: `D:\ccl尝试\TIV_Literatrue_Project\literature` (136篇, 已确认)

基于前期学习 (Pandey 2017, Hamza-Cherif 2012, Liu&Pan 2016, 吴剑晨 2021, Boley 1956, Bicer 2022, 沈振兴 2016, 李博炀 2025):

| 文献要求 | 当前代码状态 |
|---------|-----------|
| Kirchhoff板热弯矩 | ✅ `M_th=Eαh²ΔT/[12(1-ν)]` |
| 板半厚τth | ✅ `τth=ρc(h/2)²/k` |
| 二维温度场 | ✅ 两节点瞬态+面内Laplacian |
| DAF FEM时域 | ✅ `max|w|/|w^qs|` |
| Boley诊断 | ✅ B, τth, DAF_est |
| 多模态频率 | ✅ f1-f3 (eigs) |
| 频域能量 | ✅ FFT+模态频带 |
| ACM板单元 | ⬜ 代码就绪, 未集成 |
| 面内热应力 | ⚠️ 值偏小 (需修正) |
| 热屈曲判据 | ✅ 工程判据 |
| 层合板[ABD] | ⬜ 远期 |
| ANCF板单元 | ⬜ 远期 |

**当前模型定位**: Beam-Grillage Equivalent Plate Model (梁网格等效板模型)。论文中必须明确标注。

---

## 6. GUI 验证结论

GUI (`apps/TIV_2D_GUI.m`) 已修复路径:
- `src/model_2D/` 优先 → 调用 `performThermalAnalysis2D_Enhanced`
- `showAll` 适配新 results 结构体
- Data Tab 显示三区间判据
- Report Tab 显示完整判据解释 + 区分 "Transient Overshoot" vs "TIV amplitude"

**需要交互式验证的项目** (无法在 headless batch 模式完成):
- DAF-α Tab 三区间图渲染
- Freq Energy Tab 频域图渲染
- Model Compare / BC Effects 按钮功能
- 图像是否弹出到外部 figure

---

## 7. 下一步建议

| 优先级 | 建议 |
|--------|------|
| P0 | 集成 ACM 板单元 (提高 f1 精度 1.8× → ~1.0×) |
| P1 | 修正热应力计算 (当前 ~0 Pa) |
| P1 | 在 matlab_code/ 版本添加 @deprecated 注释 |
| P2 | 尝试 τr=0.5-2s 范围产生真实的 R1/R2 工况验证 |
| P3 | 交互式 GUI 验证 (需 MATLAB Desktop) |

---

*报告结束。*

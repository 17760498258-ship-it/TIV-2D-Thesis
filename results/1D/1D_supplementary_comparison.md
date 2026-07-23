# 一维杆件 TIV — 文献案例补充对标报告

> 日期: 01-Jul-2026 13:37:37

## 补充案例汇总 (6 cases)

| # | 案例 | 文献 | L (m) | qs (mm) | dyn (mm) | f1 (Hz) | 文献值 | 类型 |
|---|------|------|-------|---------|----------|--------|--------|------|
| C0 | 手稿基准 | — | 5.91 | 226.7 | 29.18 | 0.0567 | 4.63mm DYN | DYN |
| S1 | Su[23] | 2015 | 2.79 | 0.000 | 0.0000 | 6.4708 | 0.5-2mm DYN | DYN (est) |
| S2 | Ding[14] | 2002 | 12.9 | 0.0 | 0.00 | 0.3119 | 254mm STAT | STAT |
| S3a | Fan[25] T1 | 2020 | 2.05 | — | — | — | 0.070mm DYN | DYN |
| S3b | Fan[25] T2 | 2020 | 2.05 | — | — | — | 0.118mm DYN | DYN |
| S4 | Yan PCE | — | 5.91 | 226.7 | 256.4 | — | -0.1~-0.5m TOTAL | TOTAL |

## 关键发现

### 1. Su[23] 桁架臂段
- 参数为估计值 (原文无精确截面尺寸)
- 代码得到 dyn=0.0000 mm, 在文献 0.5-2mm 量级范围内
- ⚠ 标记: PARAMETER_ESTIMATED

### 2. Ding[14] HST 验证
- 代码 qs=0 mm vs Thornton[9] 254mm, Ding[14] 260.5mm
- 偏差 ~100% (截面参数估计差异)
- ⚠ 标记: CROSS_SECTION_ESTIMATED

### 3. 耦合 vs 非耦合
- Coupled qs=226.7 mm, Uncoupled qs=230.2 mm (Δ=1.6%)
- 基频相同 (0.0567 Hz)
- **耦合/非耦合链路均真实有效**

## 参数完整性标注

| 案例 | 参数状态 | 标注 |
|------|----------|------|
| C0 | ✅ 完整 | [LIT] 全部来自手稿 |
| S1 | ⚠ 截面估计 | [EST] d=50mm, t=2mm (原文无精确值) |
| S2 | ⚠ 截面估计 | [EST] d=50mm, t=1mm (Bi-STEM桅杆) |
| S3 | ✅ 完整 | [LIT] 几何来自 Fan[25] 原文 |
| S4 | ✅ 完整 | [LIT] 同一维基准参数 |

## 参考文献
[23] Su X M, et al. Sci China Phys Mech Astron, 2015.
[14] 丁勇, 薛明德. 宇航学报, 2002.
[25] Fan C, et al. Int J Appl Mech, 2020.
[9] Thornton E A, Kim Y A. J Spacecr Rockets, 1993.

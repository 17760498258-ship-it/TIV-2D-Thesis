# 一维杆件结构热致振动 — 文献案例对标报告

> 日期: 01-Jul-2026 11:43:48 | 代码: performThermalAnalysis_Enhanced

## 案例汇总

| 案例 | 文献 | L (m) | 截面 (mm) | 文献 DYN | 代码 qs | 代码 dyn | 代码 f1 |
|------|------|-------|-----------|----------|---------|----------|--------|
| A | 手稿基准 | 5.91 | d=21.84, t=0.235 | 4.63 mm | 223.9 mm | 31.2918 mm | 0.0567 Hz |
| B | Fan[25] | 2.05 | d=15, t=0.15 | 0.07-0.12 mm | 43.865 mm | 0.3308 mm | 2.7407 Hz |
| C | Bi[28] | 0.3 | d=8, t=0.5 | 9-25 μm | 0.0212 mm | 0.011296 mm | 89.5448 Hz |

## 详细对标

### Case A: 手稿基准
- 结构: 5.91m 不锈钢薄壁管 (d=21.84mm, t=0.235mm)
- 代码: qs=223.9 mm, dyn=31.2918 mm, f1=0.0567 Hz
- 文献: 本文试件 3.5m 卷筒伸杆 DYN=4.63 mm

### Case B: Fan et al. [25]
- 代码 dyn=0.3308 mm | 文献 DYN=0.070-0.118 mm
- 偏差分析: 代码使用理想阶跃热流, 实验使用移动挡板法(渐变)

### Case C: Bi et al. [28]
- 代码 dyn=0.011296 mm (11.3 μm) | 文献 DYN=9-25 μm
- 小尺度结构热弯矩极小, dyn≈0 与文献趋势一致

## 响应量类型说明
- DYN: 动态振动幅值 (扣除准静态分量)
- STAT: 稳态热挠度 (准静态变形)
- TOTAL: 总位移 (含准静态+动态+刚体运动)
- SYS: 系统级指标 (姿态角/力矩/面形RMS)

## 参考文献
[9] Thornton E A, Kim Y A. J Spacecr Rockets, 1993.
[25] Fan C, Bi Y Q, et al. Int J Appl Mech, 2020.
[28] Bi Y, Gao W, et al. J Phys Conf Ser, 2024.
[23] Su X M, et al. Sci China Phys Mech Astron, 2015.

# 二维热致振动分析系统 — 函数索引

> 整理日期: 2026-07-08

## src/model_2D/ — 二维后端核心 (14个文件)

| 函数 | 作用 | 被GUI调用? | 核心? |
|------|------|----------|------|
| `performThermalAnalysis2D_Enhanced` | 二维后端总入口 (14步骤) | ✅ runCB | ⭐ |
| `plate_solver_2D_robust` | 核心求解器 (温度+结构+后处理) | ✅ 被后端调用 | ⭐ |
| `plate_params` | 二维板参数模块 (几何+材料+热学+网格+BC) | ✅ | ⭐ |
| `heatFluxModel` | 四类热流 q(t) (step/ramp/sin/exp) | ✅ | ⭐ |
| `heatFluxModel2D` | 二维空间热流 q(x,y,t) | ⬜ 待集成 | ⭐ |
| `computeDAFAlpha2D` | DAF-α FEM时域提取 | ✅ dafCB | ⭐ |
| `computeFrequencyEnergy2D` | 频域能量分析 | ✅ freqEnergyCB | ⭐ |
| `computeThermalStress2D` | 面内热应力 (Kirchhoff板) | ✅ 被后端调用 | ⭐ |
| `evaluateThermalBuckling2D` | 热屈曲风险评价 | ✅ 被后端调用 | ⭐ |
| `classifyHeatFluxOrbitSuitability` | 四类热流轨道适用性 | ⬜ 待集成 | |
| `plate_export` | 结果导出 (PNG+TIF+CSV) | ✅ expCB | |
| `plate_analysis_modules` | 高级分析 (角度+重力+DAF) | ⬜ | |
| `assemble_plate_stiffness_mass` | ACM板单元K/M组装 | ⬜ 待集成 | |
| `plate_static_demo` | 梁网格法静态验证 | 否 | |

## src/common/ — 公共模块

| 函数 | 作用 |
|------|------|
| `daf_f_spectral` | 频谱衰减因子 f(α) |
| `daf_alpha_improved_v20` | DAF-α工程准则 (一维) |
| `compute_heat_flux_profile` | 热流时间历程 |
| `material_database` | 材料属性数据库 |
| `orbit_presets` | 轨道预设参数 |
| `compute_theoretical_f1` | Euler-Bernoulli梁理论频率 |
| `gravity_correction_factor` | 重力修正因子 |
| `compute_effective_boley_analytical` | 有效Boley数 |

## apps/ — GUI前端

| 文件 | 作用 |
|------|------|
| `TIV_2D_GUI.m` | 二维板TIV分析GUI主程序 (15 Tabs) |

## legacy/ — 归档旧版本

| 目录 | 内容 |
|------|------|
| `old_plate/` | plate_solver_2D (v1.0), plate_heat_flux (旧版) |
| `duplicate_files/` | src/model_2D/ 中与 matlab_code/plate/ 重复的文件 |

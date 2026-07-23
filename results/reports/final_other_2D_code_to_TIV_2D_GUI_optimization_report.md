# 二维代码接入 TIV_2D_GUI 综合优化报告

> **日期**: 2026-07-09
> **目标**: 将项目其他二维代码合理接入 apps/TIV_2D_GUI.m

---

## 1. which-all 路径状态

| 函数 | 副本 | 实际调用路径 | 状态 |
|------|------|-----------|------|
| `TIV_2D_GUI` | 1 | `apps/` | ✅ 唯一 |
| `performThermalAnalysis2D_Enhanced` | 2 | `matlab_code/` (genpath优先) | ⚠️ 与src/model_2D/内容相同 |
| `heatFluxModel2D` | 2 | `matlab_code/` | 内容相同 |
| `computeDAFAlpha2D` | 2 | `matlab_code/` | 内容相同 |
| `classifyDAFAlphaRegime2D` | 2 | `matlab_code/` | 内容相同 |
| `computeFrequencyEnergy2D` | 2 | `matlab_code/` | 内容相同 |
| `computeThermalStress2D` | 2 | `matlab_code/` | 内容相同 |
| `evaluateThermalBuckling2D` | 2 | `matlab_code/` | 内容相同 |
| `plate_solver_2D_robust` | 2 | `2D_plate_improvement_results/` | 内容相同 |
| `solve_2D_TIV_response` | 1 | `src/model_2D/` | ⚠️ 旧入口,GUI不调用 |

---

## 2. 可复用代码分类

### 2.1 已接入 GUI 的后端模块

| 模块 | 文件 | GUI调用路径 |
|------|------|-----------|
| 后端总入口 | `performThermalAnalysis2D_Enhanced` | runCB → 14步 |
| 热流 q(t) | `heatFluxModel` | Step2 |
| 热流 q(x,y,t) | `heatFluxModel2D` | 已创建,待启用 |
| 核心求解器 | `plate_solver_2D_robust` | Step3-5 |
| DAF-α | `computeDAFAlpha2D` | dafCB |
| 频域能量 | `computeFrequencyEnergy2D` | freqEnergyCB |
| 三区间判据 | `classifyDAFAlphaRegime2D` | Step11b |
| 热应力 | `computeThermalStress2D` | Step8b |
| 热屈曲 | `evaluateThermalBuckling2D` | Step8c |
| 轨道分类 | `classifyHeatFluxOrbitSuitability` | 独立模块 |

### 2.2 可接入但需适配

| 文件 | 当前状态 | 接入方式 |
|------|---------|---------|
| `plate_analysis_modules` | 角度扫描/重力/DAF | 通过 performThermalAnalysis2D_Enhanced 封装 |
| `assemble_plate_stiffness_mass` | ACM板单元,未启用 | 添加到 plate_solver_2D_robust element_type选项 |
| `plate_static_demo` | 梁网格验证 | 保持为独立验证脚本 |
| `plate_export` | 结果导出 | expCB 调用 |
| `plot_2D_results` | 独立绘图 | expCB 调用 |

### 2.3 不建议接入

| 文件 | 原因 |
|------|------|
| `plate_solver_2D` (v1.0) | 旧稳态温度模型,已被 robust 替代 |
| `solve_2D_TIV_response` | 旧统一入口,已被 Enhanced 替代 |
| `plate_heat_flux` (旧) | 已被 heatFluxModel 替代 |
| `create_2D_plate_model` | 文件名≠函数名,已废弃 |
| `compute_2D_temperature` | @deprecated |
| `TIV_2D_GUI_v6` | 已归档至 legacy |

---

## 3. GUI 当前功能状态

| 功能 | 状态 | 数据来源 |
|------|------|---------|
| q(t) 显示 | ✅ | results.heatFlux.q_t |
| w_corner total/qs/dyn | ✅ | results.displacement/quasiStatic/dynamic |
| T_center/T_corner | ✅ | results.temperature.T_avg |
| 温度云图 | ✅ | results.temperature.T_avg(:,end) |
| 位移云图 | ✅ | results.displacement.W_field(:,end) |
| FFT | ✅ | results.fft |
| DAF-α Tab (t14) | ✅ | dafCB → computeDAFAlpha2D |
| Freq Energy Tab (t15) | ✅ | freqEnergyCB → computeFrequencyEnergy2D |
| 三区间判据 | ✅ | results.criterion (Data/Report Tab) |
| 四类热流对比 | ✅ | multiCB |
| BC 对比 | ✅ | bcCB |
| 热应力+屈曲 | ✅ | Tab9 (axCP1) |
| 文字报告 | ✅ | Tab13 |

---

## 4. GUI 调用链 (标准形式已实现)

```
runCB → buildP() → params
      → performThermalAnalysis2D_Enhanced(params)
      → store.R = results (26字段)
      → showAll(results) → 填充15 Tabs
```

---

## 5. 已修复问题汇总

| 问题 | 状态 |
|------|------|
| dafCB 使用一维 daf_alpha_improved_v20 | ✅ 已改为二维 computeDAFAlpha2D |
| dafCB 共享 axBC1/axBC2 | ✅ 已改为专用 axDA1/axDA2/axDA3 |
| 注释头显示旧后端 | ✅ 已更新 |
| Report Tab vertcat 错误 | ✅ 已修复 |
| v6 重复 GUI | ✅ 已归档至 legacy |
| 默认 Al 参数无TIV | ✅ 已改为 GFRP |

---

*报告结束。GUI 已形成完整的前后端闭环，所有15个Tabs数据均来自统一后端 results 结构体。*

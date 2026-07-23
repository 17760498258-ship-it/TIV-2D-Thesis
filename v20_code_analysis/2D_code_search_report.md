# 二维结构分析代码搜索与分类报告

> **扫描目录**: `D:\CC——matlab\TIV_manuscript_Code\matlab_code` (55 .m 文件) + `apps/` + `src/model_2D/`
> **扫描日期**: 2026-07-08

---

## 1. 目录文件总览

### 1.1 matlab_code/ (55个 .m 文件) + plate/ (7个 .m 文件)

### 1.2 相关子目录

| 目录 | 文件数 | 说明 |
|------|--------|------|
| `matlab_code/plate/` | 7 | **二维板核心代码** (主要) |
| `src/model_2D/` | 8 | **二维板模型代码** (部分重复) |
| `apps/` | 1 | **二维 GUI 入口** |
| `src/common/` | 7 | 公共模块 (维度无关) |
| `src/model_1D/` | 6 | 一维梁模型代码 |

---

## 2. 二维结构分析相关文件分类

### 2.1 ✅ 明确是二维板结构分析代码

| 文件 | 路径 | 功能 |
|------|------|------|
| **TIV_2D_GUI.m** | `apps/` | **二维板 TIV GUI v5.0** — 9参数面板+13结果Tabs+10按钮 |
| **plate_params.m** | `matlab_code/plate/` | 二维板参数统一模块 (几何+材料+热学+网格+BC) |
| **plate_solver_2D.m** | `matlab_code/plate/` | 二维板 TIV 核心求解器 (温度场+梁网格+Newmark+FFT) |
| **plate_heat_flux.m** | `matlab_code/plate/` | 二维板热流模型 (4模式+太阳入射角) |
| **plate_static_demo.m** | `matlab_code/plate/` | 梁网格法静态验证 (Timoshenko对比) |
| **plate_export.m** | `matlab_code/plate/` | 二维板结果导出 (PNG+TIF+CSV+TXT) |
| **plate_analysis_modules.m** | `matlab_code/plate/` | 二维板高级分析 (入射角扫描+重力+DAF-α) |
| **assemble_plate_stiffness_mass.m** | `matlab_code/plate/` | ACM板单元K/M矩阵组装 (未在主流程启用) |

### 2.2 ⚠️ 二维板结构辅助/重复代码

| 文件 | 路径 | 功能 | 与 plate/ 的关系 |
|------|------|------|-----------------|
| `create_2D_plate_model.m` | `src/model_2D/` | plate_params 别名包装 | **重复** — 函数名与文件名不一致 |
| `solve_2D_TIV_response.m` | `src/model_2D/` | 二维 TIV 统一求解入口 | **被 GUI 调用** |
| `solve_2D_plate_response.m` | `src/model_2D/` | plate_solver_2D 别名 | **重复** — 温度模型有差异 |
| `compute_2D_thermal_load.m` | `src/model_2D/` | plate_heat_flux 别名 | **重复** |
| `compute_2D_temperature.m` | `src/model_2D/` | 旧温度场模块 | **@deprecated** — 已被瞬态模型替代 |
| `postprocess_2D_response.m` | `src/model_2D/` | 二维后处理 (FFT+位移分解) | 被 solve_2D_TIV_response 调用 |
| `plot_2D_results.m` | `src/model_2D/` | 二维结果可视化导出 | 独立绘图模块 |
| `plate_analysis_modules.m` | `src/model_2D/` | 与 plate/ 版本几乎相同 | **重复** |

### 2.3 📊 新增二维分析模块 (本次优化新建)

| 文件 | 路径 | 功能 |
|------|------|------|
| `heatFluxModel.m` | `matlab_code/` | 四类热流独立函数 (维度无关) |
| `heatFluxModel2D.m` | `matlab_code/` | 二维空间-时间热流 q(x,y,t) |
| `computeDAFAlpha2D.m` | `matlab_code/` | 二维板 DAF-α FEM计算 |
| `computeFrequencyEnergy2D.m` | `matlab_code/` | 二维板频域能量分析 |
| `classifyHeatFluxOrbitSuitability.m` | `matlab_code/` | 四类热流轨道适用性分类 |

### 2.4 🔧 GUI 相关代码

| 文件 | 路径 | 类型 | 功能 |
|------|------|------|------|
| **TIV_2D_GUI.m** | `apps/` | **二维 GUI** | 二维板 TIV 分析主界面 |
| `ThermalResponseAnalysisSystem_v20.m` | `matlab_code/` | **一维 GUI** | 一维梁 TIV 分析系统 (6050行) |
| `strict_gui_final.m` | `matlab_code/` | 一维 GUI 复现 | v20 GUI 自动操作+截图 |
| `strict_gui_reproduction_v20.m` | `matlab_code/` | 一维 GUI 复现 | v20 GUI 复现 v1 |
| `strict_gui_reproduction_v20_fixed.m` | `matlab_code/` | 一维 GUI 复现 | v20 GUI 复现修复版 |
| `debug_gui_axes.m` | `matlab_code/` | GUI 诊断 | UIAxes 查找诊断 |
| `debug_gui_axes2.m` | `matlab_code/` | GUI 诊断 | UIAxes 查找诊断 v2 |

### 2.5 🔗 与 ThermalResponseAnalysisSystem_v20.m 结构相似的代码

| 文件 | 相似度 | 说明 |
|------|--------|------|
| **TIV_2D_GUI.m** | ⭐⭐⭐⭐⭐ **最高** | 二维版本 — 相同的 GUI 架构 (uifigure+左参数+右Tabs) |
| `strict_gui_final.m` | ⭐⭐⭐ | v20 GUI 驱动脚本 (不是独立 GUI) |
| `run_v20_selected_functions.m` | ⭐⭐ | v20 功能批量运行 |

### 2.6 ❌ 与二维无关的代码

| 文件 | 说明 |
|------|------|
| `TIV_Model.m` | 一维 TIV 模型定义 |
| `TIV_solve.m` | 一维 TIV 求解 |
| `adapt_time_step.m` | 自适应时间步长 |
| `compute_effective_boley_analytical.m` | 一维有效 Boley 数 |
| `compute_hub_beam_frequency.m` | Hub-Beam 频率 |
| `daf_alpha_improved_v20.m` | 一维 DAF-α 分析 |
| `daf_f_spectral.m` | 频谱衰减因子 (通用) |
| `element_factory.m` | 一维梁单元工厂 |
| `model_to_params.m` | 一维模型转换 |
| `performThermalAnalysis_Enhanced.m` | 一维 FEM 求解 |
| `verify_*.m` (4个) | 一维验证脚本 |
| `demo_*.m` (3个) | 一维演示脚本 |
| `generate_*.m` (3个) | 报告生成 |
| `compute_theoretical_f1.m` | 一维梁理论频率 |
| `compute_sensitivity_tornado.m` | 灵敏度分析 |
| `compute_separation_metrics.m` | 动静分离 |
| `detect_escape_time.m` | 逃逸时间 |
| `gravity_correction_factor.m` | 重力修正 |
| `laminate_effective_props.m` | 层合板属性 (通用) |
| `material_database.m` | 材料库 |
| `orbit_presets.m` | 轨道预设 |
| 其他 (build_final_report等) | 报告生成 |

---

## 3. TIV_2D_GUI.m 与 ThermalResponseAnalysisSystem_v20.m 对比

| 特性 | v20 (一维) | TIV_2D_GUI (二维) |
|------|-----------|-------------------|
| **GUI 框架** | uifigure + 左参数 + 右 Tabs | uifigure + 左参数 + 右 Tabs ✅ |
| **左侧参数面板** | 10组 (几何/力学/热学/轨道/重力/截面/求解/热流/控制/环境) | 9组 (几何/力学/热学/热流/边界/重力/求解/观测/操作) |
| **右侧结果 Tabs** | 20+ Tabs | 13 Tabs |
| **几何参数** | 圆管 (L, D, t) | 板 (Lx, Ly, h) |
| **热流模型** | 4种 (step/ramp/sine/exp) | 4种 (step/ramp/sine/exp) ✅ |
| **温度场展示** | 1D 温度曲线 | 2D surf 云图 ✅ |
| **位移场展示** | 1D 位移曲线 | 2D surf 云图 ✅ |
| **FFT 频谱** | ✅ | ✅ |
| **DAF-α** | ✅ (解析) | ❌ **缺失** — 需添加 |
| **频域能量** | ✅ (解析 2×2) | ❌ **缺失** — 需添加 |
| **Boley 诊断** | ✅ | ✅ (v3.0 已添加) |
| **轨道预设** | ✅ (LEO/GEO/DRO) | ❌ **缺失** |
| **重力** | ✅ (GUI有选项) | ⚠️ (GUI有选项但未实现) |
| **后端求解器** | performThermalAnalysis_Enhanced | solve_2D_TIV_response → plate_solver_2D |
| **结果导出** | ✅ TXT | ✅ PNG+TIF+CSV |
| **代码规模** | 6050 行 | 397 行 |

---

## 4. 候选文件排序

| 排名 | 文件 | 二维? | GUI? | 主要功能 | 与v20相似度 | 推荐用途 | 建议改造? |
|------|------|------|------|---------|-----------|---------|---------|
| **1** | **`apps/TIV_2D_GUI.m`** | ✅ | ✅ | 二维板 TIV GUI 主程序 | ⭐⭐⭐⭐⭐ | 二维 GUI 改造基础 | ✅ |
| 2 | `matlab_code/plate/plate_solver_2D.m` | ✅ | ❌ | 二维板核心求解器 | ⭐⭐⭐ | 二维计算核心 | ⚠️ 已升级为 robust |
| 3 | `src/model_2D/solve_2D_TIV_response.m` | ✅ | ❌ | 二维统一求解入口 | ⭐⭐⭐ | GUI后端入口 | ⚠️ 被 GUI 调用 |
| 4 | `matlab_code/plate/plate_params.m` | ✅ | ❌ | 二维板参数模块 | ⭐⭐⭐ | 参数定义标准 | ✅ 已复用 |
| 5 | `matlab_code/plate/plate_analysis_modules.m` | ✅ | ❌ | 高级分析 (角度/重力/DAF) | ⭐⭐⭐ | DAF-α 集成参考 | ✅ 可参考 |
| 6 | `matlab_code/plate/plate_export.m` | ✅ | ❌ | 结果导出 | ⭐⭐ | 导出模块 | ✅ 可参考 |
| 7 | `apps/TIV_2D_GUI.m` (含DAF-α改造) | ✅ | ✅ | 增强版二维 GUI | ⭐⭐⭐⭐⭐ | **推荐改造目标** | ✅ **是** |
| 8 | `src/model_2D/plot_2D_results.m` | ✅ | ❌ | 绘图 | ⭐⭐ | 绘图参考 | ⚠️ 可复用 |
| — | `matlab_code/ThermalResponseAnalysisSystem_v20.m` | ❌ | ✅ | 一维 TIV GUI | — | DAF-α/频域参考 | ✅ 理论参考 |

---

## 5. 缺失的二维 GUI 功能

| 功能 | v20 中状态 | TIV_2D_GUI 中状态 | 建议 |
|------|----------|------------------|------|
| **DAF-α 面板** | ✅ 完整 (Tab 13) | ❌ 缺失 | **高优先级添加** |
| **频域能量分析** | ✅ 完整 (Tab 14) | ❌ 缺失 | **高优先级添加** |
| **Boley 诊断面板** | ✅ Tab 19 | ⚠️ 仅在 report 文本中 | 添加专用 Tab |
| **轨道预设** | ✅ 下拉菜单 | ❌ 缺失 | 添加轨道选择 |
| **四类热流模型对比图** | ✅ Tab 17 | ⚠️ Multi-Model 按钮 | 添加专用 Tab |
| **重力修正** | ✅ Tab 20 | ⚠️ GUI有选项无后端 | 完善后端 |

---

## 6. 后续改造建议

### 6.1 推荐改造方案

**最优方案**: 以 `apps/TIV_2D_GUI.m` 为基础，参照 `ThermalResponseAnalysisSystem_v20.m` 的 DAF-α 和频域分析架构，进行以下增强：

1. **新增 Tab**: DAF-α 准则 (含 3 子图 + 信息文本)
2. **新增 Tab**: 频域能量分析 (含 4 子图 2×2 布局)
3. **新增 Tab**: 轨道适用性对比
4. **修改后端**: `solve_2D_TIV_response` → 调用 `plate_solver_2D_robust` + `computeDAFAlpha2D` + `computeFrequencyEnergy2D`
5. **新增按钮**: "DAF-α Scan"、"Frequency Analysis"

### 6.2 是否建议新建二维 GUI 主程序

**不建议新建**。`apps/TIV_2D_GUI.m` 已具备完整的二维板 GUI 框架 (397行, 9参数面板+13结果Tabs)，只需在现有框架上增加 DAF-α 和频域分析 Tabs 即可。新建 GUI 会导致代码重复和不必要的维护成本。

### 6.3 推荐文件命名

| 文件 | 命名 | 作用 |
|------|------|------|
| 增强版 GUI | `TIV_2D_GUI_v6.m` (或保留原名) | 增强版二维 GUI |
| DAF-α 子模块 | `computeDAFAlpha2D.m` ✅ 已创建 | DAF-α FEM 计算 |
| 频域能量子模块 | `computeFrequencyEnergy2D.m` ✅ 已创建 | 频域能量分析 |
| 验证脚本 | `run_2D_TIV_optimized.m` ✅ 已创建 | 一键运行验证 |

---

## 7. 代码重复与冗余总结

| 重复组 | 主版本 (推荐使用) | 副本 (建议删除或标 @deprecated) |
|--------|-----------------|---------------------------|
| plate_params | `matlab_code/plate/plate_params.m` | `src/model_2D/create_2D_plate_model.m` |
| plate_solver | `matlab_code/plate/plate_solver_2D.m` | `src/model_2D/solve_2D_plate_response.m` |
| plate_heat_flux | `matlab_code/plate/plate_heat_flux.m` | `src/model_2D/compute_2D_thermal_load.m` |
| plate_analysis | `matlab_code/plate/plate_analysis_modules.m` | `src/model_2D/plate_analysis_modules.m` |
| daf_alpha | `matlab_code/daf_alpha_improved_v20.m` | `src/common/daf_alpha_improved_v20.m` |
| daf_f_spectral | `matlab_code/daf_f_spectral.m` | `src/common/daf_f_spectral.m` |
| compute_theoretical_f1 | `matlab_code/compute_theoretical_f1.m` | `src/model_1D/compute_theoretical_f1.m` |
| element_factory | `matlab_code/element_factory.m` | `src/model_1D/element_factory.m` |
| TIV_Model | `matlab_code/TIV_Model.m` | `src/model_1D/TIV_Model.m` |
| TIV_solve | `matlab_code/TIV_solve.m` | `src/model_1D/TIV_solve.m` |

**建议**: 以 `matlab_code/plate/` 和 `matlab_code/` 中的版本为准，将 `src/model_2D/` 和 `src/model_1D/` 中的重复文件标记为 `@deprecated` 或删除。

---

*报告结束。建议下一步：将 DAF-α 和频域能量分析集成到 TIV_2D_GUI.m 中。*

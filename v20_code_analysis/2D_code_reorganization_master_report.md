# 二维代码项目架构勘察与重组方案

> **勘察日期**: 2026-07-08
> **项目根目录**: `D:\CC——matlab\TIV_manuscript_Code`
> **总 .m 文件数**: 182
> **二维相关文件数**: ~50 (含备份/旧版)

---

## 1. 项目扫描概况

### 1.1 目录结构现状

```
TIV_manuscript_Code/
├── apps/                          ← GUI 前端 (2文件)
│   ├── TIV_2D_GUI.m               ← 原始二维GUI (已修复)
│   └── TIV_2D_GUI_v6.m            ← 增强版GUI (v6)
│
├── matlab_code/                   ← 主代码库 (~55文件)
│   ├── plate/                     ← 二维板核心 (7文件)
│   ├── performThermalAnalysis2D_Enhanced.m ← 二维后端总入口
│   ├── heatFluxModel.m            ← 热流q(t)
│   ├── heatFluxModel2D.m          ← 热流q(x,y,t)
│   ├── computeDAFAlpha2D.m        ← DAF-α
│   ├── computeFrequencyEnergy2D.m ← 频域能量
│   ├── computeThermalStress2D.m   ← 热应力
│   ├── evaluateThermalBuckling2D.m ← 热屈曲
│   └── ... (~40个其他文件)
│
├── src/                           ← 备用代码库
│   ├── model_2D/                  ← **与plate/重复** (8文件)
│   ├── model_1D/                  ← 一维梁代码 (6文件)
│   ├── common/                    ← **与matlab_code/重复** (部分)
│   └── plotting/                  ← 绘图
│
├── 2D_plate_improvement_results/  ← 改进结果 (含plate_solver_2D_robust.m)
├── 2D_code_improvement_results/   ← 旧改进结果
├── 2D_code_review_results/        ← 审查结果
├── 2D_heatFlux_DAF_results/       ← 热流DAF结果
├── 2D_TIV_optimized_results/      ← 优化结果
├── backup_v20_migration/          ← 备份1 (7文件)
├── backup_before_2D_literature_based_optimization/ ← 备份2 (9项)
├── v20_code_analysis/             ← 分析报告 (~10个.md)
├── tests/                         ← 测试脚本
├── run_2D_TIV_optimized.m         ← CLI入口
├── run_2D_heatFlux_DAF_validation.m ← 验证脚本
└── test_performThermalAnalysis2D_Enhanced.m ← 后端测试
```

### 1.2 混乱点总结

| # | 问题 | 详情 |
|---|------|------|
| 1 | **3个求解器版本并存** | `plate_solver_2D.m` (v1), `plate_solver_2D_robust.m` (不同目录), `solve_2D_plate_response.m` (src/) |
| 2 | **matlab_code/plate/ 与 src/model_2D/ 重复** | 8个文件中4个有功能重复 |
| 3 | **后端主入口位置分散** | `performThermalAnalysis2D_Enhanced.m` 在 matlab_code/, `solve_2D_TIV_response.m` 在 src/model_2D/ |
| 4 | **6个备份/结果目录** | 备份分散在3个目录, 结果分散在5个目录 |
| 5 | **GUI有2个版本** | `TIV_2D_GUI.m` (已修复), `TIV_2D_GUI_v6.m` (增强版) |
| 6 | **公共模块重复** | `daf_f_spectral.m`, `daf_alpha_improved_v20.m` 在 matlab_code/ 和 src/common/ 同时存在 |

---

## 2. 二维相关文件清单与分类

### 2.1 GUI 前端

| 文件 | 路径 | 状态 | 建议 |
|------|------|------|------|
| `TIV_2D_GUI.m` | apps/ | ✅ 已修复 (调用新后端) | **保留为主版本** |
| `TIV_2D_GUI_v6.m` | apps/ | ✅ 增强版 (额外Tabs) | 合并到主版本后归档 |

### 2.2 二维后端总入口

| 文件 | 路径 | 状态 | 建议 |
|------|------|------|------|
| `performThermalAnalysis2D_Enhanced.m` | matlab_code/ | ✅ 304行, 14步骤 | **保留为主版本** |
| `solve_2D_TIV_response.m` | src/model_2D/ | ⚠️ 旧版, 被原始GUI调用 | → legacy |

### 2.3 核心求解器

| 文件 | 路径 | 状态 | 建议 |
|------|------|------|------|
| `plate_solver_2D_robust.m` | 2D_plate_improvement_results/ | ✅ v3.0, NaN保护, 瞬态温度 | **移到 src/model_2D/** |
| `plate_solver_2D.m` | matlab_code/plate/ | ⚠️ v1.0, 稳态温度 | → legacy |
| `solve_2D_plate_response.m` | src/model_2D/ | ⚠️ 与 robust 类似但旧 | → legacy |
| `plate_solver_2D_improved.m` | 2D_code_improvement_results/ | ⚠️ v2.0, 已被robust替代 | → legacy |

### 2.4 参数模块

| 文件 | 路径 | 状态 | 建议 |
|------|------|------|------|
| `plate_params.m` | matlab_code/plate/ | ✅ 203行, 成熟 | **保留为主版本** |
| `create_2D_plate_model.m` | src/model_2D/ | ⚠️ 别名包装 (文件名≠函数名) | → legacy |

### 2.5 热流模块

| 文件 | 路径 | 状态 | 建议 |
|------|------|------|------|
| `heatFluxModel.m` | matlab_code/ | ✅ 133行, 4模式 | **保留** |
| `heatFluxModel2D.m` | matlab_code/ | ✅ 118行, 6空间模式 | **保留** |
| `plate_heat_flux.m` | matlab_code/plate/ | ⚠️ 旧版, 被 heatFluxModel 替代 | → legacy |
| `compute_2D_thermal_load.m` | src/model_2D/ | ⚠️ plate_heat_flux 别名 | → legacy |

### 2.6 文献增强模块 (新增)

| 文件 | 路径 | 状态 | 建议 |
|------|------|------|------|
| `computeDAFAlpha2D.m` | matlab_code/ | ✅ 233行 | **保留** |
| `computeFrequencyEnergy2D.m` | matlab_code/ | ✅ 181行 | **保留** |
| `computeThermalStress2D.m` | matlab_code/ | ✅ 85行 | **保留** |
| `evaluateThermalBuckling2D.m` | matlab_code/ | ✅ 80行 | **保留** |
| `classifyHeatFluxOrbitSuitability.m` | matlab_code/ | ✅ 150行 | **保留** |

---

## 3. 重复文件与路径冲突

### 3.1 完全相同的文件对 (diff=0)

| # | 文件A | 文件B | 建议 |
|---|-------|-------|------|
| 1 | `matlab_code/daf_alpha_improved_v20.m` | `src/common/daf_alpha_improved_v20.m` | 保留 matlab_code/, 删除 src/ |
| 2 | `matlab_code/daf_f_spectral.m` | `src/common/daf_f_spectral.m` | 保留 matlab_code/, 删除 src/ |
| 3 | `matlab_code/compute_theoretical_f1.m` | `src/model_1D/compute_theoretical_f1.m` | 保留 matlab_code/ |
| 4 | `matlab_code/element_factory.m` | `src/model_1D/element_factory.m` | 保留 matlab_code/ |
| 5 | `matlab_code/TIV_Model.m` | `src/model_1D/TIV_Model.m` | 保留 matlab_code/ |
| 6 | `matlab_code/TIV_solve.m` | `src/model_1D/TIV_solve.m` | 保留 matlab_code/ |
| 7 | `matlab_code/plate/plate_analysis_modules.m` | `src/model_2D/plate_analysis_modules.m` | 保留 plate/, 删除 src/ |

### 3.2 内容相似但版本不同

| # | 文件A (旧) | 文件B (新) | 差异 | 建议 |
|---|----------|----------|------|------|
| 1 | `plate_solver_2D.m` (v1.0) | `plate_solver_2D_robust.m` (v3.0) | 温度模型+NaN保护+面内传导 | 保留robust, 旧版→legacy |
| 2 | `solve_2D_TIV_response.m` | `performThermalAnalysis2D_Enhanced.m` | 旧统一入口 vs 新后端引擎 | 保留Enhanced, 旧版→legacy |
| 3 | `plate_heat_flux.m` | `heatFluxModel.m` | 旧封装 vs 新独立函数 | 保留heatFluxModel |

### 3.3 路径优先级冲突 (同名文件)

| 函数 | src/ 中 (先搜索) | matlab_code/ 中 (后搜索) | 实际调用 |
|------|-----------------|------------------------|---------|
| `daf_alpha_improved_v20` | src/common/ ← **先找到** | matlab_code/ | src/ 版本 |
| `daf_f_spectral` | src/common/ ← **先找到** | matlab_code/ | src/ 版本 |

**风险: 低** — 两个版本完全相同。但如果只更新其中一个版本, 就会出现不一致。

### 3.4 伪冲突 (文件名不同, 不冲突)

这些"重复"实际上不会造成路径问题, 但会导致代码维护困惑:
- `matlab_code/plate/plate_params.m` vs `src/model_2D/create_2D_plate_model.m` (内部函数名相同, 但文件名不同 → MATLAB 找到正确的)
- `matlab_code/plate/plate_heat_flux.m` vs `src/model_2D/compute_2D_thermal_load.m`

---

## 4. apps/TIV_2D_GUI.m 依赖关系

### 4.1 当前调用链 (已修复版)

```
TIV_2D_GUI.m (apps/)
│
├── addpath(genpath('src/'))          ← 先搜索 src/
├── addpath(genpath('matlab_code/'))  ← 后搜索 matlab_code/
├── addpath('2D_plate_improvement_results/')
│
├── runCB → performThermalAnalysis2D_Enhanced(p)
│   └── 位于 matlab_code/ (唯一, 无冲突)
│
├── multiCB → performThermalAnalysis2D_Enhanced(p2)
├── bcCB → performThermalAnalysis2D_Enhanced(p2)
├── sensCB → performThermalAnalysis2D_Enhanced(p2)
│
├── showAll → 读取 R.time.t, R.heatFlux.q_t, R.displacement.*, R.temperature.*
│
├── dafCB → computeDAFAlpha2D(...)    ← 位于 matlab_code/
├── freqEnergyCB → computeFrequencyEnergy2D(...) ← 位于 matlab_code/
└── expCB → plot_2D_results(...)      ← 位于 src/model_2D/
```

### 4.2 被调用函数位置

| 被调用函数 | 实际文件 | 实际路径 | 是否唯一? |
|-----------|---------|---------|----------|
| `performThermalAnalysis2D_Enhanced` | performThermalAnalysis2D_Enhanced.m | matlab_code/ | ✅ 唯一 |
| `plate_params` | plate_params.m | matlab_code/plate/ | ✅ (src/中文件名不匹配) |
| `plate_solver_2D_robust` | plate_solver_2D_robust.m | 2D_plate_improvement_results/ | ✅ 唯一 |
| `heatFluxModel` | heatFluxModel.m | matlab_code/ | ✅ 唯一 |
| `computeDAFAlpha2D` | computeDAFAlpha2D.m | matlab_code/ | ✅ 唯一 |
| `computeFrequencyEnergy2D` | computeFrequencyEnergy2D.m | matlab_code/ | ✅ 唯一 |
| `daf_f_spectral` | daf_f_spectral.m | **src/common/** (先找到) | ⚠️ 重复, 但与matlab_code/相同 |
| `plot_2D_results` | plot_2D_results.m | src/model_2D/ | ✅ 唯一 |

---

## 5. 推荐新目录结构

```
D:\CC——matlab\TIV_manuscript_Code
│
├── apps/
│   └── TIV_2D_GUI.m                  ← 二维GUI (主版本, 已修复)
│
├── src/
│   ├── model_2D/                      ← 【二维后端核心】
│   │   ├── performThermalAnalysis2D_Enhanced.m
│   │   ├── plate_solver_2D_robust.m
│   │   ├── plate_params.m
│   │   ├── heatFluxModel.m
│   │   ├── heatFluxModel2D.m
│   │   ├── computeDAFAlpha2D.m
│   │   ├── computeFrequencyEnergy2D.m
│   │   ├── computeThermalStress2D.m
│   │   ├── evaluateThermalBuckling2D.m
│   │   ├── classifyHeatFluxOrbitSuitability.m
│   │   ├── postprocess_2D_response.m
│   │   └── plot_2D_results.m
│   │
│   ├── model_1D/                      ← 【一维后端 (保留)】
│   │   ├── performThermalAnalysis_Enhanced.m
│   │   └── ThermalResponseAnalysisSystem_v20.m
│   │
│   ├── common/                        ← 【维度无关公共模块】
│   │   ├── daf_f_spectral.m
│   │   ├── daf_alpha_improved_v20.m
│   │   ├── compute_heat_flux_profile.m
│   │   ├── thermal_load_model.m
│   │   ├── material_database.m
│   │   └── orbit_presets.m
│   │
│   └── plotting/                      ← 【绘图模块】
│       └── plot_journal_style.m
│
├── tests/
│   ├── test_performThermalAnalysis2D_Enhanced.m
│   ├── test_heatFluxModel.m
│   └── run_2D_heatFlux_DAF_validation.m
│
├── examples/
│   ├── run_2D_TIV_optimized.m
│   └── run_2D_default_case.m
│
├── legacy/                            ← 【归档旧版本】
│   ├── old_plate/
│   │   ├── plate_solver_2D.m
│   │   ├── plate_heat_flux.m
│   │   └── ...
│   ├── old_model_2D/
│   │   ├── solve_2D_TIV_response.m
│   │   ├── create_2D_plate_model.m
│   │   └── ...
│   ├── old_common/
│   │   ├── daf_f_spectral.m
│   │   └── daf_alpha_improved_v20.m
│   ├── old_solver_v2/
│   │   └── plate_solver_2D_improved.m
│   └── old_GUI/
│       └── TIV_2D_GUI_v6.m
│
├── backup/                            ← 【统一备份目录】
│   ├── backup_v20_migration/
│   └── backup_before_2D_literature/
│
├── results/                           ← 【统一结果目录】
│   ├── 2D_plate_improvement_results/
│   ├── 2D_TIV_optimized_results/
│   └── 2D_heatFlux_DAF_results/
│
├── docs/                              ← 【文档】
│   └── v20_code_analysis/
│
└── tools/                             ← 【工具脚本】
    ├── analyze_2D_code_structure.m
    └── check_function_shadowing.m
```

---

## 6. 文件迁移清单

### 6.1 移入 src/model_2D/ (7个文件)

| 源路径 | 文件名 |
|--------|--------|
| `2D_plate_improvement_results/` | `plate_solver_2D_robust.m` |
| `matlab_code/` | `performThermalAnalysis2D_Enhanced.m` |
| `matlab_code/` | `heatFluxModel.m` |
| `matlab_code/` | `heatFluxModel2D.m` |
| `matlab_code/` | `computeDAFAlpha2D.m` |
| `matlab_code/` | `computeFrequencyEnergy2D.m` |
| `matlab_code/` | `computeThermalStress2D.m` |
| `matlab_code/` | `evaluateThermalBuckling2D.m` |
| `matlab_code/` | `classifyHeatFluxOrbitSuitability.m` |
| `matlab_code/plate/` | `plate_params.m` |
| `src/model_2D/` | `postprocess_2D_response.m` |
| `src/model_2D/` | `plot_2D_results.m` |

### 6.2 移入 src/common/ (保留现有位置)

`matlab_code/` 中的 `daf_f_spectral.m`, `daf_alpha_improved_v20.m`, `compute_heat_flux_profile.m`, `material_database.m`, `orbit_presets.m` — **保留在 matlab_code/**, 删除 src/common/ 中的副本。

### 6.3 移入 legacy/ (16个文件)

所有 `src/model_2D/` 中的重复文件 + `matlab_code/plate/` 中的旧求解器和旧热流 + `2D_code_improvement_results/plate_solver_2D_improved.m`

### 6.4 移入 tests/ (3个文件)

项目根目录的 `test_*.m` 和 `run_*validation*.m`

---

## 7. 安全迁移步骤 (6阶段)

### 阶段1: 确认 (当前)
- ✅ 本报告完成
- ⬜ 用户确认迁移方案

### 阶段2: 创建新目录 (不删除旧文件)
```matlab
mkdir('src/model_2D_new');
% 复制文件 (使用copyfile, 不使用movefile)
```

### 阶段3: 修改 addpath
```matlab
% TIV_2D_GUI.m 中:
addpath(genpath('src/model_2D_new'));  % 添加新路径
% 删除旧路径添加 (但保留文件)
```

### 阶段4: 运行测试
```matlab
run('test_performThermalAnalysis2D_Enhanced.m')
```

### 阶段5: 归档旧文件
```matlab
% 确认测试通过后:
movefile('src/model_2D/*', 'legacy/old_model_2D/');
movefile('matlab_code/plate/plate_solver_2D.m', 'legacy/old_plate/');
% ...
```

### 阶段6: 清理
- 删除 src/common/ 中的重复副本
- 更新所有 addpath 调用
- 统一备份到 backup/

---

## 8. 风险点与需人工确认事项

| 风险 | 缓解 |
|------|------|
| 移动 plate_params.m 后其他脚本引用失败 | 先复制, 确认所有调用通过后再删除原文件 |
| src/model_2D/ 移动后 GUI 找不到 plot_2D_results | 保留旧路径直到新路径验证通过 |
| 路径顺序导致调用旧版本 | 新路径放在 addpath 最前面 |
| 6个备份目录中的旧文件被路径搜索到 | 备份目录不加入 addpath |

---

*报告结束。等待用户确认后执行迁移。*

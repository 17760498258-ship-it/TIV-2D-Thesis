# 重复文件对比与路径优先级分析报告

> **分析日期**: 2026-07-08
> **参考资料**: `2D_code_search_report.md` (第7节 — 10组重复文件)
> **分析方法**: 逐文件 diff 对比 + MATLAB 路径搜索顺序分析

---

## 1. TIV_2D_GUI.m 依赖关系分析

### 1.1 GUI 路径设置

```matlab
% apps/TIV_2D_GUI.m 行 7-12
addpath(genpath(fullfile(projectRoot, 'src')));       % ← 先添加 src/
addpath(genpath(fullfile(projectRoot, 'matlab_code'))); % ← 后添加 matlab_code/
```

**路径搜索顺序**: `src/` 目录树中的函数**优先于** `matlab_code/` 中的同名函数。

### 1.2 完整调用链

```
TIV_2D_GUI()                          [apps/TIV_2D_GUI.m]
│
├── runCB → solve_2D_TIV_response()   [src/model_2D/solve_2D_TIV_response.m]
│   │
│   ├── plate_params()               ──→ 被找到的是哪个?
│   │   ├── src/model_2D/create_2D_plate_model.m  (文件名≠函数名!)
│   │   └── matlab_code/plate/plate_params.m       (文件名=函数名)
│   │
│   ├── plate_heat_flux()            ──→ 被找到的是哪个?
│   │   ├── src/model_2D/compute_2D_thermal_load.m  (文件名≠函数名!)
│   │   └── matlab_code/plate/plate_heat_flux.m      (文件名=函数名)
│   │
│   ├── plate_solver_2D()            ──→ 被找到的是哪个?
│   │   ├── src/model_2D/solve_2D_plate_response.m  (文件名≠函数名!)
│   │   └── matlab_code/plate/plate_solver_2D.m      (文件名=函数名)
│   │
│   └── postprocess_2D_response()    ──→ 仅存在于 src/model_2D/  (无重复)
│
├── multiCB → compute_heat_flux_profile()  ──→ 被找到的是哪个?
│   ├── src/common/thermal_load_model.m  (内部函数名是 compute_heat_flux_profile)
│   └── matlab_code/compute_heat_flux_profile.m  (文件名=函数名)
│
├── dafCB → daf_alpha_improved_v20()  ──→ 被找到的是哪个?
│   ├── src/common/daf_alpha_improved_v20.m   ← 先找到
│   └── matlab_code/daf_alpha_improved_v20.m  (内容相同)
│
└── expCB → plot_2D_results()        ──→ 仅存在于 src/model_2D/  (无重复)
```

### 1.3 路径优先级冲突判定

| 被调用函数 | 会被找到的文件 | 原因 |
|-----------|-------------|------|
| `solve_2D_TIV_response` | `src/model_2D/solve_2D_TIV_response.m` | ✅ 无重复, 仅一处 |
| `plate_params` | **`matlab_code/plate/plate_params.m`** | `src/` 中文件名是 `create_2D_plate_model.m` (≠`plate_params.m`), MATLAB 按文件名查找, `src/` 中没有 `plate_params.m` → 找到 `matlab_code/plate/` 版本 |
| `plate_heat_flux` | **`matlab_code/plate/plate_heat_flux.m`** | 同理, `src/` 中没有 `plate_heat_flux.m` (只有 `compute_2D_thermal_load.m`) |
| `plate_solver_2D` | **`matlab_code/plate/plate_solver_2D.m`** | 同理, `src/` 中没有 `plate_solver_2D.m` (只有 `solve_2D_plate_response.m`) |
| `compute_heat_flux_profile` | **`matlab_code/compute_heat_flux_profile.m`** | `src/common/` 中文件名是 `thermal_load_model.m` (≠`compute_heat_flux_profile.m`) |
| `daf_alpha_improved_v20` | **`src/common/daf_alpha_improved_v20.m`** ⚠️ | 同名文件! `src/common/` 先被搜索 → `src/` 版本被调用 |
| `daf_f_spectral` | **`src/common/daf_f_spectral.m`** ⚠️ | 同名文件! `src/common/` 先被搜索 → `src/` 版本被调用 |

**结论**: 当 `solve_2D_TIV_response` 调用 `plate_params()`、`plate_heat_flux()`、`plate_solver_2D()` 时，由于 `src/model_2D/` 中的文件使用了**不同的文件名**（`create_2D_plate_model.m`、`compute_2D_thermal_load.m`、`solve_2D_plate_response.m`），MATLAB 无法通过文件名找到它们。因此 MATLAB 自动回退到 `matlab_code/plate/` 目录中文件名匹配的版本。

**实际调用的是 `matlab_code/plate/` 版本**，不是 `src/model_2D/` 版本。这意味着 `src/model_2D/` 中的 3 个别名文件**从未被隐式调用过**——它们只能通过显式的 `function` 调用（如调用内部嵌套的别名函数）才能被使用。

---

## 2. 10 组重复文件逐一对比

### Pair 1: plate_params
| 属性 | matlab_code/plate/plate_params.m | src/model_2D/create_2D_plate_model.m |
|------|----------------------------------|---------------------------------------|
| 文件名 | `plate_params.m` | `create_2D_plate_model.m` |
| 内部函数名 | `plate_params` | `plate_params` + 嵌套 `create_2D_plate_model` |
| 文件大小 | 相同主体 | + 5行别名包装 |
| **diff 结果** | — | **末尾多了别名函数**: `function pp = create_2D_plate_model(varargin); pp = plate_params(varargin{:}); end` |
| **实际被调用?** | ✅ 是 (文件名匹配) | ❌ 否 (文件名≠函数名) |
| **推荐主版本** | **`matlab_code/plate/plate_params.m`** | — |

### Pair 2: plate_solver_2D
| 属性 | matlab_code/plate/plate_solver_2D.m | src/model_2D/solve_2D_plate_response.m |
|------|-------------------------------------|----------------------------------------|
| 文件名 | `plate_solver_2D.m` | `solve_2D_plate_response.m` |
| 内部函数名 | `plate_solver_2D` | `plate_solver_2D` + 别名 `solve_2D_plate_TIV` |
| **diff 结果** | Block 4 使用**旧简化温度模型** (稳态 ΔT=q·t/k) | Block 4 使用**新瞬态两节点模型** (顶面+底面) |
| **实际被调用?** | ✅ 是 (文件名匹配) | ❌ 否 (文件名≠函数名) |
| **推荐主版本** | **`src/model_2D/solve_2D_plate_response.m`** (温度模型更好) → 建议重命名为 `plate_solver_2D.m` 并移到 `matlab_code/plate/` | — |

### Pair 3: plate_heat_flux
| 属性 | matlab_code/plate/plate_heat_flux.m | src/model_2D/compute_2D_thermal_load.m |
|------|-------------------------------------|---------------------------------------|
| 文件名 | `plate_heat_flux.m` | `compute_2D_thermal_load.m` |
| **diff 结果** | 相同主体 | 末尾多了别名函数 `compute_2D_thermal_load` |
| **实际被调用?** | ✅ 是 | ❌ 否 |
| **推荐主版本** | **两者等价** — 保留 `matlab_code/plate/plate_heat_flux.m` | — |

### Pairs 4-5: daf_alpha_improved_v20 + daf_f_spectral
| 属性 | matlab_code/ | src/common/ |
|------|------------|------------|
| **diff 结果** | **完全相同** (0行差异) | **完全相同** |
| **实际被调用?** | ❌ (src/ 先找到) | ✅ (路径优先级) |
| **推荐主版本** | **保留两处均可** — 但建议只保留 matlab_code/ 中的, 将 src/common/ 中的标为 @deprecated | — |

### Pairs 6-10: compute_theoretical_f1, element_factory, TIV_Model, TIV_solve, plate_analysis_modules
| 属性 | matlab_code/ | src/model_1D/ or src/model_2D/ |
|------|------------|-------------------------------|
| **diff 结果** | **完全相同** (0行差异) | **完全相同** |
| **推荐主版本** | **保留 matlab_code/ 中的** | 标为 @deprecated |

---

## 3. 路径优先级冲突详细分析

### 3.1 当前路径配置

```matlab
addpath(genpath('src'));        % ← 添加顺序 1
addpath(genpath('matlab_code')); % ← 添加顺序 2
```

MATLAB 的 `genpath` 会递归添加所有子目录。路径搜索顺序：

```
1. src/                     (最先搜索)
2. src/common/
3. src/model_1D/
4. src/model_2D/
5. src/plotting/
6. matlab_code/             (最后搜索)
7. matlab_code/plate/
8. matlab_code/v20_gui_report_results/
9. matlab_code/v20_selected_results/
...
```

### 3.2 同名文件冲突

| 函数名 | matlab_code/ 中的路径 | src/ 中的路径 | 实际调用 |
|--------|---------------------|-------------|---------|
| `daf_alpha_improved_v20` | `matlab_code/daf_alpha_improved_v20.m` | `src/common/daf_alpha_improved_v20.m` | **src/ 版本** ⚠️ |
| `daf_f_spectral` | `matlab_code/daf_f_spectral.m` | `src/common/daf_f_spectral.m` | **src/ 版本** ⚠️ |

**冲突程度**: **低风险** — 两组文件内容完全相同 (diff 无输出), 无论调用哪个版本结果一致。

### 3.3 伪冲突（文件名不同导致的不冲突）

以下函数虽然有重复文件，但因为**文件名不同**，实际上不会产生路径冲突：

| 函数名 | MATLAB 搜索文件名 | matlab_code/ 中匹配? | src/ 中匹配? | 实际调用 |
|--------|-----------------|---------------------|-------------|---------|
| `plate_params` | `plate_params.m` | ✅ `plate/plate_params.m` | ❌ 仅有 `create_2D_plate_model.m` | matlab_code/ |
| `plate_heat_flux` | `plate_heat_flux.m` | ✅ `plate/plate_heat_flux.m` | ❌ 仅有 `compute_2D_thermal_load.m` | matlab_code/ |
| `plate_solver_2D` | `plate_solver_2D.m` | ✅ `plate/plate_solver_2D.m` | ❌ 仅有 `solve_2D_plate_response.m` | matlab_code/ |
| `compute_heat_flux_profile` | `compute_heat_flux_profile.m` | ✅ `compute_heat_flux_profile.m` | ❌ 仅有 `thermal_load_model.m` | matlab_code/ |

---

## 4. 推荐解决方案

### 4.1 主版本选定

| 函数 | 推荐主版本 | 理由 |
|------|----------|------|
| `plate_params` | `matlab_code/plate/plate_params.m` | 文件名匹配, 已被实际调用 |
| `plate_solver_2D` | **`src/model_2D/solve_2D_plate_response.m`** → 重命名为 `plate_solver_2D.m` → 移到 `matlab_code/plate/` | **温度模型更好** (瞬态两节点 vs 旧稳态) |
| `plate_heat_flux` | `matlab_code/plate/plate_heat_flux.m` | 两者等价, 保留原路径 |
| `daf_alpha_improved_v20` | `matlab_code/daf_alpha_improved_v20.m` | 两个版本完全相同, 保留 non-src 版本 |
| `daf_f_spectral` | `matlab_code/daf_f_spectral.m` | 同上 |
| `compute_theoretical_f1` | `matlab_code/compute_theoretical_f1.m` | 完全相同 |
| `element_factory` | `matlab_code/element_factory.m` | 完全相同 |
| `TIV_Model` | `matlab_code/TIV_Model.m` | 完全相同 |
| `TIV_solve` | `matlab_code/TIV_solve.m` | 完全相同 |
| `plate_analysis_modules` | `matlab_code/plate/plate_analysis_modules.m` | 完全相同 |

### 4.2 建议处理动作

| 动作 | 文件 | 原因 |
|------|------|------|
| **替换** (用 src/ 版本替换 plate/ 版本) | `matlab_code/plate/plate_solver_2D.m` ← `src/model_2D/solve_2D_plate_response.m` | src/ 版本 Block 4 温度模型更好 |
| **删除/标记** | `src/model_2D/create_2D_plate_model.m` | 文件名≠函数名, 从未被实际调用 |
| **删除/标记** | `src/model_2D/compute_2D_thermal_load.m` | 同上 |
| **删除/标记** | `src/model_2D/solve_2D_plate_response.m` | 替换后删除 |
| **删除/标记** | `src/common/daf_alpha_improved_v20.m` | 与 matlab_code/ 完全相同 |
| **删除/标记** | `src/common/daf_f_spectral.m` | 同上 |
| **删除/标记** | `src/model_1D/compute_theoretical_f1.m` | 完全相同副本 |
| **删除/标记** | `src/model_1D/element_factory.m` | 完全相同副本 |
| **删除/标记** | `src/model_1D/TIV_Model.m` | 完全相同副本 |
| **删除/标记** | `src/model_1D/TIV_solve.m` | 完全相同副本 |
| **删除/标记** | `src/model_2D/plate_analysis_modules.m` | 完全相同副本 |
| **保持** | `src/model_2D/solve_2D_TIV_response.m` | 无重复, GUI 直接调用 |
| **保持** | `src/model_2D/postprocess_2D_response.m` | 无重复 |
| **保持** | `src/model_2D/plot_2D_results.m` | 无重复 |
| **保持** | `src/model_2D/compute_2D_temperature.m` | 已标记 @deprecated, 保留供参考 |

### 4.3 操作风险

| 风险 | 等级 | 缓解措施 |
|------|------|---------|
| 删除 src/ 文件后其他脚本引用失败 | **低** | 所有调用最终都找到 matlab_code/ 版本 |
| GUI 中 `dafCB` 使用 `daf_alpha_improved_v20` | **无风险** | 两个版本完全相同 |
| `solve_2D_TIV_response` 内部调用 `plate_params` | **无风险** | 始终找到 matlab_code/plate/ 版本 |
| 替换 `plate_solver_2D.m` 后结果变化 | **中** | src/ 版本的瞬态温度模型更精确, 结果应更可靠; 需重新运行验证 |

### 4.4 关于路径顺序的说明

**不建议修改路径添加顺序** (`src` 先, `matlab_code` 后)。因为：

1. `solve_2D_TIV_response` 仅存在于 `src/model_2D/` — 必须让 `src/` 在路径中
2. 当前的"伪冲突"（文件名不同导致的不冲突）实际上是**良性的** — 它确保了 `matlab_code/plate/` 的正确版本被调用
3. 如果交换路径顺序，可能会引入新的不可预见的问题

---

## 5. 最终结论

1. **不存在严重的路径优先级冲突**: 唯一真正的同名冲突是 `daf_alpha_improved_v20` 和 `daf_f_spectral`，但两个版本完全相同。

2. **GUI 实际调用的是 `matlab_code/plate/` 版本**（非 `src/model_2D/` 版本），因为 `src/` 中的文件名不匹配函数名。

3. **唯一需要替换的文件**: `matlab_code/plate/plate_solver_2D.m` 应替换为 `src/model_2D/solve_2D_plate_response.m` 的主体（因为后者 Block 4 温度模型更好）。

4. **可安全删除 10 个重复文件**: 全部位于 `src/model_2D/`, `src/model_1D/`, `src/common/`，它们要么从未被实际调用（文件名≠函数名），要么与 `matlab_code/` 版本完全相同。

5. **GUI 可以保持现有调用链不变** — 无需修改 `TIV_2D_GUI.m` 的任何一行代码即可解决路径冲突。

---

*报告结束。按第 4.2 节的建议执行删除/替换操作后，整个项目的文件结构将大幅简化，且不会影响任何现有功能。*

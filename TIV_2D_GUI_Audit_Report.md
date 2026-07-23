# 二维结构热致振动 GUI — 系统性勘察报告

> 日期: 2026-06-28 | 状态: 只读分析 | 文件: apps/TIV_2D_GUI.m (287 行)

---

## 一、文件结构说明

```
apps/TIV_2D_GUI.m  (287 行)
│
├── [主函数] TIV_2D_GUI()           ← 唯一入口, 创建 uifigure
│   ├── mainGrid (1×2)              ← 左 400px / 右 auto
│   ├── leftPanel (Scrollable)      ← 参数输入
│   ├── rightPanel                  ← 5 Tabs 结果
│   └── 嵌套函数:
│       ├── runCB(@runCB)           ← Run 按钮回调
│       ├── expCB(@expCB)           ← Export 回调
│       ├── showAll(R)              ← 显示更新 (所有 Tabs)
│       └── buildParams()           ← 参数收集
│
├── [外部工具函数] (文件末尾)
│   ├── addSec()                    ← 参数分组标题
│   ├── addRow()                    ← 标签+输入框行
│   └── iif2()                      ← 三元运算符
│
└── [后端调用链]
    solve_2D_TIV_response(params)    ← src/model_2D/
      ├── plate_heat_flux()         ← compute_2D_thermal_load.m
      ├── plate_solver_2D()         ← solve_2D_plate_response.m
      │     ├── Block 4: 瞬态板厚温度
      │     ├── Block 5: 梁网格 + Newmark
      │     └── Block 6: FFT
      └── postprocess_2D_response() ← FFT + 位移分解
```

---

## 二、左侧参数板块清单

| # | 板块 | 控件数 | 默认值 | 单位 | 对应 params 字段 |
|---|------|--------|--------|------|-----------------|
| 1 | Geometry | Lx, Ly, h, nx, ny + BC dropdown | 3.7, 2.5, 2.0mm, 16, 10 | m, mm | params.geometry.* |
| 2 | Material | E, ρ, ν, α, k, c, ε, ζ | Al: 70GPa, 2700... | SI | params.material.* |
| 3 | Heat Flux | mode, I_max, τ_r, Sun θ, T₀ | step, 1350, 0.01, 60°, 293K | W/m², s, °, K | params.thermal.* |
| 4 | Solver | dt, t_end, Coupled checkbox | 0.01, 50, true | s | params.solver.* |
| 5 | Controls | Run + Export (2 按钮) | — | — | — |
| 6 | Status | 1 label | "Ready." | — | — |

### 缺失板块 (与一维 GUI 对比)

| 缺失板块 | 一维对应 |
|----------|---------|
| ❌ Gravity parameters | `gravityPanel` |
| ❌ Observation Points | (一维也缺, 硬编码) |
| ❌ Sun angle analysis | `sunAnglePanel` |
| ❌ Temperature study | `tempStudyPanel` |
| ❌ Heat rate study | `heatRatePanel` |
| ❌ DAF-α entry | `dafAlphaBtn` |
| ❌ Multi-model buttons | 一维有 12 个按钮 |
| ❌ 导出量显示 (A, D, DOF) | `areaDisplay`, `inertiaDisplay` |

---

## 三、右侧结果页签清单

| # | Tab | Axes | 显示内容 | 数据来源 |
|---|-----|------|---------|----------|
| 1 | **Overview** | 3 axes + text | q(t), w(t), T(t) + 指标 | R.time, R.q_t, R.W_field, R.T_field ✅ |
| 2 | **Time History** | 2 axes | 位移时程 + total/qs/dyn 分解 | R.W_field ✅ |
| 3 | **Field Contour** | 2 axes | w(x,y,t_end), T(x,y,t_end) surf | R.W_field(:,end), R.T_field(:,end) ✅ |
| 4 | **FFT** | 1 axes | 频谱 area + 主频标注 | R.fft_freq, R.fft_amplitude ✅ |
| 5 | **Report** | text | 验证报告 | R.summary + 解析公式 ✅ |

### 缺失 Tab (与一维 GUI 对比)

| 缺失 Tab | 一维对应 | 重要性 |
|----------|---------|--------|
| ❌ 热流分析 | Tab 3: 热流变化分析 (dI/dt) | 中 |
| ❌ 温度云图独立 | Tab 4 部分 (一维无, 二维特有) | — |
| ❌ 多模型对比 | Tab 16: 四类模式对比 | 高 |
| ❌ 入射角影响 | Tab 9: 入射角影响分析 | 高 |
| ❌ 边界条件影响 | (一维无) | 中 |
| ❌ 重力效应 | Tab 7: 重力效应对比 | 低 |
| ❌ DAF-α | Tab 13: DAF-alpha 准则 | 高 |
| ❌ 频域能量 | Tab 14: 频域能量分析 | 中 |
| ❌ 参数敏感性 | Tab 12: 热流变化率影响 | 中 |
| ❌ 数据表格 | Tab 10: 数据结果 (uitable) | 低 |

---

## 四、GUI 控件—参数变量—后端字段对应表

| GUI 控件变量 | GUI 标签 | 默认值 | 后端字段 |
|-------------|---------|--------|----------|
| `LxE` | Lx (m) | 3.7 | `params.geometry.Lx` |
| `LyE` | Ly (m) | 2.5 | `params.geometry.Ly` |
| `hE` | h (mm) | 2.0 | `params.geometry.h` (×1e-3) |
| `nxE` | nx | 16 | `params.geometry.nx` |
| `nyE` | ny | 10 | `params.geometry.ny` |
| `bcD` | BC | cantilever | `params.geometry.BC` |
| `EE` | E (GPa) | 70 | `params.material.E` (×1e9) |
| `rE` | ρ (kg/m³) | 2700 | `params.material.rho` |
| `nE` | ν | 0.33 | `params.material.nu` |
| `aE` | α (/K) | 23.6e-6 | `params.material.alpha` |
| `kE` | k (W/m·K) | 237 | `params.material.k` |
| `cE` | c (J/kg·K) | 900 | `params.material.c` |
| `epE` | ε | 0.1 | `params.material.epsilon` |
| `zE` | ζ | 0.02 | `params.material.zeta` |
| `hfD` | Mode | step | `params.thermal.heat_mode` |
| `imE` | I_max (W/m²) | 1350 | `params.thermal.I_max` |
| `trE` | τ_r (s) | 0.01 | `params.thermal.tau_r` |
| `saE` | Sun θ (°) | 60 | `params.thermal.sun_angle` |
| `t0E` | T₀ (K) | 293 | `params.thermal.T0` |
| `dtE` | dt (s) | 0.01 | `params.solver.dt` |
| `teE` | t_end (s) | 50 | `params.solver.t_end` |
| `cpC` | Coupled | true | `params.solver.coupled` |

---

## 五、按钮回调—后端函数—输出结果对应表

| 按钮 | 回调 | 调用的后端 | 输出位置 |
|------|------|-----------|----------|
| ▶ Run Analysis | `runCB` | `solve_2D_TIV_response(p)` | `store.R` → `showAll(R)` → 5 Tabs |
| 💾 Export | `expCB` | `plot_2D_results(store.R, d)` | `results/2D_plate/` |

---

## 六、当前存在问题清单

### P0: 功能严重不足 (4 个按钮 → 应为 8+ 个)

| 缺少的按钮 | 需要的后端 action |
|-----------|------------------|
| Multi-Model Compare | `solve_2D_TIV_response` ×4 (不同热流) |
| Angle Sweep | `solve_2D_TIV_response` ×7 (不同角度) |
| DAF-α Scan | `daf_alpha_improved_v20()` |
| BC Compare | `solve_2D_TIV_response` ×3 (不同 BC) |
| Preview | 解析公式 (f1, τ_th, B₀) |
| Clear | cla all axes |

### P1: 结果 Tabs 不足 (5 个 → 应为 8+ 个)

缺少: 多模型对比 Tab, 入射角 Tab, DAF-α Tab, 数据表格 Tab

### P2: 无观测点选择

GUI 假设 corner/center 存在但不让用户选择。当前从网格直接计算索引，对大网格可能错误。

### P3: 无参数合法性反馈

例如 h(mm) 输入 0 → 后端出错，但 GUI 无预先检查。

### P4: 无导出量实时更新

一维 GUI 在参数变化时自动更新 A, I, D, G, DOF 等导出量。二维 GUI 无此功能。

### P5: 面板无颜色区分

一维 GUI 使用蓝/绿/红/黄四色面板。二维仅用灰色文本分隔。

### P6: 期刊图片风格部分达标

| 检查项 | 状态 |
|--------|------|
| Times New Roman | ✅ |
| grid off | ✅ |
| TickDir in | ✅ |
| Box on | ✅ |
| 坐标标签括号格式 | ⚠️ 部分 (Overview ylabel 仅有 'W/m²', 'mm', 缺完整格式) |
| colorbar 存在 | ✅ |
| 600 DPI 导出 | ⚠️ 仅 Export 按钮支持, 无独立图片导出 |
| summary_report.txt | ✅ (通过 Export 按钮) |

---

## 七、功能完整性判定

### ✅ 真实可用

| 功能 | 验证 |
|------|------|
| solve_2D_TIV_response 完整调用链 | ✅ |
| 所有 result 字段 (19 个) | ✅ |
| 5 个 Tab 全部使用真实数据 | ✅ (无 mock data) |
| Export 导出 CSV + 图片 | ✅ |
| TNR 期刊字体 | ✅ |
| 参数→后端正确传递 | ✅ |
| 1D 代码未被破坏 | ✅ |

### ⚠️ 界面存在但后端不完整

| 功能 | 问题 |
|------|------|
| 多模型对比 | 无按钮, 无 Tab |
| 入射角扫描 | 无按钮, 无 Tab |
| DAF-α | 无按钮, 无 Tab |
| BC 对比 | 无按钮, 无 Tab |
| Preview | 无按钮 |

### ❌ 不满足期刊要求

| 项目 | 现状 | 应改为 |
|------|------|--------|
| Overview ylabel | 'W/m²', 'mm', 'K' | 'Heat Flux (W/m²)', 'Displacement (mm)', 'Temperature (K)' |
| Time History ylabel | 'Displacement (mm)' | ✅ 已有, 但其他 Tab 部分缺单位 |
| 导出图片独立命名 | 仅在 Export 时统一导出 | 应每个 Tab 可独立导出 |
| 图号标注 | 无 | 应标 (a), (b) 或 Fig.1 |

---

## 八、详细优化计划

### Phase 1: 补齐核心功能 (P0)

| # | 行动 | 新增按钮 | 新增 Tab |
|---|------|---------|----------|
| 1.1 | 添加 Preview 按钮 + 回调 | 1 | 1 (text) |
| 1.2 | 添加 Multi-Model 按钮 | 1 | 1 |
| 1.3 | 添加 BC Compare 按钮 | 1 | 1 |
| 1.4 | 添加 DAF-α 按钮 | 1 | 1 |
| 1.5 | 添加 Clear 按钮 | 1 | 0 |

### Phase 2: 改进界面 (P1-P5)

| # | 行动 |
|---|------|
| 2.1 | 面板添加颜色 (蓝/绿/红/黄) |
| 2.2 | 添加导出量实时更新 (A, D, DOF, f1_est, B₀) |
| 2.3 | 添加观测点选择 (center/corner/mid/custom) |
| 2.4 | 添加参数合法性预检查 |

### Phase 3: 期刊规范 (P6)

| # | 行动 |
|---|------|
| 3.1 | 统一所有 ylabel 为括号格式 'Quantity (Unit)' |
| 3.2 | 添加独立图片导出 (每个 Tab → PNG/TIF) |
| 3.3 | 添加图号标注 |

**预计新增代码**: ~200 行 (按钮+回调+显示), 不修改后端。

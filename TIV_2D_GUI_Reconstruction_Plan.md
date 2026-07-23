# 二维板 TIV GUI 重构方案 — 与一维 GUI 系统性对比分析

> 版本: v1.0 | 日期: 2026-06-27 | 状态: 分析报告 (本轮不修改代码)

---

## 1. 一维 GUI 架构全景

### 1.1 界面布局

```
┌─ ThermalResponseAnalysisSystem_v20 (1700×980) ───────────────────┐
│ Left Panel (500px)                  │ Right Panel (1170px)       │
│                                     │  uitabgroup (17 Tabs)      │
│ [几何参数]    L, d, t, ne, Mt, Jt  │                             │
│ [力学参数]    E, ρ, ν, μ          │ Tab 1:  时间-位移响应 (3 axes)│
│ [热学参数]    c, k, α, ε, T₀      │ Tab 2:  响应类型对比 (3 axes)│
│ [热流渐变]    mode, Imax, τr,      │ Tab 3:  热流变化分析 (2 axes)│
│               cyclic, orbit        │ Tab 4:  动静态位移分析 (3 ax)│
│ [重力参数]    checkbox, g, dir    │ Tab 5:  频率分析 (3 axes)    │
│ [分析设置]    type, coupled,       │ Tab 6:  入射角分析 (2 axes)  │
│               dt, t_end, sun vec   │ Tab 7:  重力效应对比 (3 axes)│
│ [入射角扫描]  范围, 步长, 按钮     │ Tab 8:  热颤振分析 (3 axes)  │
│                                     │ Tab 9:  入射角影响 (4 axes)  │
│ [控制按钮]  ┌──────────────┐       │ Tab 10: 数据结果 (2 tables)  │
│   Row1:     │开始│重力│响应│导出│清除│预览│                      │
│   Row2:     │环境温度│热流率│DAF-α│三区间│                      │
│   Row3:     │瞬态对比│四类对比│四类频率│                        │
│             └──────────────┘       │ Tab 11: 环境温度影响 (3 axes) │
│                                     │ Tab 12: 热流变化率 (3 axes)  │
│ [状态]      state text             │ Tab 13: DAF-alpha (3 axes)   │
│                                     │ Tab 14: 频域能量 (4 axes)    │
│                                     │ Tab 15: 瞬态模式对比 (3 axes)│
│                                     │ Tab 16: 四类模式对比 (2 axes)│
│                                     │ Tab 17: 四类频率对比 (2 axes)│
└─────────────────────────────────────┴─────────────────────────────┘
```

### 1.2 关键统计

| 维度 | 数量 |
|------|------|
| 参数子面板 | **8** (几何/力学/热学/热流/重力/分析/入射角/控制) |
| 控制按钮 | **12** (3 排) |
| 结果 Tabs | **17** |
| 坐标轴总数 | **~40** |
| 总代码行数 | **~4100** |

### 1.3 一维 GUI 的完整分析链条

```
[参数输入] → [开始计算] → [结果显示]
    │            │
    ├── 重力对比  →  Tab 7
    ├── 响应对比  →  Tab 2
    ├── 环境温度  →  Tab 11
    ├── 热流率    →  Tab 12
    ├── DAF-α     →  Tab 13
    ├── 入射角    →  Tab 6, Tab 9
    ├── 瞬态对比  →  Tab 15
    ├── 四类对比  →  Tab 16
    ├── 四类频率  →  Tab 17
    ├── 三区间FEM  →  Tab 17 (zone validation)
    └── 导出TXT   →  文件系统
```

---

## 2. 二维 GUI 当前状态

### 2.1 界面布局

```
┌─ TIV_2D_GUI (1750×950) ──────────────────────────────────────────┐
│ Left Panel (480px, scroll)           │ Right Panel (6 Tabs)       │
│                                      │                            │
│ ── Geometry ── (内联标题, 无面板)    │ Tab1: Displacement (2 axes)│
│ ── Material ──                       │ Tab2: Contour (2 axes)     │
│ ── Heat Flux ──                      │ Tab3: FFT (1 axes)        │
│ ── Solver ──                         │ Tab4: Temperature (1 axes) │
│ ── Obs Points ──                     │ Tab5: Data (1 table)      │
│                                      │ Tab6: Multi-Model (1 axes) │
│ [Run] [Preview] [Export] [Clear]     │                            │
│ [Status]                             │                            │
└──────────────────────────────────────┴────────────────────────────┘
```

### 2.2 关键统计

| 维度 | 2D GUI | 1D GUI | 差距 |
|------|--------|--------|------|
| 参数子面板 | **0** (内联文本分隔) | **8** | -8 |
| 控制按钮 | **4** | **12** | -8 |
| 结果 Tabs | **6** | **17** | -11 |
| 坐标轴总数 | **8** | **~40** | -32 |

---

## 3. 系统性差距分析

### 3.1 界面美观性

| 问题 | 1D 做法 | 2D 现状 |
|------|---------|---------|
| 参数分区 | `uipanel` 嵌套, 每个面板有 `Title` + `BackgroundColor` | **无面板**, 仅用 `── text ──` 分隔 |
| 颜色层次 | 几何=蓝底, 力学=绿底, 热学=红底, 热流=黄底 | **全白底**, 无颜色区分 |
| 标题截断 | 面板 Title 自适应 | `── Heat Flux / 热流模型 ──` 在窄列中被截断 |
| 控件对齐 | 标签+输入框对齐 (`Position` 精确定位) | `uigridlayout` 两列, 标签右对齐但有溢出 |
| 字体层次 | Title 11pt bold, 标签 10pt bold | 标签 10pt 无 bold, 缺乏层次 |

### 3.2 参数分区逻辑

| 缺失面板 | 1D 对应 | 二维是否需要 |
|----------|---------|-------------|
| 重力参数 | `gravityPanel` — checkbox + g + 方向 | ✅ 需要 (板受重力影响) |
| 分析设置 | `analysisPanel` — 分析类型 + 耦合/非耦合 + dt + t_end + 太阳向量 | ⚠️ 部分有 (缺分析类型选择) |
| 环境温度影响 | `tempStudyPanel` — 多温度对比 | ✅ 需要 |
| 热流变化率 | `heatRatePanel` — 多 τ_r 对比 | ✅ 需要 |
| DAF-α 入口 | `dafAlphaBtn` — 按钮+参数 | ✅ 需要 |
| 入射角扫描 | `angleSweepPanel` — 范围+步长+按钮 | ✅ 需要 |

### 3.3 结果页签数量

**一维有 17 个 Tab，二维仅有 6 个。缺失的 11 个 Tab:**

| 缺失 Tab | 1D Tab 名称 | 二维对应内容 |
|----------|------------|-------------|
| ❌ 热流变化分析 | Tab 3: 热流变化分析 | 热流时程 + dI/dt |
| ❌ 动静态位移分解 | Tab 4: 动静态位移分析 | qs vs dyn 分解 (板关键!) |
| ❌ 频率稳定性 | Tab 5 子图: 频率-时间 | f(t) 随时间变化 |
| ❌ 响应类型对比 | Tab 2: 响应类型对比 | 热变形 vs 热致振动 vs 热颤振 |
| ❌ 重力效应 | Tab 7: 重力效应对比 | 含/不含重力对比 |
| ❌ 入射角影响 | Tab 9: 入射角影响分析 | θ=0°~90° 扫描 |
| ❌ 环境温度 | Tab 11: 环境温度影响 | T₀=293/173/50K |
| ❌ 热流变化率 | Tab 12: 热流变化率影响 | τ_r 扫描 |
| ❌ DAF-α | Tab 13: DAF-alpha 准则 | DAF vs α 双图 |
| ❌ 频域能量 | Tab 14: 频域能量分析 | \|Q\|·\|H\|·\|R\| 传递链 |
| ❌ 热颤振 | Tab 8: 热颤振分析 | 振幅包络+相位 |

### 3.4 绘图区布局

| 问题 | 1D 做法 | 2D 现状 |
|------|---------|------|
| 信息密度 | 每 Tab 2-4 个 axes, 紧凑排列 | 每 Tab 1-2 个 axes, 大片空白 |
| 子图关系 | 主图+局部放大+温度 (三图联动) | 孤立单图 |
| 颜色/线型 | 期刊标准, Times New Roman | ✅ 已继承 |

### 3.5 功能按钮

**一维 12 个按钮, 二维仅 4 个。缺失:**

| 缺失按钮 | 功能 |
|----------|------|
| 重力对比 | 含/不含重力对比 |
| 响应对比 | 热变形 vs 热致振动 vs 热颤振 |
| 环境温度影响 | T₀ 多值扫描 |
| 热流变化率影响 | τ_r 多值扫描 |
| DAF-α 扫描 | 解析计算 DAF-α 曲线 |
| 入射角扫描 | θ=0°~90° 参数扫描 |
| 四类模式对比 | step/linear/sine/exp 对比 |
| 参数预览 | 快速估算 f1, τth, B₀ |

### 3.6 结果分析深度

| 维度 | 1D | 2D |
|------|----|----|
| 位移概念区分 | qs / dyn / total 三概念明确 | 有输出, 但**缺动静态分解图** |
| 频率分析 | FFT + 峰值检测 + 频率漂移 | 仅有 FFT |
| 参数影响 | 温度/热流率/入射角 三维参数扫描 | **无** |
| 模型验证 | 三区间 FEM 验证 | **无** |

### 3.7 数据导出能力

| 能力 | 1D | 2D |
|------|----|----|
| TXT 导出 | ✅ `exportTxtCallback` | ❌ |
| CSV 时间序列 | ✅ | ✅ |
| 矢量图导出 | ✅ `embedExportButton` | ❌ |
| 汇总报告 | ❌ (仅表格) | ✅ `summary_report.txt` |

### 3.8 二维结构特性利用不足

二维板结构的关键物理特征在当前 GUI 中未充分展示:

| 二维特有特征 | 当前展示 | 应该展示 |
|-------------|---------|---------|
| 温度场空间分布 | ✅ 云图 | ✅ 云图 + **剖面线** (沿 x 和 y) |
| 位移场空间分布 | ✅ 云图 | ✅ 云图 + **最大位移区域标注** |
| 双向弯曲 | ❌ | **x 和 y 方向挠度分别展示** |
| 边界条件影响 | ❌ | **4 种 BC 对比图** (同一板, 不同 BC) |
| 角点/边中点/中心点差异 | ✅ 时程曲线 | ✅ + **变形动画** |
| 板厚方向温差 | ❌ | **T_diff(x,y) 云图** |
| 热弯矩分布 | ❌ | **M_th(x,y) 云图** |

---

## 4. 二维 GUI 重构方案

### 4.1 推荐界面布局

```
┌─ Plate TIV Analysis System v2.0 (1750×960) ──────────────────────┐
│ Left Panel (500px)                      │ Right Panel (1190px)    │
│                                         │  uitabgroup              │
│ ┌─ [Geometry] ──────────────────────┐  │                          │
│ │ Lx, Ly, h, nx, ny, BC dropdown    │  │ Tab 1:  位移时程+云图     │
│ │ [A=...], [D=...] (导出量显示)     │  │ Tab 2:  温度云图+时程     │
│ └───────────────────────────────────┘  │ Tab 3:  动静态位移分解   │
│ ┌─ [Material] ──────────────────────┐  │ Tab 4:  FFT 频谱分析     │
│ │ E, ρ, ν, α (两列)                │  │ Tab 5:  多模型位移对比    │
│ │ k, c, ε, ζ (两列)                │  │ Tab 6:  多模型热流对比    │
│ │ [G=...] (导出量)                  │  │ Tab 7:  DAF-α 扫描分析   │
│ └───────────────────────────────────┘  │ Tab 8:  入射角影响分析    │
│ ┌─ [Thermal / Heat Flux] ───────────┐  │ Tab 9:  重力效应对比      │
│ │ mode, I_max, τ_r, sun_angle       │  │ Tab 10: 边界条件对比      │
│ │ cyclic checkbox + orbit period    │  │ Tab 11: 频域能量分析      │
│ └───────────────────────────────────┘  │ Tab 12: 温度变化率影响    │
│ ┌─ [Solver] ────────────────────────┐  │ Tab 13: 数据结果+报告     │
│ │ dt, t_end, T₀                     │  │                          │
│ │ Coupled / Uncoupled               │  │                          │
│ │ Gravity checkbox + g              │  │                          │
│ └───────────────────────────────────┘  │                          │
│ ┌─ [Observation Points] ────────────┐  │                          │
│ │ Center □  Corner □  Mid-edge □   │  │                          │
│ │ Custom: [x1,y1; x2,y2]            │  │                          │
│ └───────────────────────────────────┘  │                          │
│ ┌─ [Control] ───────────────────────┐  │                          │
│ │ Row1: [▶ Run] [📋 Preview]        │  │                          │
│ │ Row2: [Multi-Model] [Angle Sweep] │  │                          │
│ │ Row3: [DAF-α Scan] [Gravity Comp] │  │                          │
│ │ Row4: [BC Compare] [Freq Domain]  │  │                          │
│ │ Row5: [Export All] [Clear]         │  │                          │
│ └───────────────────────────────────┘  │                          │
│ ┌─ [Status] ────────────────────────┐  │                          │
│ │ Ready. Press ▶ to start.          │  │                          │
│ └───────────────────────────────────┘  │                          │
└───────────────────────────────────────┴──────────────────────────┘
```

### 4.2 左侧参数区: 6 个 uipanel (带颜色)

| # | 面板 | Title | 背景色 | 控件 |
|---|------|-------|--------|------|
| 1 | geoPanel | 几何参数 (Geometry) | `[0.95 0.95 1]` 浅蓝 | Lx, Ly, h, nx, ny, BC |
| 2 | matlPanel | 材料参数 (Material) | `[0.95 1 0.95]` 浅绿 | E, ρ, ν, α, k, c, ε, ζ |
| 3 | thermPanel | 热流参数 (Heat Flux) | `[1 0.95 0.95]` 浅红 | mode, I_max, τ_r, sun_angle, cyclic |
| 4 | solvPanel | 求解设置 (Solver) | `[1 1 0.9]` 浅黄 | dt, t_end, T₀, coupled/uncoupled, gravity |
| 5 | obsPanel | 观测点 (Observe) | `[0.98 0.98 0.98]` 浅灰 | center/corner/mid-edge/custom |
| 6 | btnPanel | 操作控制 (Control) | `[0.96 0.96 0.96]` | 10 个按钮 (5 排 × 2 列) |

### 4.3 右侧结果区: 13 个 Tabs

| # | Tab Title | 子图布局 | 显示内容 | 后端数据 |
|---|-----------|---------|---------|----------|
| 1 | **位移时程+云图** | 2×2: (位移时程, 最大位移) / (位移云图, 变形剖面) | w(t) at 3 obs points, w_max(t), w(x,y,t_end) | results.w_center/corner/max, W_field |
| 2 | **温度云图+时程** | 2×2: (温度云图, 温差云图) / (中心温度, 全场最高温度) | T(x,y,t_end), T_diff(x,y,t_end) | T_field, T_diff |
| 3 | **动静态位移分解** | 1×3: (总位移, 准静态, 动态) | qs vs dyn vs total 三图对比 | W_field 分解 |
| 4 | **FFT 频谱** | 1×2: (FFT 频谱, 频率稳定性) | 幅值谱 + f(t) 漂移 | results.fft_freq/amplitude |
| 5 | **多模型位移对比** | 1×2: (位移对比, 热流对比) | 4 模型叠加 | multiModel |
| 6 | **多模型热流对比** | 1×2: (热流时程, dI/dt) | 4 模型热流+变化率 | I_sun, dI/dt |
| 7 | **DAF-α 分析** | 1×2: (DAF vs α, f(α) vs α) | 解析 DAF-α 曲线 | da.DAF_mat, da.f_alpha_mat |
| 8 | **入射角影响** | 1×2: (角度-位移条形图, 角度-频率散点) | θ sweep | angleSweep |
| 9 | **重力效应** | 1×2: (重力对比, 差异曲线) | 含/不含重力 | gravityCompare |
| 10 | **边界条件对比** | 1×2: (4 BC 位移对比, 4 BC 频率对比) | cantilever/simple/clamped/cfcf | BC sweep |
| 11 | **频域能量分析** | 1×3: (\|Q\|, \|H\|, \|R\|) | 传递链 | freqDomain |
| 12 | **温度变化率影响** | 1×2: (不同 T₀, 不同 τ_r) | 参数影响 | paramStudy |
| 13 | **数据结果+报告** | 1×2: (汇总表, 详细文本) | 所有标量结果 | results.summary |

### 4.4 按钮→后端函数映射

| 按钮 | 后端 action | 更新 Tab |
|------|-----------|----------|
| ▶ Run 2D Analysis | `plate_GUI_backend('solve_single')` | 1,2,3,4,13 |
| 📋 Preview | `plate_GUI_backend('preview')` | 13 (text) |
| Multi-Model Compare | `plate_GUI_backend('solve_multimodel')` | 5,6 |
| Angle Sweep | `plate_GUI_backend('angle_sweep')` | 8 |
| DAF-α Scan | `plate_GUI_backend('daf_alpha')` | 7 |
| Gravity Compare | `plate_GUI_backend('gravity_compare')` | 9 |
| BC Compare | `plate_GUI_backend('bc_compare')` | 10 |
| Freq Domain | `plate_GUI_backend('freq_domain')` | 11 |
| Param Study | `plate_GUI_backend('param_study')` | 12 |
| Export All | `plate_GUI_backend('export')` | 文件系统 |

### 4.5 可复用一维模块

| 一维模块 | 二维复用方式 |
|----------|-------------|
| `setJournalStyle(ax)` | **直接复用** — 字体/线宽/颜色 |
| `daf_f_spectral(x, model, xi)` | **直接复用** — 频谱因子 |
| `daf_alpha_improved_v20(params)` | **直接复用** — DAF-α 曲线 |
| `compute_heat_flux_profile(t, params)` | **直接复用** — 热流时间历程 |
| `newmark_step_v16(…)` | **复用** — 通过 `plate_solver_2D` 间接调用 |
| `stable_solve(A, b)` | **复用** — 线性求解 |
| `extract_frequency_high_precision(…)` | **复用** — FFT 分析 |
| `displayFrequencyDomainAnalysis(…)` | **复用** — 频域显示 |
| `embedExportButton(…)` | **复用** — 导出按钮嵌入 |
| `exportTxtCallback` 逻辑 | **复用** — TXT 导出 |
| 面板颜色方案 (蓝/绿/红/黄) | **复用** — 左侧面板配色 |
| 按钮排列 (3 排 × 4 列) | **参考** — 按钮区布局 |

### 4.6 必须为二维单独开发

| 功能 | 原因 |
|------|------|
| `display_temperature_contour()` | 二维特有: surf/contour 云图 |
| `display_displacement_contour()` | 二维特有: 位移场云图 |
| `display_deformation_profile()` | 二维特有: 沿 x/y 方向的剖面线 |
| `display_BC_comparison()` | 二维特有: 4 种边界条件对比 |
| `display_obs_comparison()` | 二维特有: center/corner/mid/custom 多点 |
| `display_max_region()` | 二维特有: 全场最大位移区域标注 |
| `display_T_diff_contour()` | 二维特有: 板厚温差云图 |
| `plate_GUI_backend()` 的 2D actions | 二维特有: angle_sweep, bc_compare, gravity_compare |

---

## 5. 实现优先级

| Phase | 内容 | Tab 增加 | 按钮增加 |
|-------|------|----------|----------|
| **P1** | 面板分区+颜色 (6 uipanel) | 0 | 0 |
| **P2** | 核心 Tab: 位移时程+云图, 温度云图+时程, 动静态分解, FFT, 数据 | 5→8 | 0 |
| **P3** | 分析按钮: Multi-Model, Angle Sweep, DAF-α, Gravity, BC Compare | 8→13 | 4→8 |
| **P4** | 高级 Tab: 频域能量, 参数影响, Freq Domain | 13 | 8→10 |
| **P5** | 导出增强: Export All (汇总图+CSV+TXT), 矢量图 | 13 | 10 |

---

## 6. 总结

二维 GUI 当前处于 MVP 阶段，功能深度约为 1D GUI 的 **35%**（6/17 Tabs, 4/12 按钮, 8/40 axes）。重构后可达 **13 Tabs, 10 按钮, ~30 axes**，功能深度提升至 **~80%**。二维特有的云图/剖面/BC 对比/Boley 空间分布是新增长点，一维的热流分析/DAF-α/频域能量则可直接复用。

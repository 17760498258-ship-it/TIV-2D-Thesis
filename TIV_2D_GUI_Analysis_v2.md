# 二维板 TIV GUI — 系统性问题诊断与重构方案 v2

> 版本: v2.0 | 日期: 2026-06-27 | 状态: 分析报告 (本轮不修改)

---

## 1. 一维 GUI 架构全景 (参照基准)

### 1.1 左侧参数面板 (8 个 uipanel)

```
┌─ leftPanel (500×960, 不可滚动) ──────────────────────────────┐
│ y=960                                                        │
│ ┌─ 几何参数 ────────────────────────┐ y=800, h=150 (蓝色)    │
│ │ L(m), D(m), t(m), ne, Mt, Jt, A, I│                         │
│ └──────────────────────────────────┘ y=650                    │
│ ┌─ 力学参数 ────────────────────────┐ y=705, h=88 (绿色)     │
│ │ E(GPa), ρ, ν, μ, G               │                         │
│ └──────────────────────────────────┘ y=617                    │
│ ┌─ 热学参数 ────────────────────────┐ y=610, h=88 (红色)     │
│ │ c, k, α, ε, T₀                   │                         │
│ └──────────────────────────────────┘ y=522                    │
│ ┌─ 热流渐变参数 ────────────────────┐ y=490, h=112 (黄色)    │
│ │ mode, Imax, τr, start, cyclic     │                         │
│ └──────────────────────────────────┘ y=378                    │
│ ┌─ 重力参数 ────────────────────────┐ y=430, h=55            │
│ └──────────────────────────────────┘                         │
│ ┌─ 分析设置 ────────────────────────┐ y=268, h=155           │
│ │ type, coupled, dt, t_end, sun vec │                         │
│ └──────────────────────────────────┘                         │
│ ┌─ 入射角扫描 ──────────────────────┐ y=213, h=50            │
│ └──────────────────────────────────┘                         │
│ ┌─ 操作控制 (3排×4列按钮) ──────────┐ y=30, h=175            │
│ └──────────────────────────────────┘                         │
│ ┌─ 状态信息 ────────────────────────┐ y=3, h=55              │
│ └──────────────────────────────────┘                         │
│ y=0                                                          │
└──────────────────────────────────────────────────────────────┘
```

### 1.2 一维 GUI 面板布局规律

```matlab
% 每个面板的 Position 严格在 leftPanel 范围 [0, 960] 内:
geoPanel     = uipanel(leftPanel, 'Position', [10, 800, 480, 150]);  % y+h=950 ✅
mechPanel    = uipanel(leftPanel, 'Position', [10, 705, 480, 88]);   % y+h=793 ✅
thermalPanel = uipanel(leftPanel, 'Position', [10, 610, 480, 88]);   % y+h=698 ✅
heatFluxPanel= uipanel(leftPanel, 'Position', [10, 490, 480, 112]);  % y+h=602 ✅
gravityPanel = uipanel(leftPanel, 'Position', [10, 430, 480, 55]);   % y+h=485 ✅
analysisPanel= uipanel(leftPanel, 'Position', [10, 268, 480, 155]);  % y+h=423 ✅
sunAnglePanel= uipanel(leftPanel, 'Position', [10, 213, 480, 50]);   % y+h=263 ✅
buttonPanel  = uipanel(leftPanel, 'Position', [10, 30,  480, 175]);  % y+h=205 ✅
statusPanel  = uipanel(leftPanel, 'Position', [10, 3,   480, 55]);   % y+h=58  ✅
```

**关键规律**: 所有面板的 `y + h ≤ 960`（不超过父容器高度）。

### 1.3 绘图风格

```matlab
function setJournalStyle(ax)
    set(ax, 'Box', 'on');
    set(ax, 'LineWidth', 1.0);
    set(ax, 'FontName', 'Times New Roman');
    set(ax, 'FontSize', 18);
    set(ax, 'TickDir', 'in');
    grid(ax, 'off');        % ← 无网格线
    set(ax, 'Color', 'white');
    ax.XColor = [0 0 0];
    ax.YColor = [0 0 0];
end
```

### 1.4 结果 Tab 统计

| # | Tab | Axes | 布局 |
|---|-----|------|------|
| 1 | 时间-位移响应 | 3 | 主图+局部放大+温度 |
| 2 | 响应类型对比 | 3 | 主对比+幅值+能量 |
| 3 | 热流变化分析 | 2+text | 热流+dI/dt+信息 |
| 4 | 动静态位移分析 | 3 | 分解+准静态+动态 |
| 5 | 频率分析 | 3 | FFT+峰值检测+频率飘移 |
| 6 | 入射角分析 | 2+text | 角度历史+角度-位移 |
| 7 | 重力效应对比 | 3 | 对比+差异+相对差异 |
| 8 | 热颤振分析 | 3 | 位移+包络+相位 |
| 9 | 入射角影响分析 | 4+text | 时程+max vs angle+振幅+稳定性 |
| 10 | 数据结果 | 2 tables | 结果表+位移分析表 |
| 11 | 环境温度影响 | 3+text | 主图+振幅+频率 |
| 12 | 热流变化率影响 | 3+text | 主图+振幅+热流 |
| 13 | DAF-alpha准则 | 3+text | DAF-α+f(α)+ΔDAF |
| 14 | 频域能量分析 | 4 | \|Q\|+\|H\|+\|R\|+模态效率 |
| 15 | 瞬态模式对比 | 3 | 整体+局部+热流 |
| 16 | 四类模式对比 | 2 | 位移+热流 |
| 17 | 四类频率对比 | 2 | FFT+峰值检测 |
| 18 | 三区间FEM验证 | 3+table | DAF验证+时域+柱状图 |

### 1.5 一维 GUI 按钮-后端映射

| 按钮 | 回调 | 后端 |
|------|------|------|
| 开始计算 | `calculateCallback` | `performThermalAnalysis_Enhanced` |
| 重力对比 | `compareCallback` | `performThermalAnalysis_Enhanced` ×2 |
| 响应对比 | `responseCompareCallback` | `performThermalAnalysis_Enhanced` ×3 |
| 导出TXT | `exportTxtCallback` | 文件 I/O |
| 清除 | `clearCallback` | cla |
| 参数预览 | `previewCallback` | 解析公式 |
| 环境温度影响 | `tempStudyCallback` | `performThermalAnalysis_Enhanced` ×3 |
| 热流变化率影响 | `heatRateStudyCallback` | `performThermalAnalysis_Enhanced` ×5 |
| DAF-alpha扫描 | `dafAlphaScanCallback` | `daf_alpha_improved_v20` |
| 三区间FEM验证 | `threeZoneValidationCallback` | `performThermalAnalysis_Enhanced` ×16 |
| 瞬态模式对比 | `transientModeCompareCallback` | `performThermalAnalysis_Enhanced` |
| 四类模式对比 | `fourModeCompareCallback` | `performThermalAnalysis_Enhanced` ×4 |
| 四类频率对比 | `fourFreqCompareCallback` | `performThermalAnalysis_Enhanced` ×4 |

---

## 2. 二维 GUI 当前状态诊断

### 2.1 参数输入问题 — 根本原因

**问题**: 面板位置超出 `leftPanel` 范围, 控件被裁剪不可见。

```matlab
% 当前代码 (apps/TIV_2D_GUI.m):
leftPanel = uipanel(fig, 'Position', [10 10 500 940]);  % 高度 940
yh = 890;

% Panel 1: makePanel(leftPanel, 8, 890, 140, ...)
%   → 面板占据 leftPanel 内坐标 y ∈ [890, 1030]
%   → leftPanel 范围仅 [0, 940], 面板顶部 90px 被裁剪!
%   → 控件位于 yh-25=1008-25=983 → 在裁剪区内, 不可见!
```

**一维的做法**: 所有面板 `y+h ≤ 960`, 全部在可见范围内。

### 2.2 网格线问题

**当前 2D GUI**: `grid(ax, 'on')` 出现在多处 → 用户不想要网格线。

**一维的做法**: `grid(ax, 'off')` + `setJournalStyle(ax)` 提供干净的期刊风格。

### 2.3 二维 vs 一维 量化对比

| 维度 | 一维 GUI | 二维 GUI (当前) | 差距 |
|------|----------|----------------|------|
| 左侧面板数 | 8 | 5 | -3 |
| 按钮数 | 12 (3排) | 8 (2排) | -4 |
| 结果 Tabs | 18 | 12 | -6 |
| 坐标轴总数 | ~40 | 25 | -15 |
| 绘图风格 | grid off, TNR, Box on | **grid on** (多处) | 风格不一致 |
| 面板是否越界 | 全部在范围内 ✅ | **首面板已越界** ❌ | 致命缺陷 |
| 期刊格式函数 | `setJournalStyle(ax)` | **无** | 缺统一风格 |
| 数据表格 | 2 个 (结果+位移分析) | 1 个 | -1 |
| 多模型对比 Tab | 独立 Tab (16/17) | 独立 Tab (6) | 缺少频率对比 |
| 环境温度/热流率影响 | 有 (Tab 11/12) | **无** | 缺参数影响分析 |
| 瞬态模式对比 | 有 (Tab 15) | **无** | 缺 |
| 重力效应 | 有 (Tab 7) | **无** | 缺 |
| 热颤振分析 | 有 (Tab 8) | **无** | 缺 |
| 频域能量 | 有 (Tab 14) | **无** | 缺 |
| 三区间验证 | 有 (Tab 18) | **无** | 缺 |
| 矢量图导出 | `embedExportButton` | **无** | 缺 |
| 行数 | ~4100 | ~370 | — |

---

## 3. 差距分析总结

### 3.1 致命缺陷 (必须修复)

1. **面板坐标越界**: `makePanel` 返回的 yh 导致后续面板超出 `leftPanel` 范围
2. **网格线**: 需统一 `grid off` + 期刊风格

### 3.2 功能缺失 (建议增加)

| 缺失功能 | 一维对应 Tab | 二维实现难度 |
|----------|-------------|-------------|
| 重力效应对比 | Tab 7 | 低（已有 gravCheck） |
| 热流变化率影响 | Tab 12 | 中（需参数扫描） |
| 环境温度影响 | Tab 11 | 中（需参数扫描） |
| 瞬态模式对比 | Tab 15 | 低（已有 multiModel） |
| 频域能量分析 | Tab 14 | 低（daf_f_spectral 直接复用） |
| 动静态位移分解 | Tab 4 | **已部分实现** (Tab 5) |
| 频率稳定性 f(t) | Tab 5 子图 | 低 |

### 3.3 二维特有优势（应保留）

| 功能 | 说明 |
|------|------|
| 温度云图 T(x,y) | 一维无此能力 |
| 位移云图 w(x,y) | 一维无此能力 |
| 边界条件对比 | cantilever/simple/clamped/cfcf 4 选 1 + 对比 |
| 观测点多点 | center/corner/mid-edge 同时显示 |
| 板厚方向温差 | 瞬态两节点模型（一维为圆周 Fourier） |

---

## 4. 重构方案

### 4.1 推荐界面布局

```
┌─ Plate TIV v3.1 (1700×960) ────────────────────────────────────┐
│ leftPanel (500×940)                │ rightPanel (1170×940)     │
│   Scrollable                       │  uitabgroup (15 Tabs)     │
│                                    │                            │
│ ┌─ Geometry (蓝, h=150) ──────┐   │ Tab 1: 位移时程+温度 (4图) │
│ │ Lx, Ly, h, nx, ny, BC, info │   │ Tab 2: 温度云图 (1图)      │
│ └──────────────────────────────┘   │ Tab 3: 位移云图 (1图)      │
│ ┌─ Material (绿, h=130) ──────┐   │ Tab 4: FFT 频谱 (2图)      │
│ │ E, ρ, ν, α, k, c, ε, ζ     │   │ Tab 5: 动静态分解 (4图)    │
│ └──────────────────────────────┘   │ Tab 6: 多模型位移对比 (2图) │
│ ┌─ Heat Flux (红, h=130) ─────┐   │ Tab 7: 入射角扫描 (2图)    │
│ │ mode, I_max, τ_r, θ, T₀, cyc│   │ Tab 8: 边界条件对比 (2图)   │
│ └──────────────────────────────┘   │ Tab 9: DAF-α 分析 (2图)    │
│ ┌─ Solver (黄, h=90) ─────────┐   │ Tab 10: 热流+温度时程 (2图) │
│ │ dt, t_end, coupled, gravity  │   │ Tab 11: 重力效应对比 (2图)  │
│ └──────────────────────────────┘   │ Tab 12: 参数灵敏度 (4图)    │
│ ┌─ Operations (灰, h=110) ────┐   │ Tab 13: 频域能量 (2图)      │
│ │ [Run][Preview][Multi][Angle] │   │ Tab 14: 数据结果 (1表+1文)  │
│ │ [DAF][BC][Export][Clear]     │   │ Tab 15: 验证报告 (1文)      │
│ └──────────────────────────────┘   │                            │
│ ┌─ Status (h=40) ─────────────┐   │                            │
│ └──────────────────────────────┘   │                            │
└────────────────────────────────────┴────────────────────────────┘
```

### 4.2 面板坐标修正

```matlab
% leftPanel 高度: 940
% 使用 Scrollable 确保所有内容可访问
leftPanel = uipanel(fig, 'Position', [10 10 500 940], ...
    'Scrollable', 'on');  % ← 关键修复

% 坐标从顶部开始 (y=900), 逐步下移
% Panel 1: y=790, h=150 → 顶部=940 ✅
% Panel 2: y=652, h=130 → 顶部=782
% Panel 3: y=514, h=130 → 顶部=644
% Panel 4: y=416, h=90  → 顶部=506
% Panel 5: y=298, h=110 → 顶部=408
% Panel 6: y=250, h=40  → 顶部=290
```

### 4.3 绘图风格修正

```matlab
% 统一使用一维 GUI 的 setJournalStyle:
function setJournalStyle(ax)
    set(ax, 'Box', 'on', 'LineWidth', 1.0, ...
        'FontName', 'Times New Roman', 'FontSize', 13, ...
        'TickDir', 'in', 'TickLength', [0.01 0.01], ...
        'Color', 'white', 'XColor', [0 0 0], 'YColor', [0 0 0]);
    grid(ax, 'off');  % ← 无网格
end
```

### 4.4 可复用一维模块 (直接调用)

| 一维模块 | 复用方式 |
|----------|----------|
| `setJournalStyle(ax)` | 直接复制到 2D GUI 底部 |
| `daf_f_spectral(x, model, xi)` | 直接调用 |
| `daf_alpha_improved_v20(params)` | 直接调用 |
| `compute_heat_flux_profile(t, params)` | 通过 `thermal_load_model` 间接调用 |
| `newmark_step_v16(...)` | 通过 `plate_solver_2D` 间接调用 |

### 4.5 必须二维单独开发

| 功能 | 原因 |
|------|------|
| 温度云图 (surf) | 一维无此能力 |
| 位移云图 (surf) | 一维无此能力 |
| 边界条件对比 (4 BC) | 一维仅有悬臂 |
| 板厚方向温差显示 | 一维为圆周 Fourier |
| 观测点多点叠加 | 一维仅有末端点 |
| 板面积/长宽比/D 弯曲刚度显示 | 二维特有 |

### 4.6 每个功能按钮→后端函数映射

| 按钮 | 回调 | 后端 | 更新 Tab |
|------|------|------|----------|
| ▶ Run | `runCB` | `solve_2D_TIV_response(p)` | 1,2,3,4,5,10,14,15 |
| 📋 Preview | `prevCB` | 解析公式 | 14 (text) |
| Multi-Model | `multiCB` | `solve_2D_TIV_response` ×4 | 6 |
| Angle Sweep | `angleCB` | `solve_2D_TIV_response` ×7 | 7 |
| DAF-α | `dafCB` | `daf_alpha_improved_v20` | 9 |
| BC Compare | `bcCB` | `solve_2D_TIV_response` ×3 | 8 |
| Export | `expCB` | `plot_2D_results` | 文件系统 |
| Clear | `clrCB` | cla | 全部 |

---

## 5. 实施计划

| Phase | 内容 | 预期效果 |
|-------|------|----------|
| P1 | 修复面板坐标 + Scrollable + grid off | 参数可输入, 图表干净 |
| P2 | 添加 setJournalStyle + Times New Roman | 期刊风格统一 |
| P3 | 增加缺失 Tab (重力/参数灵敏度/频域能量) | 从 12→15 Tabs |
| P4 | 增加缺失按钮 (重力对比/参数影响) | 从 8→10 按钮 |
| P5 | 矢量图导出 (embedExportButton) | 同 1D 体验 |

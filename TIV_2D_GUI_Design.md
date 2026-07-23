# 二维板结构热致振动分析 GUI — 架构设计

> 版本: v1.0 | 日期: 2026-06-27 | 状态: 架构设计 (本轮不实现)
> 参考: 一维 GUI `ThermalResponseAnalysisSystem_v20.m` (~4000行, 单体架构)
> 原则: 前端/后端严格分离, 核心计算不写死在 GUI 回调中

---

## 1. 一维 GUI 架构分析 (现有)

### 1.1 架构总结

```
ThermalResponseAnalysisSystem_v20()  ← 单体函数 (~4000行)
│
├── [GUI 创建] lines 18-757
│   ├── uifigure + leftPanel (参数, 500px) + rightPanel (结果, 1170px)
│   ├── 参数面板: geoPanel, mechPanel, thermalPanel, heatFluxPanel,
│   │             gravityPanel, analysisPanel, sunAnglePanel, buttonPanel, statusPanel
│   └── 结果Tabs: uitabgroup → 17+ tabs (uiaxes + uitable + uitextarea)
│
├── [回调函数] lines 965-3300
│   ├── tempStudyCallback, heatRateStudyCallback, angleSweepCallback
│   ├── calculateCallback → performThermalAnalysis_Enhanced(params) [后端!]
│   ├── compareCallback, responseCompareCallback, previewCallback
│   ├── dafAlphaScanCallback, threeZoneValidationCallback
│   ├── transientModeCompareCallback, fourModeCompareCallback
│   └── exportTxtCallback, clearCallback
│
├── [显示函数] lines 2099-3120
│   ├── displayVibrationResults, displayDisplacementAnalysis
│   ├── displayFrequencyResultsEnhanced, displayAngleResults
│   ├── displayFlutterResults, displayDeformationResults, displayCompareResults
│   └── displayThreeZoneValidation, displayDAFAlphaResults_v23
│
├── [内嵌计算] lines 3692-3764
│   └── daf_f_spectral_v24 ← 内嵌在 GUI 中的核心公式! (已提取为独立文件)
│
└── [初始化] lines 3766-3784
```

### 1.2 一维 GUI 的问题 (二维需要解决)

| 问题 | 一维现状 | 二维改进 |
|------|----------|----------|
| 单体文件过大 | 4000+ 行在一个 .m 文件中 | **分离**: GUI .m < 500 行, 后端在 src/model_2D/ |
| 公式混入 GUI | `daf_f_spectral_v24` 内嵌 | **禁止**: 所有计算在 src/ 中 |
| 回调直接调后端 | `calculateCallback → performThermalAnalysis_Enhanced` ✅ | 继承此模式 |
| Tab 数量膨胀 | 17+ tabs, 难以导航 | **精简**: 6-8 个核心 Tab |
| 无进度反馈 | 长计算时界面冻结 | **添加**: 进度条/状态更新 |
| 参数硬编码 | 默认值散落在控件创建中 | **统一**: create_2D_plate_model 提供默认值 |

---

## 2. 二维 GUI 功能板块设计

### 2.1 整体布局

```
┌──────────────────────────────────────────────────────────────┐
│  Plate Thermal-Induced Vibration Analysis System v1.0       │
├────────────────────┬─────────────────────────────────────────┤
│  LEFT PANEL (480px)│  RIGHT PANEL (1120px)                  │
│                    │  ┌─────────────────────────────────────┐│
│  [几何参数]        │  │ Tab1: 温度场云图                    ││
│  Lx, Ly, h        │  │ Tab2: 位移场云图                    ││
│  nx, ny           │  │ Tab3: 观测点时程                    ││
│  BC 选择          │  │ Tab4: FFT 频谱                      ││
│                    │  │ Tab5: 多模型对比                    ││
│  [材料参数]        │  │ Tab6: DAF-α 分析                   ││
│  E, ρ, ν, α      │  │ Tab7: 数据结果                      ││
│  k, c, ε, ζ      │  │ Tab8: 入射角分析                    ││
│                    │  └─────────────────────────────────────┘│
│  [热流参数]        │                                         │
│  模式, I_max      │                                         │
│  τ_r, 入射角      │                                         │
│  轨道/地影        │                                         │
│                    │                                         │
│  [求解参数]        │                                         │
│  dt, t_end        │                                         │
│  耦合/非耦合      │                                         │
│  重力选项         │                                         │
│                    │                                         │
│  [观测点]          │                                         │
│  中心/角点/边中点 │                                         │
│  自定义观测点     │                                         │
│                    │                                         │
│  [控制按钮]        │                                         │
│  [开始计算]        │                                         │
│  [多模型对比]      │                                         │
│  [DAF-α 扫描]     │                                         │
│  [入射角扫描]      │                                         │
│  [导出结果]        │                                         │
│  [清除]            │                                         │
│                    │                                         │
│  [状态栏]          │                                         │
└────────────────────┴─────────────────────────────────────────┘
```

### 2.2 左侧参数面板 (9 个子面板)

| # | 面板名称 | 控件 | 对应 pp 字段 |
|---|---------|------|-------------|
| 1 | **几何参数** | Lx, Ly, h (厚度), nx, ny, BC 下拉框 | pp.geom |
| 2 | **材料参数** | E (GPa), ρ, ν, α (/K), k, c, ε, ζ | pp.matl |
| 3 | **热流参数** | 模式下拉框 (step/linear/sinusoidal/exponential), I_max (W/m²), τ_r (s), 太阳入射角 (°), 轨道周期(s), 阴影占比 | pp.thermal + pp.heat_flux |
| 4 | **求解参数** | dt (s), t_end (s), 耦合/非耦合 radio, 重力 checkbox, g (m/s²) | pp.solver |
| 5 | **观测点定义** | center/corner/mid_edge checkbox, 自定义观测点 (x,y) 输入框 | pp.obs |
| 6 | **边界条件** | 下拉框: cantilever / simply_supported / clamped / cfcf | pp.bc |
| 7 | **控制按钮** | 开始计算, 多模型对比, DAF-α 扫描, 入射角扫描, 导出结果, 清除, 参数预览 | — |
| 8 | **进度条** | uiprogressdlg 或 状态文本更新 | — |
| 9 | **状态栏** | 当前状态, 计算用时, 结果摘要 | — |

### 2.3 右侧结果 Tabs (8 个)

| Tab | 标题 | 内容 | 后端数据来源 |
|-----|------|------|-------------|
| 1 | **温度场** | 末时刻温度云图 (surf/contour) + 中心点温度时程 | result.T_field |
| 2 | **位移场** | 末时刻位移云图 (surf) + 全场最大位移时程 | result.W_field |
| 3 | **观测点时程** | center/corner/mid-edge/custom 位移曲线叠加图 | result.w_center/corner/mid |
| 4 | **FFT 频谱** | 选定观测点的 FFT 幅值谱 + 主频标注 | result.f_main, result.f_fft, result.P1 |
| 5 | **多模型对比** | 4 类热流模型位移+热流叠加图 | result.multiModel |
| 6 | **DAF-α 分析** | DAF vs α 双图 (DAF + f(α)) | result.dafData |
| 7 | **数据结果** | 汇总表 (uitable) + 详细文本 (uitextarea) | result 全部标量 |
| 8 | **入射角分析** | 角点位移 vs 入射角条形图/曲线 | result.angleSweep |

---

## 3. 文件结构设计

```
TIV_manuscript_Code/
│
├── src/
│   ├── common/                          # 公共模块 (已有, 不修改)
│   │   └── ...
│   │
│   ├── model_1D/                        # 一维模块 (已有, 不修改)
│   │   └── ...
│   │
│   └── model_2D/                        # 二维模块
│       ├── create_2D_plate_model.m      # [已有] Block 1+2: 模型定义
│       ├── compute_2D_thermal_load.m    # [已有] Block 3: 热流模型
│       ├── compute_2D_temperature.m     # [已有] Block 4: 温度场
│       ├── solve_2D_plate_response.m    # [已有] Block 5: 动力学求解
│       ├── postprocess_2D_response.m    # [已有] Block 6: 后处理
│       ├── plate_analysis_modules.m     # [已有] Block 7-9: 角度/重力/DAF
│       ├── plot_2D_results.m            # [已有] Block 10: 导出
│       │
│       ├── plate_GUI_backend.m          # ★ 新增: GUI 后端统一接口
│       └── plate_GUI_display.m          # ★ 新增: GUI 显示函数集
│
├── matlab_code/
│   └── ThermalResponseAnalysisSystem_2D_Plate.m  # ★ 新增: 二维 GUI 主文件
│
├── tests/
│   ├── run_validation_1D.m              # [已有]
│   ├── run_validation_2D_plate.m        # [已有]
│   └── test_2D_GUI_backend.m            # ★ 新增: 后端验证 (无 GUI)
│
└── examples/
    ├── example_1D_TIV.m                 # [已有]
    └── example_2D_plate_TIV.m           # [已有]
```

---

## 4. 前端 GUI 文件详细设计

### 4.1 主文件: `ThermalResponseAnalysisSystem_2D_Plate.m`

**函数签名**: `function ThermalResponseAnalysisSystem_2D_Plate()`

**文件结构** (~500 行, 仅为 1D GUI 的 1/8):

```
function ThermalResponseAnalysisSystem_2D_Plate()
    %% 1. 创建主界面 (30 行)
    %% 2. 创建左侧参数面板 (180 行)
    %% 3. 创建右侧结果 Tabs (100 行)
    %% 4. 回调函数定义 (150 行)
    %% 5. 初始化 (10 行)
end
```

### 4.2 回调函数清单

| 回调函数 | 触发控件 | 调用后端 | 更新目标 |
|----------|----------|----------|----------|
| `@calculateCallback` | 开始计算按钮 | `plate_GUI_backend('solve_single')` | Tab 1-4, 7 |
| `@multiModelCallback` | 多模型对比按钮 | `plate_GUI_backend('solve_multimodel')` | Tab 5 |
| `@dafAlphaCallback` | DAF-α 扫描按钮 | `plate_GUI_backend('daf_alpha')` | Tab 6 |
| `@angleSweepCallback` | 入射角扫描按钮 | `plate_GUI_backend('angle_sweep')` | Tab 8 |
| `@exportCallback` | 导出结果按钮 | `plate_GUI_backend('export')` | 文件系统 |
| `@previewCallback` | 参数预览按钮 | `plate_GUI_backend('preview')` | 状态栏 |
| `@clearCallback` | 清除按钮 | — | 所有 Tabs |
| `@updateGeometryDisplay` | Lx/Ly/h/nx/ny 变化 | — | 导出量显示 |
| `@updateSunAngle` | 入射角滑块变化 | — | 角度标签 |

### 4.3 控件创建示例 (参数提取函数)

```matlab
function guiParams = collectGUIParameters()
% 从所有 GUI 控件中收集参数, 返回结构体
% 此函数是 GUI 和后端之间的唯一数据桥梁
    guiParams.Lx       = LxEdit.Value;
    guiParams.Ly       = LyEdit.Value;
    guiParams.h        = hEdit.Value;
    guiParams.nx       = nxEdit.Value;
    guiParams.ny       = nyEdit.Value;
    guiParams.BC       = BCDropdown.Value;
    guiParams.E        = EEdit.Value * 1e9;  % GPa → Pa
    guiParams.rho      = rhoEdit.Value;
    % ... 所有其他参数 ...
    guiParams.heat_mode = heatModeDropdown.Value;
    guiParams.I_max     = IMaxEdit.Value;
    guiParams.sun_angle = sunAngleEdit.Value;
    guiParams.t_end     = tEndEdit.Value;
    guiParams.dt        = dtEdit.Value;
end
```

---

## 5. 后端函数设计

### 5.1 统一后端接口: `plate_GUI_backend.m`

```matlab
function varargout = plate_GUI_backend(action, varargin)
% plate_GUI_backend — 二维板 TIV GUI 后端统一接口
%
% 用法:
%   result = plate_GUI_backend('solve_single', guiParams)
%   result = plate_GUI_backend('solve_multimodel', guiParams)
%   result = plate_GUI_backend('daf_alpha', guiParams)
%   result = plate_GUI_backend('angle_sweep', guiParams, angle_range)
%   plate_GUI_backend('export', result, outputDir)
%   info    = plate_GUI_backend('preview', guiParams)

switch lower(action)

    case 'solve_single'
        % 输入: guiParams (GUI 控件收集的参数结构体)
        % 输出: result (同 solve_2D_plate_response 格式)
        guiParams = varargin{1};
        pp = build_model_from_GUI(guiParams);
        t_vec = 0:pp.solver.dt:pp.solver.t_end;
        [I_sun, ~] = compute_2D_thermal_load(t_vec, pp, guiParams.sun_angle);
        result = solve_2D_plate_response(pp, I_sun, t_vec);
        varargout{1} = result;

    case 'solve_multimodel'
        % 运行 step/linear/sinusoidal/exponential 4 个模型
        % 输出: result.multiModel
        ...

    case 'daf_alpha'
        % 调用 plate_analysis_modules → plate_daf_alpha
        % 输出: result.dafData
        ...

    case 'angle_sweep'
        % 调用 plate_analysis_modules → plate_angle_sweep
        % 输出: result.angleSweep
        ...

    case 'export'
        % 调用 plot_2D_results
        result = varargin{1};
        outputDir = varargin{2};
        plot_2D_results(result, outputDir);

    case 'preview'
        % 快速预览: 基频, τ_th, B₀, DAF 估计
        guiParams = varargin{1};
        pp = build_model_from_GUI(guiParams);
        info = compute_preview_info(pp);
        varargout{1} = info;
end
end
```

### 5.2 GUI 显示函数: `plate_GUI_display.m`

```matlab
%% plate_GUI_display.m — GUI 显示函数集
%  每个函数接收 axes 句柄 + result 数据, 负责绘图
%  不包含任何计算逻辑

function display_temperature_tab(ax_contour, ax_history, result)
    % 在 ax_contour 绘制末时刻温度云图
    % 在 ax_history 绘制中心点温度时程
end

function display_displacement_tab(ax_contour, ax_history, result)
    % 在 ax_contour 绘制末时刻位移云图
    % 在 ax_history 绘制全场最大位移时程
end

function display_time_history_tab(ax, result)
    % 在 ax 绘制 center/corner/mid-edge 位移曲线叠加
end

function display_FFT_tab(ax, result, pointName)
    % 在 ax 绘制指定观测点的 FFT 频谱
end

function display_multimodel_tab(ax_disp, ax_flux, result)
    % 在 ax_disp 绘制 4 模型位移对比
    % 在 ax_flux 绘制 4 模型热流对比
end

function display_DAF_tab(ax_daf, ax_falpha, result)
    % 在 ax_daf 绘制 DAF-α 曲线
    % 在 ax_falpha 绘制 f(α) 曲线
end

function display_data_tab(table, textarea, result)
    % 在 uitable 显示汇总数据
    % 在 uitextarea 显示详细信息
end

function display_angle_tab(ax_bar, ax_curve, result)
    % 在 ax_bar 绘制角度-位移条形图
    % 在 ax_curve 绘制角度-位移关系曲线
end
```

### 5.3 参数预览函数

```matlab
function info = compute_preview_info(pp)
% 快速预览 (不运行完整 FEM, <0.1s)
% 输出: info.f1_est, info.tau_th, info.B0_est, info.DAF_est
    g = pp.geom; m = pp.matl;

    % 板基频估计 (Leissa 1973 经验公式)
    D = m.E * g.h^3 / (12 * (1 - m.nu^2));
    f1_est = 3.472 * sqrt(D / (m.rho * g.h)) / (2 * pi * g.Lx^2);

    % 热特征时间
    tau_th = m.rho * m.c * (g.h/2)^2 / m.k;

    % Boley 数
    B0 = 2 * pi * f1_est * tau_th;

    % DAF 估计
    DAF_est = 1 + 1 / sqrt(1 + B0^2);

    info = struct('f1_est', f1_est, 'tau_th', tau_th, ...
                  'B0_est', B0, 'DAF_est', DAF_est);
end
```

---

## 6. 数据流图

```
用户点击 [开始计算]
    │
    ▼
calculateCallback()
    │
    ├── guiParams = collectGUIParameters()     ← 从 GUI 控件收集
    │
    ├── result = plate_GUI_backend('solve_single', guiParams)
    │       │
    │       ├── pp = build_model_from_GUI(guiParams)
    │       ├── t_vec = 0:pp.solver.dt:pp.solver.t_end
    │       ├── [I_sun, ~] = compute_2D_thermal_load(t_vec, pp, sun_angle)
    │       ├── result = solve_2D_plate_response(pp, I_sun, t_vec)
    │       └── return result
    │
    ├── display_temperature_tab(ax_T_contour, ax_T_hist, result)
    ├── display_displacement_tab(ax_w_contour, ax_w_hist, result)
    ├── display_time_history_tab(ax_hist, result)
    ├── display_FFT_tab(ax_fft, result, 'corner')
    ├── display_data_tab(resultTable, detailText, result)
    │
    └── 更新状态栏: "完成! 耗时 X.X s"
```

---

## 7. 后端验证脚本设计

### `tests/test_2D_GUI_backend.m`

```matlab
%% test_2D_GUI_backend.m — 后端函数验证 (无 GUI)
%  验证 plate_GUI_backend 的每个 action 可独立运行

%% Test 1: solve_single
guiParams = get_default_GUI_params();
result = plate_GUI_backend('solve_single', guiParams);
assert(isfield(result, 'qs_corner'), '缺少 qs_corner');
assert(result.DAF >= 1 && result.DAF <= 2, 'DAF 超出 [1,2]');

%% Test 2: solve_multimodel
result = plate_GUI_backend('solve_multimodel', guiParams);
assert(isfield(result, 'multiModel'), '缺少 multiModel');
assert(length(result.multiModel.models) == 4, '应为 4 模型');

%% Test 3: daf_alpha
result = plate_GUI_backend('daf_alpha', guiParams);
assert(isfield(result, 'dafData'), '缺少 dafData');

%% Test 4: angle_sweep
result = plate_GUI_backend('angle_sweep', guiParams, 0:30:90);
assert(length(result.angleSweep) == 4, '应为 4 个角度');

%% Test 5: preview
info = plate_GUI_backend('preview', guiParams);
assert(info.f1_est > 0, '基频估计应 > 0');

%% Test 6: export
tmpDir = tempname; mkdir(tmpDir);
plate_GUI_backend('export', result, tmpDir);
assert(exist(fullfile(tmpDir, 'time_series.csv'), 'file') > 0, 'CSV 未生成');
rmdir(tmpDir, 's');

fprintf('=== 全部后端测试通过 ===\n');
```

---

## 8. 实现优先级

| Phase | 内容 | 文件 | 工作量 |
|-------|------|------|--------|
| **P1** | `plate_GUI_backend.m` — 后端统一接口 (5 个 action) | 1 新文件 (~150 行) | 1 天 |
| **P2** | `plate_GUI_display.m` — GUI 显示函数集 (8 个函数) | 1 新文件 (~200 行) | 1 天 |
| **P3** | `test_2D_GUI_backend.m` — 后端验证脚本 | 1 新文件 (~60 行) | 0.5 天 |
| **P4** | `ThermalResponseAnalysisSystem_2D_Plate.m` — GUI 主界面 | 1 新文件 (~500 行) | 2 天 |
| **P5** | 集成测试 + 调试 | — | 1 天 |
| **总计** | | **4 新文件, ~910 行** | **5.5 天** |

---

## 9. 与一维 GUI 的关键差异

| 特性 | 一维 GUI | 二维 GUI |
|------|----------|----------|
| 文件数 | 1 个 (~4000 行) | **4 个** (GUI + backend + display + test) |
| GUI 行数 | ~4000 | ~500 (仅为 1D 的 1/8) |
| 核心计算位置 | 部分内嵌在 GUI 中 | **全部在 src/model_2D/ 中** |
| 显示函数 | 混在 GUI 文件中 | **独立 plate_GUI_display.m** |
| 后端接口 | 直接调 performThermalAnalysis_Enhanced | **plate_GUI_backend(action, ...)** 统一分派 |
| 进度反馈 | 无 (界面冻结) | 状态栏实时更新 |
| 二维云图 | N/A | Tab 1-2 (surf/contour) |
| 多模型对比 | 分散在多个回调 | Tab 5 集中展示 |
| DAF-α | 独立回调 + 5 个 axes | Tab 6 (复用 daf_alpha_improved_v20) |
| 观测点 | 仅末端点 (硬编码) | **可自定义** (center/corner/mid/custom) |

---

## 10. 总结

二维 GUI 架构严格遵循**前端-后端分离**原则:

```
前端 (ThermalResponseAnalysisSystem_2D_Plate.m)
  └── 只做: 参数收集, 按钮回调, 结果显示
       ↓ 调用
后端 (plate_GUI_backend.m)
  └── 只做: 模型构建, 求解分派, 数据打包
       ↓ 调用
核心 (src/model_2D/*.m)
  └── 只做: 物理计算 (温度场, 动力学, FFT)
       ↓ 调用
公共 (src/common/*.m)
  └── 只做: 热流, Newmark, FFT, 导出
```

**不破坏现有一维代码**: 所有二维 GUI 文件为全新创建, `src/model_1D/` 和 `matlab_code/` 保持不变。

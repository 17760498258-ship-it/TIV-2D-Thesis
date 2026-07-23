# 二维板结构热致振动分析模块 — 功能设计与代码架构规划

> 版本: v2.0 | 日期: 2026-06-27 | 状态: 架构规划 (本轮不实现)
> 前置文档: `TIV_2D_Plate_Design.md` (物理方案), `TIV_Extension_Plan.md` (扩展方案)

---

## 1. 现有一维代码模块全景图

### 1.1 模块分类与接口梳理

```
┌─────────────────────────────────────────────────────────────────┐
│                    1D TIV 代码模块全景                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  [模型层]                                                        │
│  TIV_Model.m            → model 结构体                          │
│  model_to_params.m       → model → params (向后兼容转换)         │
│  element_factory.m       → 单元类型注册 (仅 1D_beam 完整)        │
│  compute_theoretical_f1.m → FEM 特征值基频                       │
│                                                                 │
│  [求解器层]                                                      │
│  TIV_solve.m             → 统一求解入口 (按 model.type 分派)     │
│  performThermalAnalysis_Enhanced.m → 核心 FEM 求解器 (~2490行)   │
│    ├── vibration_analysis_module()    热致振动                   │
│    ├── deformation_analysis_module()  热变形                     │
│    ├── flutter_analysis_module()      热颤振                     │
│    ├── coupled_vibration_with_flux_v16()   耦合时间推进          │
│    ├── uncoupled_vibration_with_flux_v18() 非耦合时间推进        │
│    ├── solve_coupled_temp_with_flux_v16()  耦合温度场求解        │
│    ├── solve_uncoupled_temp_with_flux_v16() 非耦合温度场求解     │
│    ├── compute_thermal_load_with_flux()    热弯矩→等效节点力     │
│    ├── compute_angle()                     入射角计算            │
│    ├── assemble_stiffmass()                刚度+质量矩阵         │
│    ├── newmark_step_v16()                  Newmark 单步积分      │
│    ├── build_damping_matrix_unified()      阻尼矩阵              │
│    └── stable_solve()                      稳定线性求解          │
│                                                                 │
│  [热流模型层] ★ 与空间维度无关 ★                                │
│  compute_heat_flux_profile()  → 4 类热流时间历程                │
│  compute_radiation_heat_with_flux_v16() → 辐射换热              │
│  newton_temp_with_flux_v16()  → 非线性温度 Newton 迭代           │
│                                                                 │
│  [频域分析层] ★ 与空间维度无关 ★                                │
│  daf_f_spectral.m           → f(α) 频域衰减因子                 │
│  daf_alpha_improved_v20.m   → DAF-α 工程准则                    │
│  displayFrequencyDomainAnalysis.m → 频域能量分析显示             │
│                                                                 │
│  [后处理层] ★ 大部分与空间维度无关 ★                             │
│  extract_frequency_high_precision() → FFT 基频提取              │
│  compute_boley_parameters() → Boley 参数 (τ_T 公式需板版本)      │
│  compute_effective_boley_from_response() → 有效 Boley 数         │
│                                                                 │
│  [GUI/验证层]                                                    │
│  ThermalResponseAnalysisSystem_v20.m → GUI 主程序               │
│  run_validation.m           → CLI 验证脚本                      │
│  run_validation_v2.m        → 深度诊断脚本                      │
│                                                                 │
│  [已有二维基础]                                                  │
│  plate/plate_static_demo.m  → 梁网格法静态演示 (已验证 ✅)       │
│  plate/assemble_plate_stiffness_mass.m → ACM 板单元 (待修正 🔧)  │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 可直接复用的模块 (51 个函数中的 30 个)

| 类别 | 函数 | 复用方式 | 备注 |
|------|------|----------|------|
| 热流时间 | `compute_heat_flux_profile` | **直接调用** | 热流仅依赖时间 t |
| 热流辐射 | `compute_radiation_heat_with_flux_v16` | **需适配** | 板的辐射面积/角度不同 |
| 温度迭代 | `newton_temp_with_flux_v16` | **需适配** | Newton 框架复用, 残差函数重写 |
| 频域因子 | `daf_f_spectral` | **直接调用** | x = ω₁·τ_r, 维度无关 |
| DAF-α | `daf_alpha_improved_v20` | **直接调用** | 见 §5 详细分析 |
| Newmark | `newmark_step_v16` | **直接调用** | 时间积分维度无关 |
| 稳定求解 | `stable_solve` | **直接调用** | 线性代数 |
| FFT | `extract_frequency_high_precision` | **直接调用** | 输入 1D tip_disp → 改为 2D 观测点 |
| Boley | `compute_boley_parameters` | **需修改** | τ_T 公式对板不同 |
| 阻尼 | `build_damping_matrix_unified` | **需修改** | 参数需从板 DOF 提取 |
| 模型接口 | `TIV_Model`, `TIV_solve`, `element_factory` | **添加 case** | 已预留 2D_plate 接口 |
| 重力 | `compute_gravity_load` | **需重写** | 板的重力分布不同 |
| 绘图导出 | `run_validation.m` 的 Step 5 部分 | **扩展** | 从 1D 曲线 → 2D 云图 + 曲线 |

### 1.3 必须全新编写的模块

| 模块 | 原因 |
|------|------|
| **板刚度矩阵** | 需 Kirchhoff 板单元 (不同于梁) |
| **板质量矩阵** | 需板单元一致质量 |
| **二维温度求解器** | 面内 2D FEM 热传导 |
| **板太阳入射角** | 板面法向量 vs 太阳方向 |
| **热弯矩等效 (板)** | 不同于一维的截面温差 → 节点力映射 |
| **二维云图** | temperature/diplacement contour plots |
| **多观测点** | 一维仅末端点, 二维需多观测点 (中心/角点/边中点) |

---

## 2. 二维模块功能板块划分

### 2.1 功能板块总览

```
┌──────────────────────────────────────────────────────────────────┐
│                   2D 板 TIV 功能板块                              │
├──────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Block A: 板模型定义        Block B: 板结构求解器                │
│  ├─ A1 几何参数 (Lx,Ly,t)   ├─ B1 板刚度+质量矩阵组装            │
│  ├─ A2 材料参数 (复用)      ├─ B2 边界条件施加 (悬臂/简支/固支)  │
│  ├─ A3 网格生成 (nex,ney)   ├─ B3 静力求解 (验证用)              │
│  └─ A4 观测点定义           └─ B4 特征值求解 (基频+模态)         │
│                                                                  │
│  Block C: 温度场求解器       Block D: 热-结构耦合                │
│  ├─ C1 2D 面内热传导 FEM    ├─ D1 板热弯矩计算                   │
│  ├─ C2 板厚方向温差 (线性)  ├─ D2 等效节点力 (虚功原理)         │
│  ├─ C3 太阳辐射吸收 (板面)  ├─ D3 耦合时间推进 (复用 Newmark)    │
│  ├─ C4 表面辐射散热         └─ D4 非耦合时间推进                 │
│  └─ C5 初始/边界温度条件                                       │
│                                                                  │
│  Block E: 后处理与分析       Block F: 可视化                     │
│  ├─ E1 位移分解 (qs/dyn/tot)├─ F1 温度云图 (contour/surf)       │
│  ├─ E2 FFT 频谱分析 (复用)   ├─ F2 位移云图 (contour/surf)       │
│  ├─ E3 DAF 计算              ├─ F3 指定点位移时程                │
│  ├─ E4 Boley 参数            ├─ F4 最大位移时间历程              │
│  └─ E5 数据导出 (CSV/MAT)    └─ F5 模态振型图                    │
│                                                                  │
│  Block G: 验证与测试                                            │
│  ├─ G1 均布载荷静力 vs Timoshenko 解析                          │
│  ├─ G2 均匀温升热挠度 vs 解析                                   │
│  ├─ G3 一维退化 vs run_validation                               │
│  └─ G4 完整 TIV vs 文献 (Thornton, Fan, Wang)                   │
└──────────────────────────────────────────────────────────────────┘
```

### 2.2 各板块的 1D→2D 映射

```
1D 模块                              2D 对应模块
──────────────────────────────────────────────────────────
params 扁平结构体                    model.geometry (Lx,Ly,t,nex,ney)
assemble_stiffmass (12×12 梁)       assemble_plate_K_M (12×12 板)
compute_thermal_load_with_flux       compute_plate_thermal_load
solve_coupled_temp_with_flux_v16    solve_plate_temperature_coupled
solve_uncoupled_temp_with_flux_v16  solve_plate_temperature_uncoupled
compute_angle (梁截面法向量)         compute_plate_sun_angle (板面法向量)
vibration_analysis_module           plate_vibration_analysis
deformation_analysis_module         plate_deformation_analysis
coupled_vibration_with_flux_v16     plate_coupled_vibration
newmark_step_v16                →   直接复用 ✅
compute_heat_flux_profile       →   直接复用 ✅
daf_f_spectral                  →   直接复用 ✅
extract_frequency_high_precision →  直接复用 ✅ (输入改为观测点位移)
stable_solve                    →   直接复用 ✅
```

---

## 3. 文件结构设计

```
matlab_code/
├── plate/                                    # 二维板模块 (新建目录)
│   │
│   ├── [Block A] 模型定义
│   │   ├── plate_model_init.m                # 板模型初始化 (几何+网格+观测点)
│   │   └── plate_observation_points.m        # 观测点定义 (中心/角点/边中点/自定义)
│   │
│   ├── [Block B] 结构求解器
│   │   ├── assemble_plate_K_M.m              # 板刚度+质量矩阵组装 (使用 ACM 或 DKT)
│   │   ├── assemble_plate_element.m          # 单刚矩阵 (ACM 4节点矩形板 12×12)
│   │   ├── apply_plate_BC.m                  # 边界条件施加 (悬臂/简支/固支/自由)
│   │   └── solve_plate_eigenvalue.m          # 特征值求解 (基频+模态)
│   │
│   ├── [Block C] 温度场求解器
│   │   ├── solve_plate_temperature.m         # 2D 面内热传导 FEM 主函数
│   │   ├── compute_plate_sun_angle.m         # 板面法向量 → 太阳入射角
│   │   ├── compute_plate_radiation.m         # 板表面辐射散热 (顶面+底面)
│   │   └── assemble_plate_thermal_K_M.m      # 热传导矩阵+热容矩阵 (Q4 热单元)
│   │
│   ├── [Block D] 热-结构耦合
│   │   ├── compute_plate_thermal_load.m      # 热弯矩 → 等效节点力 (12分量)
│   │   ├── plate_coupled_solver.m            # 耦合热-结构时间推进 (主循环)
│   │   └── plate_uncoupled_solver.m          # 非耦合热-结构时间推进
│   │
│   ├── [Block E] 后处理
│   │   ├── plate_postprocess.m               # 位移分解 + DAF + 统计量
│   │   ├── plate_extract_frequency.m         # FFT 频谱分析 (复用 extract_frequency)
│   │   └── plate_export_data.m               # CSV 导出 (时间序列 + 汇总)
│   │
│   ├── [Block F] 可视化
│   │   ├── plot_plate_temperature_contour.m  # 温度云图
│   │   ├── plot_plate_displacement_contour.m # 位移云图
│   │   ├── plot_plate_time_history.m         # 指定点位移时程
│   │   └── plot_plate_mode_shape.m           # 模态振型
│   │
│   ├── [Block G] 验证
│   │   ├── test_plate_static_pressure.m      # 验证1: 均布压力 vs Timoshenko
│   │   ├── test_plate_thermal_deflection.m   # 验证2: 均匀温升 vs 解析
│   │   ├── test_plate_1D_degradation.m       # 验证3: 退化为梁 vs run_validation
│   │   └── test_plate_full_TIV.m             # 验证4: 完整 TIV 求解
│   │
│   └── [主入口]
│       └── plate_main.m                      # 二维板 TIV 主求解脚本 (CLI)
│
├── TIV_Model.m                               # [修改] 添加 2D_plate 参数
├── TIV_solve.m                               # [修改] 添加 plate_solver 调用
├── element_factory.m                         # [修改] 添加 2D_plate_kirchhoff
│
└── [复用 — 不修改]
    ├── compute_heat_flux_profile()           # 热流时间历程
    ├── daf_f_spectral()                      # 频域衰减因子
    ├── daf_alpha_improved_v20()              # DAF-α 准则
    ├── newmark_step_v16()                    # Newmark 积分
    ├── stable_solve()                        # 稳定线性求解
    ├── displayFrequencyDomainAnalysis()      # 频域显示
    └── compute_boley_parameters()            # [需扩展] τ_T 公式
```

### 文件数量汇总

| 类别 | 新建 | 修改 | 复用 |
|------|------|------|------|
| 模型定义 | 2 | 0 | 1 (TIV_Model) |
| 结构求解 | 4 | 0 | 0 |
| 温度求解 | 4 | 0 | 1 (Newton框架) |
| 热-结构耦合 | 3 | 0 | 2 (Newmark, stable_solve) |
| 后处理 | 3 | 0 | 2 (FFT, Boley) |
| 可视化 | 4 | 0 | 1 (journal style) |
| 验证 | 4 | 0 | 1 (run_validation 框架) |
| 入口/接口 | 1 | 3 | 0 |
| **总计** | **25** | **3** | **8** |

**净新增代码量估算**: ~1500–2000 行 (含注释)

---

## 4. 函数接口设计

### 4.1 核心求解器接口 (与一维完全对齐)

```matlab
% 一维接口 (已有)
[t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params);

% 二维接口 (新设计, 输出结构一致)
[t, u_plate, T_avg_2D, T_diff_2D, extra] = plate_solver(model);
%   u_plate     — 位移矩阵 (nDOF × n_timesteps), [w1,θx1,θy1, w2,...]^T (m, rad)
%   T_avg_2D    — 平均温度 (nNodes × n_timesteps) (K)
%   T_diff_2D   — 顶-底面温差 (nNodes × n_timesteps) (K), 即 T_c1
%   extra       — 同 1D 结构: .displacement_info, .frequency_info, .heat_flux_info
```

### 4.2 板单元组装接口

```matlab
function [K, M, nodeCoords, dofMap, elemConn] = assemble_plate_K_M(Lx, Ly, nex, ney, params)
% 输入:
%   Lx, Ly    — 板尺寸 (m)
%   nex, ney  — x/y 方向单元数
%   params    — 材料参数 (.E, .rho, .nu, .thick)
%
% 输出:
%   K, M      — 全局刚度/质量矩阵 (sparse, nDOF×nDOF)
%   nodeCoords — 节点坐标 (nNodes×2)
%   dofMap     — DOF映射 (nNodes×3): [w_idx, θx_idx, θy_idx]
%   elemConn   — 单元连接 (nElem×4): 每个单元的 4 个节点号
```

### 4.3 温度场求解器接口

```matlab
function [T_avg, T_diff, Q_absorbed] = solve_plate_temperature(...
    nodeCoords, elemConn, t_vec, dt, sun_vector, I_sun, params, coupled, u_history)
% 输入:
%   nodeCoords   — 节点坐标 (nNodes×2)
%   elemConn     — 单元连接 (nElem×4)
%   t_vec        — 时间向量
%   sun_vector   — 太阳方向 (3×1)
%   I_sun        — 热流时间历程 (1×nSteps) [来自 compute_heat_flux_profile]
%   params       — 材料+热学参数
%   coupled      — 是否耦合 (true/false)
%   u_history    — 位移历史 (可选, 仅耦合时需要, 用于更新角度)
%
% 输出:
%   T_avg        — 平均温度 (nNodes × nSteps) (K)
%   T_diff       — 顶-底面温差 (nNodes × nSteps) (K)
%   Q_absorbed   — 吸收热流 (nNodes × nSteps) (W/m²)
```

### 4.4 热载荷接口

```matlab
function F_th = compute_plate_thermal_load(T_avg, T_diff, nodeCoords, elemConn, dofMap, params)
% 输入:
%   T_avg, T_diff — 当前时刻的温度 (nNodes×1)
%   nodeCoords, elemConn, dofMap — 网格信息
%   params        — 材料参数
%
% 输出:
%   F_th          — 等效热节点力 (nDOF×1)
%
% 公式:
%   热弯矩: M_th = E·α·t²/6 · T_diff(x,y)
%   等效节点力: 通过 ∫ B_b^T · D_b · ε_th · dA (虚功原理)
```

### 4.5 后处理接口

```matlab
function result = plate_postprocess(t, u_plate, T_avg, nodeCoords, dofMap, obsPoints, params)
% 输入:
%   obsPoints   — 观测点定义结构体:
%       .center     — [x_c, y_c] 板中心
%       .corner     — [Lx, Ly]   自由角点
%       .mid_edge   — [Lx, Ly/2] 自由边中点
%       .custom     — [x1 y1; x2 y2; ...] 自定义点
%
% 输出:
%   result.w_center(t)       — 中心点位移时程 (mm)
%   result.w_corner(t)       — 角点位移时程 (mm)
%   result.w_mid_edge(t)     — 边中点位移时程 (mm)
%   result.w_max(t)          — 全场最大位移时程 (mm)
%   result.qs_corner         — 角点稳态热挠度 (mm)
%   result.dyn_amp_corner    — 角点动态振幅 (mm)
%   result.DAF               — 动态放大因子
%   result.f_main            — 主频 (Hz)
%   result.boley_number      — Boley 数 (板版本)
%   result.T_max(t)          — 全场最高温度时程 (K)
```

### 4.6 可视化接口

```matlab
% 温度云图
function plot_plate_temperature_contour(nodeCoords, elemConn, T_field, time_label, outputPath)
% T_field: nNodes×1 向量 (某一时刻)

% 位移云图
function plot_plate_displacement_contour(nodeCoords, elemConn, w_field, time_label, outputPath)
% w_field: nNodes×1 向量 (某一时刻, 单位 mm)

% 时程曲线
function plot_plate_time_history(t, result, outputPath)
% 自动绘制所有观测点的位移时程 + 全场最大位移时程
```

---

## 5. DAF-α 与频域分析在二维板中的适用性

### 5.1 核心结论: **完全适用, 且直接复用**

DAF-α 分析框架(Boley[1956]→Wang et al.[2022])的核心变量都是**无量纲**的:

| 变量 | 定义 | 一维 | 二维板 | 差异 |
|------|------|------|--------|------|
| α | τ_r / τ_th | τ_th = ρcR²/k | τ_th = ρc(t/2)²/k | 仅 R → t/2 |
| x | ω₁·τ_r | ω₁ 来自 1D 梁特征值 | ω₁ 来自板特征值 | ω₁ 不同, 其余相同 |
| B₀ | ω₁·τ_th | 同一维 | 同一维 | τ_th 和 ω₁ 均不同 |
| f(α) | `daf_f_spectral(x, model)` | **维度无关** ✅ | **维度无关** ✅ | 完全相同 |
| DAF | 1 + 1/√(1+B*²) | 同一维 | 同一维 | B* = f(α)·B₀ |

**关键理解**: `daf_f_spectral()` 只依赖无量纲量 x = ω₁·τ_r 和热流模型类型。它**不包含任何空间维度信息**。二维板只需:
1. 用板公式计算 τ_th = ρc(t/2)²/k (替代 ρcR²/k)
2. 用板特征值求解 ω₁ (替代梁的特征值)
3. 然后**直接调用** `daf_f_spectral(x, model_type, xi)`

### 5.2 可以直接复用的频域分析函数

| 函数 | 文件 | 复用方式 |
|------|------|----------|
| `daf_f_spectral(x, model, xi)` | `daf_f_spectral.m` | **直接调用** — 零修改 |
| `daf_alpha_improved_v20(params)` | `daf_alpha_improved_v20.m` | **直接调用** — 传入板的 params (含 τ_th 公式选择) |
| `displayFrequencyDomainAnalysis(da, tabGroup)` | `displayFrequencyDomainAnalysis.m` | **直接调用** — GUI 显示 |
| `displayDAFAlphaResults_v201(da, ...)` | `displayDAFAlphaResults_v201.m` | **直接调用** — GUI 显示 |

### 5.3 二维板 DAF-α 分析流程

```
板参数 (Lx, Ly, t, E, ρ, c, k, ...)
    │
    ├── Step 1: 计算板基频 ω₁ (特征值求解)
    │       └── solve_plate_eigenvalue() 或 compute_plate_theoretical_f1()
    │
    ├── Step 2: 计算板 τ_th = ρc(t/2)²/k
    │       └── 与一维差异: 特征长度 R→t/2 (板厚方向半厚度)
    │
    ├── Step 3: 调用 daf_f_spectral(x, model, xi) ← 直接复用!
    │       └── x = ω₁·τ_r (α 扫描时: τ_r = α·τ_th)
    │
    └── Step 4: DAF = 1 + 1/√(1 + B*²)
            └── B* = f(α)·ω₁·τ_th
```

### 5.4 频域能量分析 (|Q(ω)|·|H(ω)| 传递链)

频域传递链 $|R(\omega)| = |Q(\omega)| \cdot |H(\omega)|$ 在二维板中同样适用:
- $Q(\omega)$: 热流输入谱 — **直接复用**, 与结构维度无关
- $H(\omega)$: 热-结构传递函数 — **需重算** (板的热传导 Green 函数不同, 但频域衰减包络相似)
- $R(\omega)$: 位移响应谱 — 输出

---

## 6. 实现优先级与阶段规划

### Phase 1: 板静力求解 + 解析验证 (优先, ~300 行)

```
目标: 验证板刚度矩阵的正确性
文件: assemble_plate_K_M.m, assemble_plate_element.m, apply_plate_BC.m
       test_plate_static_pressure.m
验证: 均布压力悬臂板 vs Timoshenko (误差 < 5%)
时间: 1–2 天
```

### Phase 2: 板特征值 + 基频验证 (优先, ~150 行)

```
目标: 验证质量矩阵和特征值求解
文件: solve_plate_eigenvalue.m
       test_plate_natural_frequency.m
验证: 板基频 vs Leissa (1973) 解析解 (误差 < 10%)
时间: 0.5–1 天
```

### Phase 3: 温度场独立求解 (核心, ~400 行)

```
目标: 二维面内热传导 + 板厚温差
文件: solve_plate_temperature.m, compute_plate_sun_angle.m
       compute_plate_radiation.m, assemble_plate_thermal_K_M.m
       test_plate_thermal_deflection.m
验证: 均匀热流 → 稳态温差 vs 解析; 均匀温升 → 热挠度 vs 解析
时间: 2–3 天
```

### Phase 4: 热-结构耦合 + 完整 TIV (核心, ~350 行)

```
目标: 耦合时间推进, 实现完整 TIV 求解
文件: compute_plate_thermal_load.m, plate_coupled_solver.m
       plate_uncoupled_solver.m, plate_main.m
       test_plate_full_TIV.m
验证: 退化为梁 vs run_validation; DAF ∈ [1,2]; 频率正确
时间: 2–3 天
```

### Phase 5: 后处理 + 可视化 (重要, ~400 行)

```
目标: 位移分解, FFT, 云图, 时程曲线, 数据导出
文件: plate_postprocess.m, plate_extract_frequency.m
       plot_plate_*.m, plate_export_data.m
验证: 与 Phase 4 联合; 图片+CSV 正常生成
时间: 1–2 天
```

### Phase 6: 一维退化验证 + DAF-α 验证 (整合, ~200 行)

```
目标: 确认与一维的一致性, 确认 DAF-α 复用正确
文件: test_plate_1D_degradation.m
验证: 长宽比→∞ 的板 vs 梁; 板 DAF-α 曲线 vs 梁 DAF-α 曲线趋势一致
时间: 1 天
```

### 总预估

| Phase | 新代码量 | 累计 | 时间 |
|-------|----------|------|------|
| 1 静力 | ~300 行 | 300 | 1–2 天 |
| 2 特征值 | ~150 行 | 450 | 0.5–1 天 |
| 3 温度场 | ~400 行 | 850 | 2–3 天 |
| 4 耦合 TIV | ~350 行 | 1200 | 2–3 天 |
| 5 后处理 | ~400 行 | 1600 | 1–2 天 |
| 6 验证 | ~200 行 | 1800 | 1 天 |
| **总计** | **~1800 行** | — | **8–12 天** |

---

## 7. 输出结果对照表

| 用户需求 | 输出位置 | 格式 |
|----------|----------|------|
| 二维温度场 T(x,y,t) | `plate_solver` → `T_avg_2D(:, ti)` | (nNodes×1) 向量, 可 reshape 为矩阵 |
| 二维挠度场 w(x,y,t) | `plate_solver` → `u_plate(1:3:end, ti)` | (nNodes×1) 向量, 可 reshape |
| 中心点位移时程 | `plate_postprocess` → `result.w_center` | (nSteps×1) 向量 (mm) |
| 指定观测点位移时程 | `plate_postprocess` → `result.w_custom` | (nSteps×nCustom) 矩阵 (mm) |
| 最大位移随时间变化 | `plate_postprocess` → `result.w_max` | (nSteps×1) 向量 (mm) |
| 动态振动幅值 | `plate_postprocess` → `result.dyn_amp_corner` | 标量 (mm) |
| 稳态热挠度 | `plate_postprocess` → `result.qs_corner` | 标量 (mm) |
| FFT 主频 | `plate_postprocess` → `result.f_main` | 标量 (Hz) |
| 温度云图 | `plot_plate_temperature_contour` | PNG (300 DPI) + TIF (600 DPI) |
| 位移云图 | `plot_plate_displacement_contour` | PNG (300 DPI) + TIF (600 DPI) |
| 数据导出 | `plate_export_data` | CSV (时间序列 5 列 + 汇总表) |
| DAF-α 曲线 | `daf_alpha_improved_v20` → 直接复用 | DAF vs α, f(α) vs α |

---

## 8. 总结

| 设计决策 | 选择 | 理由 |
|----------|------|------|
| 板单元 | ACM 矩形板 (4 节点, 12 DOF) 或梁网格 | ACM 精度高, 梁网格实现简单已验证 |
| 温度场 | 2D Q4 热传导 FEM + 板厚线性温差 | 退化的 Fourier FEM (2 模态/节点) |
| 热流模型 | 直接复用 `compute_heat_flux_profile` | 维度无关 |
| DAF-α | 直接复用全部频域分析 | x = ω₁·τ_r 无量纲, 仅需板 ω₁ 和 τ_th |
| 时间积分 | 直接复用 `newmark_step_v16` | 维度无关 |
| 后处理 | 扩展 `run_validation` 框架 | 输出结构一致 |
| 总新代码 | ~1800 行 (25 新文件 + 修改 3 文件) | 8–12 天工作量 |
| 复用率 | ~40% (8 个核心模块直接复用) | 热流/DAF/Newmark/FFT/稳定求解 |

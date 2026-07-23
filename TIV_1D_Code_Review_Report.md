# 一维杆件热致振动 MATLAB 项目 — 代码审查报告

> 日期: 2026-07-01 | 状态: 只读分析, 待确认后修改

---

## 1. 项目文件结构

```
TIV_manuscript_Code/
│
├── matlab_code/                           # 核心代码 (20 个 .m 文件)
│   │
│   ├── [主程序入口]
│   │   ├── ThermalResponseAnalysisSystem_v20.m   # 1D GUI 主程序 (~4100行)
│   │   ├── run_validation.m                      # CLI 验证脚本
│   │   └── run_validation_v2.m                   # 深度诊断脚本
│   │
│   ├── [核心求解器]
│   │   ├── performThermalAnalysis_Enhanced.m     # 核心 FEM 求解器 (~2500行)
│   │   │   ├── vibration_analysis_module()       #   热致振动
│   │   │   ├── deformation_analysis_module()     #   热变形
│   │   │   ├── flutter_analysis_module()         #   热颤振
│   │   │   ├── coupled_vibration_with_flux_v16() #   耦合时间推进
│   │   │   ├── uncoupled_vibration_with_flux_v18()#  非耦合时间推进
│   │   │   ├── newmark_step_v16()                #   Newmark 单步
│   │   │   ├── assemble_stiffmass()              #   刚度+质量矩阵
│   │   │   ├── compute_thermal_load_with_flux()  #   热弯矩→等效节点力
│   │   │   ├── compute_angle()                   #   太阳入射角
│   │   │   ├── compute_heat_flux_profile()       #   热流时间历程
│   │   │   ├── compute_boley_parameters()        #   Boley 参数
│   │   │   ├── extract_frequency_high_precision()#   FFT 频谱
│   │   │   ├── build_damping_matrix_unified()    #   阻尼矩阵
│   │   │   └── stable_solve()                    #   稳定线性求解
│   │   │
│   │   ├── [独立模块]
│   │   ├── compute_theoretical_f1.m              # FEM 特征值基频
│   │   ├── compute_heat_flux_profile.m           # 热流时间历程 (独立版)
│   │   ├── daf_f_spectral.m                      # f(α) 频谱衰减因子
│   │   ├── daf_alpha_improved_v20.m              # DAF-α 工程准则
│   │   ├── TIV_Model.m                           # 统一模型接口
│   │   ├── TIV_solve.m                           # 求解分派
│   │   ├── element_factory.m                     # 单元工厂
│   │   └── model_to_params.m                     # model→params 转换
│   │
│   ├── [显示模块]
│   │   ├── displayDAFAlphaResults_v201.m         # DAF-α 结果展示
│   │   └── displayFrequencyDomainAnalysis.m      # 频域能量分析显示
│   │
│   ├── [占位/辅助]
│   │   └── untitled.m                            # 频谱因子占位图
│   │
│   └── plate/                                    # 二维模块 (不在本次审查范围)
│
├── apps/TIV_2D_GUI.m                             # 二维 GUI
├── src/                                          # 重构后模块
├── tests/                                        # 测试脚本
└── results/                                      # 输出目录
```

---

## 2. 函数调用关系全景

### 2.1 1D GUI 调用链

```
ThermalResponseAnalysisSystem_v20()         ← GUI 主函数
│
├── [参数面板]
│   ├── getAnalysisParameters()  → params
│   └── previewCallback()        → 解析公式预览
│
├── [主要回调]
│   ├── calculateCallback()
│   │   └── performThermalAnalysis_Enhanced(params)
│   │       ├── vibration_analysis_module()    ← 模块 A
│   │       ├── deformation_analysis_module()  ← 模块 B
│   │       └── flutter_analysis_module()      ← 模块 C
│   │
│   ├── compareCallback()          → 重力对比
│   ├── responseCompareCallback()  → 响应类型对比
│   ├── dafAlphaScanCallback()     → DAF-α 扫描
│   ├── angleSweepCallback()       → 入射角扫描
│   ├── tempStudyCallback()        → 环境温度影响
│   ├── heatRateStudyCallback()    → 热流变化率影响
│   ├── threeZoneValidationCallback() → 三区间 FEM 验证
│   ├── fourModeCompareCallback()  → 四类热流对比
│   └── exportTxtCallback()        → TXT 导出
│
└── [显示函数] (17 tabs, ~40 axes)
    ├── displayVibrationResults()
    ├── displayDisplacementAnalysis()
    ├── displayFrequencyResultsEnhanced()
    ├── displayAngleResults()
    ├── displayFlutterResults()
    ├── displayDeformationResults()
    ├── displayCompareResults()
    ├── displayThreeZoneValidation()
    └── displayDAFAlphaResults_v23()
```

### 2.2 耦合/非耦合计算链路

```
vibration_analysis_module(params)
│
├── is_coupled == true?
│   ├── YES → coupled_vibration_with_flux_v16()
│   │   ├── [每时间步]
│   │   │   ├── compute_angle(u, ex, ey, ez, vsun, ne)  ← 位移→角度更新
│   │   │   ├── solve_coupled_temp_with_flux_v16()       ← 耦合温度场
│   │   │   │   ├── newton_temp_with_flux_v16()          ←   非线性辐射
│   │   │   │   └── compute_radiation_heat_with_flux_v16_pernode()
│   │   │   ├── compute_thermal_load_with_flux()         ← 热弯矩→节点力
│   │   │   └── newmark_step_v16()                       ← 时间推进
│   │   └── extract_frequency_high_precision()           ← FFT 后处理
│   │
│   └── NO  → uncoupled_vibration_with_flux_v18()
│       ├── [每时间步]
│       │   ├── 角度固定 (初始值, 不随位移变化)
│       │   ├── solve_uncoupled_temp_with_flux_v16()     ← 独立温度场
│       │   ├── compute_thermal_load_with_flux()         ← 热弯矩→节点力
│       │   └── newmark_step_v16()                       ← 时间推进
│       └── extract_frequency_high_precision()
```

### 2.3 耦合 vs 非耦合 — 核心差异

| 特性 | 耦合 (Coupled) | 非耦合 (Uncoupled) |
|------|---------------|-------------------|
| 太阳入射角 | 每步根据位移更新 `compute_angle()` | 固定初始值 |
| 温度场求解 | `solve_coupled_temp_with_flux_v16` (含角度反馈) | `solve_uncoupled_temp_with_flux_v16` |
| 热载荷 | 依赖于实时角度 | 依赖于初始角度 |
| 物理意义 | 热-结构双向耦合 (位移→角度→热流→温度→热弯矩→位移) | 单向 (热流→温度→热弯矩→位移) |

---

## 3. 一维文献案例库 — 可复现案例

### 3.1 已复现 (4 案例)

| # | 文献 | 结构 | 关键参数 | 文献值 | 代码结果 | 精度 |
|---|------|------|----------|--------|----------|------|
| C1 | 手稿基准 | 5.91m SS tube | d=21.84, t=0.235, Mt=5 | qs≈224mm | qs=**224mm** | ✅ |
| C2 | Fan[25] | 2.05m thin tube | d=15, t=0.15 | DYN=0.07-0.12mm | dyn=**0.33mm** | 同量级 |
| C3 | Bi[28] | 0.3m simulator | d=8, t=0.5 | DYN=9-25μm | dyn=**11μm** | ✅ |
| C4 | Thornton[9] | 12.9m HST boom | d=?, t=? | STAT=254mm | — | 参数不完整 |

### 3.2 可补充复现 (6 案例)

| # | 文献 | 可用参数 | 待补充 |
|---|------|----------|--------|
| C5 | Su[23] 空间桁架臂段 | L=2.79m, f1=1.75Hz, 0.5-2mm | 截面参数、热流条件 |
| C6 | 丁勇[14] HST 验证 | 260.5mm (无预应力), 359.8mm (有预应力) | 截面、预应力条件 |
| C7 | 张军徽[21] TIV 准则 | 梁参数 | 需查原文 |
| C8 | Yuan & Xiang[24] 热颤振 | 开口薄壁管 | 开口截面参数 |
| C9 | Shen & Hu[20] ANCF | 柔性梁 | ANCF 参数 |
| C10 | 严律豪 PCE 随机 | L=5.91m, -0.1~-0.5m TOTAL | 随机参数 |

### 3.3 无法复现的案例

| 文献 | 原因 |
|------|------|
| Boley[1] 1956 | 纯解析, 无数值参数 |
| Beam[2] 1969 | 实验报告, 无详细参数 |
| Foster[10] HST 指向 | 系统级 (姿态角, 非位移) |
| 韩若宇[32] 16m 天线 | 三维结构, 非一维 |
| 黄彦文[19] 开口杆 | 14 DOF 特殊单元 |

---

## 4. 代码质量评估

### 4.1 已验证正确的功能

| 功能 | 文件 | 验证状态 |
|------|------|----------|
| 热致振动分析 (耦合) | `vibration_analysis_module` → `coupled_vibration_with_flux_v16` | ✅ 手稿 Table 10 验证 |
| 热致振动分析 (非耦合) | `vibration_analysis_module` → `uncoupled_vibration_with_flux_v18` | ✅ run_validation_v2 |
| 热变形分析 | `deformation_analysis_module` | ✅ |
| 热颤振分析 | `flutter_analysis_module` | ✅ Graham/Boley 准则 |
| Newmark 积分 | `newmark_step_v16` | ✅ β=0.25, γ=0.5 |
| FFT 频谱 | `extract_frequency_high_precision` | ✅ 抛物线插值 |
| Boley 参数 | `compute_boley_parameters` | ✅ B=ω₁·τ_T (已修正) |
| DAF-α 准则 | `daf_alpha_improved_v20` | ✅ 4 模型 |
| f(α) 频谱 | `daf_f_spectral` | ✅ v24 限幅锁定 |
| 热流模型 | `compute_heat_flux_profile` | ✅ 4 模式 + cyclic |
| 基频计算 | `compute_theoretical_f1` | ✅ FEM 特征值 |

### 4.2 存在的问题

| # | 位置 | 问题 | 影响 |
|---|------|------|------|
| P1 | `coupled_vibration_with_flux_v16:928` | Boley 数公式已修正为 ω₁·τ_T | ✅ 已修复 |
| P2 | GUI `setJournalStyle` | grid off, TNR, 期刊格式 | ✅ 正确 |
| P3 | GUI 面板布局 | y+h ≤ 960, 无越界 | ✅ 正确 |
| P4 | `compute_heat_flux_profile` | 局部函数不可外部调用 | 已提取独立版 |

---

## 5. 耦合/非耦合链路验证

### 5.1 耦合链路验证

```
输入: L=5.91, d=0.02184, t=0.000235, I_max=1372, step
输出: qs=223.9mm, dyn=31.3mm, f1=0.0567Hz, DAF=1.14
验证: 与手稿 Table 10 一致 ✅

链路检查:
  ✓ compute_angle() → 每步更新角度
  ✓ solve_coupled_temp_with_flux_v16 → Newton 非线性辐射
  ✓ compute_thermal_load_with_flux → 热弯矩→等效节点力
  ✓ newmark_step_v16 → 稳定时间积分
  ✓ extract_frequency_high_precision → FFT 频谱
```

### 5.2 非耦合链路验证

```
输入: 同耦合参数, is_coupled=false
输出: qs=226.7mm, dyn=27.3mm, f1=0.0567Hz
验证: 略高的 qs (角度固定 → 不同热流吸收)

链路检查:
  ✓ 角度固定在初始值 (不调用 compute_angle)
  ✓ solve_uncoupled_temp_with_flux_v16 → 独立温度场
  ✓ 其他同耦合链路
```

### 5.3 结论

**耦合和非耦合计算链路均真实有效。** 两者差异体现在:
1. 耦合模型: 位移反馈到角度 → 热流吸收变化 → qs 略低
2. 非耦合模型: 角度固定 → qs 略高
3. 两者动态响应特征一致, 基频相同

---

## 6. 建议补充的文献案例

| 优先级 | 案例 | 需要参数 | 预计精度 |
|--------|------|----------|----------|
| **高** | Su[23] 2.79m 桁架臂段 | 截面、热流 | 量级对比 |
| **高** | 丁勇[14] 260.5mm 验证 | 预应力条件 | 量级对比 |
| **中** | 严律豪 PCE | L=5.91m 随机参数 | 统计对比 |
| **低** | Yuan[24] 开口管 | 开口截面参数 | 需新模型 |

---

## 7. 下一步行动

1. 补充 Su[23] 和 丁勇[14] 案例 → 运行验证
2. 为每个补充案例生成对标图和报告
3. 输出完整的 10 案例对比表
4. 待确认后开始修改

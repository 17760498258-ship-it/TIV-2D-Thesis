# ThermalResponseAnalysisSystem v20 — GUI Strict Reproduction Report

**Date**: 2026-07-08 13:40  
**Method**: Direct GUI UIAxes export via exportgraphics(), 600 DPI  

## Key Declarations

1. All images exported directly from GUI UIAxes
2. All parameters from GUI controls or code defaults
3. All callbacks triggered via feval() on GUI buttons
4. Parameter snapshots recorded for each function

## Parameter Comparison

| # | Parameter | GUI Default | Previous Script | Match? |
|---|-----------|------------|----------------|--------|
| 1 | 长度 L | 5.91 m | 5.91 m | YES |
| 2 | 直径 D | 0.02184 m | 0.02184 m | YES |
| 3 | 厚度 t | 0.000235 m | 0.0006 m | **NO** |
| 4 | 单元数 Ne | 10 | 10 | YES |
| 5 | 弹性模量 E | 193.0 GPa | 19.3 GPa | **NO** |
| 6 | 密度 rho | 7010 kg/m^3 | 7010 kg/m^3 | YES |
| 7 | 泊松比 nu | 0.3 | 0.3 | YES |
| 8 | 阻尼比 mu | 0.02 | 0.001 | **NO** |
| 9 | 比热容 c | 502 J/(kg.K) | 500 J/(kg.K) | **NO** |
| 10 | 导热系数 k | 16.61 W/(m.K) | 16 W/(m.K) | **NO** |
| 11 | 热膨胀系数 alpha | 1.613e-5 /K | 1.692e-5 /K | **NO** |
| 12 | 发射率 epsilon | 0.13 | 0.13 | YES |
| 13 | 初始温度 T0 | 173 K | 290 K | **NO** |
| 14 | 热流最大值 | 1372 W/m^2 | 1350 W/m^2 | **NO** |
| 15 | 热流上升时间 | 100 s | 100 s | YES |
| 16 | 时间步长 dt | 0.1 s | 0.25 s | **NO** |
| 17 | 仿真时长 t_end | 1000 s | 200 s | **NO** |
| 18 | 热流模式 | 阶跃(constant) | constant | **NO** |
| 19 | 计算类型 | 力热耦合计算 | 力热耦合计算 | YES |
| 20 | 重力开关 | 关闭 | 关闭 | YES |
| 21 | 重力加速度 g | 9.81 m/s^2 | 9.81 m/s^2 | YES |
| 22 | 轨道预设 | 手动设置 | 直接调用presets | **NO** |
| 23 | 截面类型 | 闭口圆形(Closed) | closed | **NO** |
| 24 | 分析类型 | 热致振动分析 | 热颤振分析 | **NO** |
| 25 | 材料选择 | User | 304SS | **NO** |

**15 parameters differ out of 25.**

## Root Cause Analysis

1. Previous script used hardcoded fallback parameters
2. Previous script called lower-level functions directly
3. Previous script created new figures instead of exporting UIAxes
4. Different unit conventions between scripts
5. Analysis type differed (热颤振 vs 热致振动)

## Function Results

### 1. Boley 参数分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig01_Boley_Parameter_Analysis_(a)_Boley_Number_Classical_vs_Effective.png](figures/Fig01_Boley_Parameter_Analysis_(a)_Boley_Number_Classical_vs_Effective.png)

![Fig01_Boley_Parameter_Analysis_(b)_DAF_Classical_vs_Effective.png](figures/Fig01_Boley_Parameter_Analysis_(b)_DAF_Classical_vs_Effective.png)

![Fig01_Boley_Parameter_Analysis_(c)_Effective_Thermal_Characteristic_Time.png](figures/Fig01_Boley_Parameter_Analysis_(c)_Effective_Thermal_Characteristic_Time.png)

### 2. 材料属性分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig02_Material_Property_Analysis_(a)_导热系数_k_vs_温度.png](figures/Fig02_Material_Property_Analysis_(a)_导热系数_k_vs_温度.png)

![Fig02_Material_Property_Analysis_(b)_热膨胀系数_α_vs_温度.png](figures/Fig02_Material_Property_Analysis_(b)_热膨胀系数_α_vs_温度.png)

![Fig02_Material_Property_Analysis_(c)_αk_比值_vs_温度_(TIV关键参数).png](figures/Fig02_Material_Property_Analysis_(c)_αk_比值_vs_温度_(TIV关键参数).png)

### 3. 轨道对比分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig03_Orbit_Comparison_Analysis_(a)_Boley_Number_by_Orbit.png](figures/Fig03_Orbit_Comparison_Analysis_(a)_Boley_Number_by_Orbit.png)

![Fig03_Orbit_Comparison_Analysis_(b)_DAF_by_Orbit.png](figures/Fig03_Orbit_Comparison_Analysis_(b)_DAF_by_Orbit.png)

![Fig03_Orbit_Comparison_Analysis_(c)_Eclipse_Duration.png](figures/Fig03_Orbit_Comparison_Analysis_(c)_Eclipse_Duration.png)

### 4. 重力修正分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig04_Gravity_Correction_Analysis_(a)_Frequency_Correction_Factor.png](figures/Fig04_Gravity_Correction_Analysis_(a)_Frequency_Correction_Factor.png)

![Fig04_Gravity_Correction_Analysis_(b)_Ground_vs_Orbit_Frequency.png](figures/Fig04_Gravity_Correction_Analysis_(b)_Ground_vs_Orbit_Frequency.png)

![Fig04_Gravity_Correction_Analysis_(c)_Boley_Gravity_vs_Orbit.png](figures/Fig04_Gravity_Correction_Analysis_(c)_Boley_Gravity_vs_Orbit.png)

### 5. 分离度量对比

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig05_Separation_Metric_Comparison_(a)_RMS_Separation_Ratio_η.png](figures/Fig05_Separation_Metric_Comparison_(a)_RMS_Separation_Ratio_η.png)

![Fig05_Separation_Metric_Comparison_(b)_DAF_Extracted_vs_Theory.png](figures/Fig05_Separation_Metric_Comparison_(b)_DAF_Extracted_vs_Theory.png)

![Fig05_Separation_Metric_Comparison_(c)_Energy_Partition.png](figures/Fig05_Separation_Metric_Comparison_(c)_Energy_Partition.png)

### 6. 参数灵敏度分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig06_Parameter_Sensitivity_Analysis_(a)_Boley_灵敏度_(基准_B367).png](figures/Fig06_Parameter_Sensitivity_Analysis_(a)_Boley_灵敏度_(基准_B367).png)

![Fig06_Parameter_Sensitivity_Analysis_(b)_DAF_灵敏度_(基准_DAF10272).png](figures/Fig06_Parameter_Sensitivity_Analysis_(b)_DAF_灵敏度_(基准_DAF10272).png)

![Fig06_Parameter_Sensitivity_Analysis_(c)_灵敏度排序_ΔBB_base_.png](figures/Fig06_Parameter_Sensitivity_Analysis_(c)_灵敏度排序_ΔBB_base_.png)

### 7. 计算性能分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig07_Computational_Performance_Analysis_(a)_自适应步长分布预测.png](figures/Fig07_Computational_Performance_Analysis_(a)_自适应步长分布预测.png)

![Fig07_Computational_Performance_Analysis_(b)_温度变化率_vs_时间.png](figures/Fig07_Computational_Performance_Analysis_(b)_温度变化率_vs_时间.png)

![Fig07_Computational_Performance_Analysis_(c)_固定_vs_自适应_步数时间对比.png](figures/Fig07_Computational_Performance_Analysis_(c)_固定_vs_自适应_步数时间对比.png)

### 8. 逃逸时间分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig08_Escape_Time_Analysis_(a)_Displacement__无逃逸__全程稳定.png](figures/Fig08_Escape_Time_Analysis_(a)_Displacement__无逃逸__全程稳定.png)

![Fig08_Escape_Time_Analysis_(b)_Envelope__γ_dorm00000_γ_post-00003.png](figures/Fig08_Escape_Time_Analysis_(b)_Envelope__γ_dorm00000_γ_post-00003.png)

![Fig08_Escape_Time_Analysis_(c)_t_esc_vs_Heat_Flux__Damping.png](figures/Fig08_Escape_Time_Analysis_(c)_t_esc_vs_Heat_Flux__Damping.png)

### 9. 多辐射源分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig09_Multi_Radiation_Source_Analysis_(a)_各轨道总热流对比.png](figures/Fig09_Multi_Radiation_Source_Analysis_(a)_各轨道总热流对比.png)

![Fig09_Multi_Radiation_Source_Analysis_(b)_辐射源占比_(Stacked).png](figures/Fig09_Multi_Radiation_Source_Analysis_(b)_辐射源占比_(Stacked).png)

![Fig09_Multi_Radiation_Source_Analysis_(c)_LEO_纯太阳_vs_全辐射源.png](figures/Fig09_Multi_Radiation_Source_Analysis_(c)_LEO_纯太阳_vs_全辐射源.png)

### 10. 复合材料分析

Status: PASS | Images: 3 | Data: Yes | Snapshot: Yes

![Fig10_Composite_Material_Analysis_(a)_等效弹性模量_E_eff.png](figures/Fig10_Composite_Material_Analysis_(a)_等效弹性模量_E_eff.png)

![Fig10_Composite_Material_Analysis_(b)_等效热膨胀系数_α_eff.png](figures/Fig10_Composite_Material_Analysis_(b)_等效热膨胀系数_α_eff.png)

![Fig10_Composite_Material_Analysis_(c)_αk_比值_(TIV_敏感参数).png](figures/Fig10_Composite_Material_Analysis_(c)_αk_比值_(TIV_敏感参数).png)

### 11. Hub-Beam 耦合分析

Status: PASS | Images: 4 | Data: Yes | Snapshot: Yes

![Fig11_Hub_Beam_Coupling_Analysis_(a)_f1_ratio_vs_SADA_Stiffness.png](figures/Fig11_Hub_Beam_Coupling_Analysis_(a)_f1_ratio_vs_SADA_Stiffness.png)

![Fig11_Hub_Beam_Coupling_Analysis_(b)_f1_ratio_vs_Hub_Inertia.png](figures/Fig11_Hub_Beam_Coupling_Analysis_(b)_f1_ratio_vs_Hub_Inertia.png)

![Fig11_Hub_Beam_Coupling_Analysis_(c)_Boley_Number_Hub_vs_Cantilever.png](figures/Fig11_Hub_Beam_Coupling_Analysis_(c)_Boley_Number_Hub_vs_Cantilever.png)

![Fig11_Hub_Beam_Coupling_Analysis_test_2.png](figures/Fig11_Hub_Beam_Coupling_Analysis_test_2.png)


# 二维 GUI 结果显示映射表 — TIV_2D_GUI v5.0

> 日期: 2026-06-28

| # | Tab | Axes 句柄 | 绘图函数 | results 字段 | 验证 | 导出图 |
|---|-----|----------|----------|-------------|------|--------|
| 1 | Overview | axO1,axO2,axO3 | showAll (line 274-279) | time,q_t,W_field,T_field,w_corner,w_center | ✅ | 01_overview |
| 2 | Time History | axTH1,axTH2 | showAll (line 282-292) | time,W_field,w_max,w_corner | ✅ | 02_time_history |
| 3 | Temperature | axTP1,axTP2 | showAll (line 295-301) | time,T_field | ✅ | 03_temperature_history |
| 4 | Field Contours | axFC1,axFC2 | showAll (line 304-312) | W_field(:,end),T_field(:,end) | ✅ | 04_field_contours |
| 5 | FFT | axFFT | showAll (line 315-321) | fft_freq,fft_amplitude,frequency | ✅ | 05_fft |
| 6 | Decomposition | axDC1,axDC2,axDC3 | showAll (line 324-329) | w_corner,dyn_amplitude,steady_deflection | ✅ | 06_decomposition |
| 7 | Model Compare | axMC1,axMC2 | multiCB (line 176) | 4× solve_2D_TIV_response → w_corner,q_t | ✅ | 02_heat_flux_models |
| 8 | BC Effects | axBC1,axBC2 | bcCB (line 197) | 3× solve_2D_TIV_response → W_field,f1_FEM | ✅ | 09_boundary_effect |
| 9 | Coupling | axCP1 | (via coupled checkbox) | Coupled/Uncoupled results | ⚠️ | 11_coupling_effect |
| 10 | Sensitivity | axSN1,axSN2 | sensCB (line 215) | h/α sweep → steady_deflection | ✅ | 12_parameter_sensitivity |
| 11 | Gravity | axGR1 | NOT IMPLEMENTED | — | ❌ | — |
| 12 | Data | resTbl | showAll (line 332) | steady_deflection,dynamic_amplitude,... | ✅ | 07_data_preview.csv |
| 13 | Report | repTxt | showAll (line 335) | summary,解析公式 | ✅ | 08_validation_report.txt |

## 验证状态汇总

| 类型 | 通过 | 待实现 | 总计 |
|------|------|--------|------|
| showAll 内部 Tabs | 7 | 0 | 7 |
| 按钮回调 Tabs | 4 | 1 (Gravity) | 5 |
| 数据/报告 | 2 | 0 | 2 |
| **总计** | **11** | **1** | **13** |

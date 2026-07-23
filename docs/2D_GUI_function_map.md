# 二维 GUI 功能映射表 — TIV_2D_GUI v5.0

> 日期: 2026-06-28

## GUI 控件 → 回调 → 后端 → 输出 对应表

| # | 控件 | 回调 | 后端函数 | results 字段 | 显示 Tab | 结果图 | 导出文件 | 测试 |
|---|------|------|----------|-------------|----------|--------|----------|------|
| 1 | ▶ Run | runCB | solve_2D_TIV_response | all 19 fields | 1-6,12,13 | 01_overview | Fig1-6 | ✅ |
| 2 | Preview | prevCB | 解析公式 | f1, tau_th, B0, DAF | 13 (Report) | — | — | ✅ |
| 3 | Multi-Model | multiCB | solve_2D_TIV_response ×4 | w_corner, q_t | 7 (Model Compare) | 02_heat_flux_models | — | ✅ |
| 4 | BC Compare | bcCB | solve_2D_TIV_response ×3 | W_field, f1_FEM | 8 (BC Effects) | 09_boundary_effect | — | ✅ |
| 5 | Sensitivity | sensCB | solve_2D_TIV_response ×10 | steady_deflection | 10 (Sensitivity) | 12_parameter_sensitivity | — | ✅ |
| 6 | DAF-α | dafCB | daf_alpha_improved_v20 | DAF_mat, alpha_vec | 8 (BC Effects) | — | — | ✅ |
| 7 | FFT Detail | fftCB | (show existing) | fft_freq, fft_amplitude | 5 (FFT) | 07_fft_spectrum | — | ⚠️ |
| 8 | Export | expCB | plot_2D_results | all | filesystem | all | Fig1-4 PNG/TIF | ✅ |
| 9 | Clear | clrCB | — | — | all | — | — | ✅ |
| 10 | Coupling | (via coupled checkbox) | solve_2D_TIV_response | — | 9 (Coupling) | 11_coupling_effect | — | ⚠️ |

## 结果 Tab → 显示内容 → 后端数据

| Tab | 内容 | 数据来源 | 真实/模拟 |
|-----|------|----------|----------|
| 1 Overview | q(t), w(t), T(t) | R.time, R.q_t, R.W_field, R.T_field | ✅ 真实 |
| 2 Time History | 多点位移 + total/qs/dyn | R.W_field, R.w_max | ✅ 真实 |
| 3 Temperature | T_center/Max/Mean + ΔT | R.T_field | ✅ 真实 |
| 4 Field Contours | w(x,y) + T(x,y) surf | R.W_field(:,end), R.T_field(:,end) | ✅ 真实 |
| 5 FFT | 频谱 + 主频标注 | R.fft_freq, R.fft_amplitude | ✅ 真实 |
| 6 Decomposition | Total/qs/dyn 三分量 | R.w_corner | ✅ 真实 |
| 7 Model Compare | 4 热流模型位移+热流 | multiCB → solve_2D_TIV_response ×4 | ✅ 真实 |
| 8 BC Effects | 3 BC 对比 + 频率条形图 | bcCB → solve_2D_TIV_response ×3 | ✅ 真实 |
| 9 Coupling | Coupled/Uncoupled | solve_2D_TIV_response ×2 | ⚠️ 需独立按钮 |
| 10 Sensitivity | h + α 影响曲线 | sensCB → solve_2D_TIV_response ×10 | ✅ 真实 |
| 11 Gravity | — | NOT IMPLEMENTED | ❌ |
| 12 Data | 结果表格 | R.* 标量字段 | ✅ 真实 |
| 13 Report | 验证报告 | R.summary + 解析公式 | ✅ 真实 |

## Feature Gallery 验证状态

| # | 结果图 | Iter 004 | 格式 |
|---|--------|----------|------|
| 01 | overview | ✅ | TNR, 600DPI |
| 02 | heat_flux_models | ✅ | TNR, 600DPI |
| 03 | temperature_history | ✅ | TNR, 600DPI |
| 04 | displacement_history_points | ✅ | TNR, 600DPI |
| 05 | temperature_contour_final | ✅ | TNR, 600DPI |
| 06 | displacement_contour_final | ✅ | TNR, 600DPI |
| 07 | fft_spectrum | ✅ | TNR, 600DPI |
| 08 | displacement_decomposition | ✅ | TNR, 600DPI |
| 09 | boundary_effect | ✅ | TNR, 600DPI |
| 10 | gravity_effect | ⚠️ | via coupled proxy |
| 11 | coupling_effect | ✅ | TNR, 600DPI |
| 12 | parameter_sensitivity | ✅ | TNR, 600DPI |
| 13 | data_table_preview.csv | ✅ | 10 cols |
| 14 | validation_report.txt | ✅ | |

## 尚未实现

| 功能 | 原因 | 优先级 |
|------|------|--------|
| Gravity (独立) | 需在 solver 中增加体力加载 | 中 |
| Eclipse 热流模式 | 可映射到 step+cyclic | 低 |
| 矢量图导出 embed | 需添加到 GUI | 低 |
| 参数实时导出量更新 | 需回调 | 低 |

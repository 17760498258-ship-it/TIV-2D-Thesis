# 01 项目文件清单审计

生成时间：2026-07-26T07:52:47.106480+00:00

## 范围与口径

- 根目录：`D:\CC——matlab\TIV_manuscript_Code`
- 扫描扩展名：`.m .mlapp .mat .csv .xlsx .json .txt .md .pdf .docx`
- 清单是在创建 `backup_before_codex_optimization` 后生成，因此包含该只读基线备份。
- “重复函数”是静态同名定义；是否真的覆盖必须以 MATLAB `which -all` 为准。
- “活动文件”统计排除了路径名含 `backup/legacy/old/deprecated/archive` 的目录，但 `audit/reanalysis/reviewed` 嵌套目录仍单独保留在风险清单中，因为错误的 `addpath(genpath(matlab_code))` 会把它们加入路径。

## 汇总

| 扩展名 | 数量 | 字节数 |
| --- | --- | --- |
| .csv | 317 | 24358463 |
| .docx | 21 | 18743369 |
| .json | 16 | 26667 |
| .m | 2274 | 41594693 |
| .mat | 50 | 14245646 |
| .md | 196 | 1400871 |
| .pdf | 178 | 10842364 |
| .txt | 214 | 7579613 |
| .xlsx | 5 | 54074 |

- 清单文件总数：**3271**
- MATLAB `.m` 文件：**2274**
- 静态活动候选 `.m` 文件：**727**
- 活动候选中的重复函数名：**108**
- 活动候选中的重复文件基名：**116**
- 主 GUI 文件内函数：**126**
- 主求解器文件内函数：**33**

## 重复函数定义

| 函数名 | 候选数 | 路径 |
| --- | --- | --- |
| TIV_2D_GUI | 3 | apps\TIV_2D_GUI.m<br>TIV_Project\apps\TIV_2D_GUI.m<br>TIV_Project\apps\TIV_2D_GUI_original.m |
| TIV_Model | 2 | matlab_code\TIV_Model.m<br>src\model_1D\TIV_Model.m |
| TIV_solve | 2 | matlab_code\TIV_solve.m<br>src\model_1D\TIV_solve.m |
| ThermalResponseAnalysisSystem_v22 | 16 | matlab_code\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m<br>matlab_code\ThermalResponseAnalysisSystem_v22.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_runtime_fix.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_unification.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_composite_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_gravity_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_growth_event_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_hub_beam_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_material_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_multi_radiation_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_sensitivity_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_before_separation_optimization.m<br>matlab_code\ThermalResponseAnalysisSystem_v22_verified.m<br>matlab_code\v22_verified_delivery\ThermalResponseAnalysisSystem_v22_verified.m |
| ThermalResponseAnalysisSystem_v22_optimized | 4 | matlab_code\ThermalResponseAnalysisSystem_v22_optimized.m<br>matlab_code\TIV_v22_optimized_audit\ThermalResponseAnalysisSystem_v22_optimized.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\ThermalResponseAnalysisSystem_v22_optimized.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\ThermalResponseAnalysisSystem_v22_optimized.m |
| ThermalResponseAnalysisSystem_v22_reviewed | 2 | matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22_reviewed.m |
| ThermalResponseAnalysisSystem_v25 | 3 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25.m<br>matlab_code\ThermalResponseAnalysisSystem_v25.m<br>TIV_Project\apps\ThermalResponseAnalysisSystem_v25.m |
| apply_journal_style_v28 | 2 | matlab_code\TIV_v22_optimized_audit\apply_journal_style_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\apply_journal_style_v28.m |
| build_escape_result_table_v24 | 4 | matlab_code\src\escape\build_escape_result_table_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\build_escape_result_table_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\build_escape_result_table_v24.m<br>matlab_code\v22_verified_delivery\src\escape\build_escape_result_table_v24.m |
| case_template | 2 | matlab_code\v22_verified_delivery\validation_cases\case_template.m<br>matlab_code\validation_cases\case_template.m |
| classifyDAFAlphaRegime2D | 2 | src\model_2D\classifyDAFAlphaRegime2D.m<br>TIV_Project\src\model_2D\coupling\classifyDAFAlphaRegime2D.m |
| classifyHeatFluxOrbitSuitability | 2 | src\model_2D\classifyHeatFluxOrbitSuitability.m<br>TIV_Project\src\model_2D\coupling\classifyHeatFluxOrbitSuitability.m |
| classify_amplitude_regime_v24 | 5 | matlab_code\classify_amplitude_regime_v24.m<br>matlab_code\src\escape\classify_amplitude_regime_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\classify_amplitude_regime_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\classify_amplitude_regime_v24.m<br>matlab_code\v22_verified_delivery\src\escape\classify_amplitude_regime_v24.m |
| composite_material_database_v24 | 5 | matlab_code\composite_material_database_v24.m<br>matlab_code\src\composite\composite_material_database_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\composite_material_database_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\composite_material_database_v24.m<br>matlab_code\v22_verified_delivery\src\composite\composite_material_database_v24.m |
| computeDAFAlpha2D | 2 | src\model_2D\computeDAFAlpha2D.m<br>TIV_Project\src\model_2D\coupling\computeDAFAlpha2D.m |
| computeFrequencyEnergy2D | 2 | src\model_2D\computeFrequencyEnergy2D.m<br>TIV_Project\src\model_2D\coupling\computeFrequencyEnergy2D.m |
| computeThermalStress2D | 2 | src\model_2D\computeThermalStress2D.m<br>TIV_Project\src\model_2D\coupling\computeThermalStress2D.m |
| compute_boley_scan_v24 | 4 | matlab_code\src\boley\compute_boley_scan_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\boley\compute_boley_scan_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\compute_boley_scan_v24.m<br>matlab_code\v22_verified_delivery\src\boley\compute_boley_scan_v24.m |
| compute_boley_sensitivity_v23 | 4 | matlab_code\compute_boley_sensitivity_v23.m<br>matlab_code\TIV_v22_optimized_audit\compute_boley_sensitivity_v23.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_boley_sensitivity_v23.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_boley_sensitivity_v23.m |
| compute_composite_clt_v24 | 8 | matlab_code\compute_composite_clt_v24.m<br>matlab_code\src\composite\compute_composite_clt_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\compute_composite_clt_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\compute_composite_clt_v24.m<br>matlab_code\TIV_v22_optimized_audit\compute_composite_clt_v24.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_composite_clt_v24.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_composite_clt_v24.m<br>matlab_code\v22_verified_delivery\src\composite\compute_composite_clt_v24.m |
| compute_effective_boley_analytical | 3 | matlab_code\compute_effective_boley_analytical.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_effective_boley_analytical.m<br>src\common\compute_effective_boley_analytical.m |
| compute_escape_analysis_v23 | 3 | matlab_code\compute_escape_analysis_v23.m<br>matlab_code\results\escape_before_fix_compute_escape_analysis_v23.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_compute_escape_analysis_v23.m |
| compute_escape_analysis_v24 | 7 | matlab_code\src\escape\compute_escape_analysis_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\compute_escape_analysis_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\compute_escape_analysis_v24.m<br>matlab_code\TIV_v22_optimized_audit\src\escape\compute_escape_analysis_v24.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\src\escape\compute_escape_analysis_v24.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\src\escape\compute_escape_analysis_v24.m<br>matlab_code\v22_verified_delivery\src\escape\compute_escape_analysis_v24.m |
| compute_gravity_correction_v24 | 7 | matlab_code\compute_gravity_correction_v24.m<br>matlab_code\src\gravity\compute_gravity_correction_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\gravity\compute_gravity_correction_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\gravity\compute_gravity_correction_v24.m<br>matlab_code\TIV_v22_optimized_audit\compute_gravity_correction_v24.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_gravity_correction_v24.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_gravity_correction_v24.m |
| compute_heat_flux_profile | 6 | matlab_code\compute_heat_flux_profile.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_heat_flux_profile.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_heat_flux_profile.m<br>src\common\compute_heat_flux_profile.m<br>src\common\thermal_load_model.m<br>TIV_Project\src\common\compute_heat_flux_profile.m |
| compute_heat_flux_profile_v25 | 2 | matlab_code\compute_heat_flux_profile_v25.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_heat_flux_profile_v25.m |
| compute_hub_beam_frequency | 2 | matlab_code\compute_hub_beam_frequency.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_hub_beam_frequency.m |
| compute_hub_beam_v24 | 8 | matlab_code\compute_hub_beam_v24.m<br>matlab_code\src\hub\compute_hub_beam_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\hub\compute_hub_beam_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\hub\compute_hub_beam_v24.m<br>matlab_code\TIV_v22_optimized_audit\compute_hub_beam_v24.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_hub_beam_v24.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_hub_beam_v24.m<br>matlab_code\v22_verified_delivery\src\hub\compute_hub_beam_v24.m |
| compute_linear_stability_v24 | 4 | matlab_code\src\escape\compute_linear_stability_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\compute_linear_stability_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\compute_linear_stability_v24.m<br>matlab_code\v22_verified_delivery\src\escape\compute_linear_stability_v24.m |
| compute_material_analysis_v24 | 4 | matlab_code\src\material\compute_material_analysis_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\material\compute_material_analysis_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\material\compute_material_analysis_v24.m<br>matlab_code\v22_verified_delivery\src\material\compute_material_analysis_v24.m |
| compute_multi_radiation_v23 | 4 | matlab_code\compute_multi_radiation_v23.m<br>matlab_code\TIV_v22_optimized_audit\compute_multi_radiation_v23.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_multi_radiation_v23.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_multi_radiation_v23.m |
| compute_orbit_comparison_v24 | 7 | matlab_code\compute_orbit_comparison_v24.m<br>matlab_code\src\orbit\compute_orbit_comparison_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\orbit\compute_orbit_comparison_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\orbit\compute_orbit_comparison_v24.m<br>matlab_code\TIV_v22_optimized_audit\compute_orbit_comparison_v24.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_orbit_comparison_v24.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_orbit_comparison_v24.m |
| compute_probabilistic_risk_v22opt | 3 | matlab_code\TIV_v22_optimized_audit\compute_probabilistic_risk_v22opt.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_probabilistic_risk_v22opt.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_probabilistic_risk_v22opt.m |
| compute_separation_comparison_v23 | 4 | matlab_code\compute_separation_comparison_v23.m<br>matlab_code\TIV_v22_optimized_audit\compute_separation_comparison_v23.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_separation_comparison_v23.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_separation_comparison_v23.m |
| compute_separation_metrics | 3 | matlab_code\compute_separation_metrics.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_metrics.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_separation_metrics.m |
| compute_spectral_screening_v22opt | 3 | matlab_code\TIV_v22_optimized_audit\compute_spectral_screening_v22opt.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\compute_spectral_screening_v22opt.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_spectral_screening_v22opt.m |
| compute_theoretical_f1 | 3 | matlab_code\compute_theoretical_f1.m<br>src\common\compute_theoretical_f1.m<br>src\model_1D\compute_theoretical_f1.m |
| create_audit_tables | 2 | results\Claude对比分析\create_audit_tables.m<br>results\Claude对比分析\scripts\create_audit_tables.m |
| daf_alpha_improved_v20 | 2 | src\common\daf_alpha_improved_v20.m<br>TIV_Project\src\common\daf_alpha_improved_v20.m |
| daf_f_spectral | 2 | src\common\daf_f_spectral.m<br>TIV_Project\src\common\daf_f_spectral.m |
| detect_change_point_v24 | 4 | matlab_code\src\escape\detect_change_point_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\detect_change_point_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\detect_change_point_v24.m<br>matlab_code\v22_verified_delivery\src\escape\detect_change_point_v24.m |
| detect_engineering_event_v24 | 4 | matlab_code\src\escape\detect_engineering_event_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\detect_engineering_event_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\detect_engineering_event_v24.m<br>matlab_code\v22_verified_delivery\src\escape\detect_engineering_event_v24.m |
| detect_escape_time | 3 | matlab_code\detect_escape_time.m<br>matlab_code\results\escape_before_fix_detect_escape_time.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time.m |
| detect_escape_time_v21 | 3 | matlab_code\detect_escape_time_v21.m<br>matlab_code\results\escape_before_fix_detect_escape_time_v21.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time_v21.m |
| element_factory | 2 | matlab_code\element_factory.m<br>src\model_1D\element_factory.m |
| escapeTimeAnalysisCallback | 3 | matlab_code\src\escape\escape_callback_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\escape_callback_v24.m<br>matlab_code\v22_verified_delivery\src\escape\escape_callback_v24.m |
| estimate_growth_rate_robust_v24 | 4 | matlab_code\src\escape\estimate_growth_rate_robust_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\estimate_growth_rate_robust_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\estimate_growth_rate_robust_v24.m<br>matlab_code\v22_verified_delivery\src\escape\estimate_growth_rate_robust_v24.m |
| evaluateThermalBuckling2D | 2 | src\model_2D\evaluateThermalBuckling2D.m<br>TIV_Project\src\model_2D\stability\evaluateThermalBuckling2D.m |
| evaluate_boley | 3 | matlab_code\evaluate_boley.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\evaluate_boley.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\evaluate_boley.m |
| evaluate_boley_v25 | 2 | matlab_code\evaluate_boley_v25.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\evaluate_boley_v25.m |
| export_fig | 4 | results\Claude对比分析\enhanced_verification_part1_4.m<br>results\Claude对比分析\enhanced_verification_part5_7.m<br>results\Claude对比分析\run_all_verification_v21.m<br>results\Claude对比分析\run_all_verification_v21_complete.m |
| export_journal_figure_v28 | 2 | matlab_code\TIV_v22_optimized_audit\export_journal_figure_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\export_journal_figure_v28.m |
| export_results | 2 | src\common\export_results.m<br>TIV_Project\src\common\export_results.m |
| extract_cycle_amplitude_v24 | 4 | matlab_code\src\escape\extract_cycle_amplitude_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\extract_cycle_amplitude_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\extract_cycle_amplitude_v24.m<br>matlab_code\v22_verified_delivery\src\escape\extract_cycle_amplitude_v24.m |
| fft_analysis | 2 | src\common\fft_analysis.m<br>TIV_Project\src\common\fft_analysis.m |
| final_all_figures | 2 | results\Claude对比分析\final_all_figures.m<br>results\Claude对比分析\scripts\final_all_figures.m |
| generate_final_docx_report | 2 | results\Claude对比分析\generate_final_docx_report.m<br>results\Claude对比分析\scripts\generate_final_docx_report.m |
| generate_journal_figures_v28 | 2 | matlab_code\TIV_v22_optimized_audit\generate_journal_figures_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\generate_journal_figures_v28.m |
| gravity_correction_factor | 4 | matlab_code\gravity_correction_factor.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\gravity_correction_factor.m<br>src\common\gravity_correction_factor.m<br>TIV_Project\src\common\gravity_correction_factor.m |
| heatFluxModel | 2 | src\model_2D\heatFluxModel.m<br>TIV_Project\src\model_2D\thermal\heatFluxModel.m |
| heatFluxModel2D | 2 | src\model_2D\heatFluxModel2D.m<br>TIV_Project\src\model_2D\thermal\heatFluxModel2D.m |
| iif | 3 | 2D_code_review_results\generate_all_figures.m<br>run_validation_v2.m<br>tests\diagnose_2D_backend.m |
| iif_str | 3 | matlab_code\iif_str.m<br>matlab_code\validation_results_v20\comprehensive_test.m<br>matlab_code\validation_results_v20\comprehensive_test_v2.m |
| inverse_heat_flux_tikhonov_v28 | 2 | matlab_code\TIV_v22_optimized_audit\inverse_heat_flux_tikhonov_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\inverse_heat_flux_tikhonov_v28.m |
| jiang2025_hub_sada_dataset | 5 | matlab_code\jiang2025_hub_sada_dataset.m<br>matlab_code\src\hub\jiang2025_hub_sada_dataset.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\hub\jiang2025_hub_sada_dataset.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\hub\jiang2025_hub_sada_dataset.m<br>matlab_code\v22_verified_delivery\src\hub\jiang2025_hub_sada_dataset.m |
| journal_figures_final | 2 | results\Claude对比分析\journal_figures_final.m<br>results\Claude对比分析\scripts\journal_figures_final.m |
| laminate_CLT_v24 | 4 | matlab_code\src\composite\laminate_CLT_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\laminate_CLT_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\laminate_CLT_v24.m<br>matlab_code\v22_verified_delivery\src\composite\laminate_CLT_v24.m |
| local_bp | 6 | matlab_code\diagnose_boley_render.m<br>matlab_code\verify_blank_v28.m<br>matlab_code\verify_boley_final.m<br>matlab_code\verify_boley_runtime.m<br>matlab_code\verify_figd.m<br>matlab_code\verify_table_v25.m |
| local_default_params | 3 | matlab_code\test_boley_gui_integration.m<br>matlab_code\test_gravity_fem_check.m<br>matlab_code\test_gravity_regression.m |
| local_full_params | 2 | matlab_code\export_innovation_results.m<br>matlab_code\verify_all_innovations.m |
| master_journal_figures | 2 | results\Claude对比分析\master_journal_figures.m<br>results\Claude对比分析\scripts\master_journal_figures.m |
| material_database | 4 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\material_database.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\material_database.m<br>src\common\material_database.m<br>TIV_Project\src\common\material_database.m |
| model_to_params | 2 | matlab_code\model_to_params.m<br>src\model_1D\model_to_params.m |
| myok | 6 | examples\run_2D_TIV_optimized.m<br>run_2D_TIV_optimized.m<br>test_performThermalAnalysis2D_Enhanced.m<br>tests\test_performThermalAnalysis2D_Enhanced.m<br>TIV_Project\examples\isotropic_square_plate\run_2D_TIV_optimized.m<br>TIV_Project\tests\test_performThermalAnalysis2D_Enhanced.m |
| newmark_step | 2 | src\common\newmark_solver.m<br>TIV_Project\src\common\newmark_step.m |
| orbit_presets | 5 | matlab_code\orbit_presets.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\orbit_presets.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\orbit_presets.m<br>src\common\orbit_presets.m<br>TIV_Project\src\common\orbit_presets.m |
| orbit_presets_v25 | 5 | matlab_code\orbit_presets_v25.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\orbit_presets_v25.m<br>matlab_code\TIV_v22_optimized_audit\orbit_presets_v25.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\orbit_presets_v25.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\orbit_presets_v25.m |
| parse_numeric_vector3 | 5 | matlab_code\src\common\parse_numeric_vector3.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\common\parse_numeric_vector3.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\parse_numeric_vector3.m<br>matlab_code\v22_verified_delivery\src\common\parse_numeric_vector3.m<br>TIV_Project\src\common\parse_numeric_vector3.m |
| performThermalAnalysis2D_Enhanced | 2 | src\model_2D\performThermalAnalysis2D_Enhanced.m<br>TIV_Project\src\model_2D\performThermalAnalysis2D_Enhanced.m |
| performThermalAnalysis_Enhanced | 6 | matlab_code\performThermalAnalysis_Enhanced.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\performThermalAnalysis_Enhanced.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\performThermalAnalysis_Enhanced.m<br>matlab_code\TIV_v22_optimized_audit\performThermalAnalysis_Enhanced.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\performThermalAnalysis_Enhanced.m<br>src\model_1D\compute_1D_response.m |
| plate_params | 3 | src\model_2D\create_2D_plate_model.m<br>src\model_2D\plate_params.m<br>TIV_Project\src\model_2D\plate_params.m |
| plate_solver_2D_robust | 3 | 2D_plate_improvement_results\plate_solver_2D_robust.m<br>src\model_2D\plate_solver_2D_robust.m<br>TIV_Project\src\model_2D\plate_solver_2D_robust.m |
| plot_2D_results | 2 | src\model_2D\plot_2D_results.m<br>TIV_Project\src\model_2D\plot_2D_results.m |
| plot_boley_sci_v24 | 4 | matlab_code\src\boley\plot_boley_sci_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\boley\plot_boley_sci_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\plot_boley_sci_v24.m<br>matlab_code\v22_verified_delivery\src\boley\plot_boley_sci_v24.m |
| plot_material_sci_v24 | 4 | matlab_code\src\material\plot_material_sci_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\material\plot_material_sci_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\material\plot_material_sci_v24.m<br>matlab_code\v22_verified_delivery\src\material\plot_material_sci_v24.m |
| postprocess_2D_response | 2 | src\model_2D\postprocess_2D_response.m<br>TIV_Project\src\model_2D\postprocess_2D_response.m |
| render_boley_screening_v22 | 2 | matlab_code\render_boley_screening_v22.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\render_boley_screening_v22.m |
| run_escape_parameter_sweep_v24 | 5 | matlab_code\run_escape_parameter_sweep_v24.m<br>matlab_code\src\escape\run_escape_parameter_sweep_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\run_escape_parameter_sweep_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\run_escape_parameter_sweep_v24.m<br>matlab_code\v22_verified_delivery\src\escape\run_escape_parameter_sweep_v24.m |
| run_gui_callback_suite_v28 | 2 | matlab_code\TIV_v22_optimized_audit\run_gui_callback_suite_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\run_gui_callback_suite_v28.m |
| run_optimized_v22 | 3 | matlab_code\TIV_v22_optimized_audit\run_optimized_v22.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\run_optimized_v22.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\run_optimized_v22.m |
| run_static_audit_v28 | 2 | matlab_code\TIV_v22_optimized_audit\run_static_audit_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\run_static_audit_v28.m |
| separationMetricsCallback | 2 | matlab_code\new_separation_callback.m<br>matlab_code\separationMetricsCallback_v22.m |
| set_journal_style | 2 | src\common\plot_settings.m<br>TIV_Project\src\common\set_journal_style.m |
| simulate_lumped_temperature_v28 | 2 | matlab_code\TIV_v22_optimized_audit\simulate_lumped_temperature_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\simulate_lumped_temperature_v28.m |
| smoke_test_callbacks_v22opt | 3 | matlab_code\TIV_v22_optimized_audit\smoke_test_callbacks_v22opt.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\smoke_test_callbacks_v22opt.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\smoke_test_callbacks_v22opt.m |
| solve_prestressed_modal | 4 | matlab_code\solve_prestressed_modal.m<br>matlab_code\TIV_v22_optimized_audit\solve_prestressed_modal.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\solve_prestressed_modal.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\solve_prestressed_modal.m |
| solve_structural_modes | 3 | matlab_code\solve_structural_modes.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\solve_structural_modes.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\solve_structural_modes.m |
| test_CLT_core_v24 | 3 | matlab_code\tests\test_CLT_core_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_CLT_core_v24.m<br>matlab_code\v22_verified_delivery\tests\test_CLT_core_v24.m |
| test_cycle_amplitude_v24 | 3 | matlab_code\tests\test_cycle_amplitude_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_cycle_amplitude_v24.m<br>matlab_code\v22_verified_delivery\tests\test_cycle_amplitude_v24.m |
| test_growth_rate_v24 | 3 | matlab_code\tests\test_growth_rate_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_growth_rate_v24.m<br>matlab_code\v22_verified_delivery\tests\test_growth_rate_v24.m |
| test_hub_beam_core_v24 | 3 | matlab_code\tests\test_hub_beam_core_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_hub_beam_core_v24.m<br>matlab_code\v22_verified_delivery\tests\test_hub_beam_core_v24.m |
| tiv_default_params_v28 | 2 | matlab_code\TIV_v22_optimized_audit\tiv_default_params_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\tiv_default_params_v28.m |
| tiv_startup_v25_1 | 2 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25_1.m |
| unified_result_structure | 4 | matlab_code\src\common\unified_result_structure.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\common\unified_result_structure.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\unified_result_structure.m<br>matlab_code\v22_verified_delivery\src\common\unified_result_structure.m |
| validate_escape_numerics_v24 | 4 | matlab_code\src\escape\validate_escape_numerics_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\validate_escape_numerics_v24.m<br>matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\validate_escape_numerics_v24.m<br>matlab_code\v22_verified_delivery\src\escape\validate_escape_numerics_v24.m |
| validate_optimized_v22 | 3 | matlab_code\TIV_v22_optimized_audit\validate_optimized_v22.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\validate_optimized_v22.m<br>matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\validate_optimized_v22.m |
| validate_result_physics | 2 | tests\validate_result_physics.m<br>TIV_Project\tests\validate_result_physics.m |
| verify_gui_layout_v28 | 2 | matlab_code\TIV_v22_optimized_audit\verify_gui_layout_v28.m<br>matlab_code\TIV_v22_optimized_reanalysis_v28\verify_gui_layout_v28.m |

## 文件名与首个函数名不一致

| 文件路径 | 首个函数名 |
| --- | --- |
| 2D_code_improvement_results\backup\plate_heat_flux_backup.m | plate_heat_flux |
| 2D_code_improvement_results\backup\plate_params_backup.m | plate_params |
| 2D_code_improvement_results\backup\plate_solver_2D_backup.m | plate_solver_2D |
| 2D_code_improvement_results\backup\solve_2D_TIV_response_backup.m | solve_2D_TIV_response |
| 2D_code_review_results\generate_all_figures.m | iif |
| backup_before_2D_literature_based_optimization\common\newmark_solver.m | newmark_step |
| backup_before_2D_literature_based_optimization\common\plot_settings.m | set_journal_style |
| backup_before_2D_literature_based_optimization\common\thermal_load_model.m | compute_heat_flux_profile |
| backup_before_2D_literature_based_optimization\model_2D\compute_2D_thermal_load.m | plate_heat_flux |
| backup_before_2D_literature_based_optimization\model_2D\create_2D_plate_model.m | plate_params |
| backup_before_2D_literature_based_optimization\model_2D\plate_analysis_modules.m | plate_angle_sweep |
| backup_before_2D_literature_based_optimization\model_2D\solve_2D_plate_response.m | plate_solver_2D |
| backup_before_2D_literature_based_optimization\plate\plate_analysis_modules.m | plate_angle_sweep |
| backup_before_2D_literature_based_optimization\plate\plate_static_demo.m | solve_grillage_plate |
| backup_before_2D_literature_based_optimization\TIV_2D_GUI_original_backup.m | TIV_2D_GUI |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\apps\ThermalResponseAnalysisSystem_v25.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\examples\isotropic_square_plate\run_2D_TIV_optimized.m | myok |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\newmark_solver.m | newmark_step |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate\assemble_plate_system.m | assemble_plate_stiffness_mass |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_analysis_modules.m | plate_angle_sweep |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_static_demo.m | solve_grillage_plate |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\run_tiv_2d_case.m | solve_2D_TIV_response |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\compute_2D_thermal_load.m | plate_heat_flux |
| backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\test_performThermalAnalysis2D_Enhanced.m | myok |
| backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time.m | detect_escape_time |
| backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\debug_growth2.m | debug_esc_params2 |
| backup_before_codex_optimization\matlab_code\debug_growth_v24.m | debug_esc_params |
| backup_before_codex_optimization\matlab_code\debug_prestress.m | debug_default_params |
| backup_before_codex_optimization\matlab_code\diagnose_boley_render.m | local_bp |
| backup_before_codex_optimization\matlab_code\diagnose_inv_render.m | local_tiv |
| backup_before_codex_optimization\matlab_code\export_innovation_results.m | local_full_params |
| backup_before_codex_optimization\matlab_code\legacy_v20\build_final_report_simple.m | iif_str |
| backup_before_codex_optimization\matlab_code\legacy_v20\debug_gui_axes.m | findButtonByText |
| backup_before_codex_optimization\matlab_code\legacy_v20\demo_flutter_criterion_v21_tmp.m | conditional_str |
| backup_before_codex_optimization\matlab_code\legacy_v20\generate_final_report.m | generate_markdown_report |
| backup_before_codex_optimization\matlab_code\legacy_v20\strict_gui_final.m | findBtn |
| backup_before_codex_optimization\matlab_code\legacy_v20\strict_gui_reproduction_v20.m | findButtonByText |
| backup_before_codex_optimization\matlab_code\legacy_v20\strict_gui_reproduction_v20_fixed.m | findButtonByText |
| backup_before_codex_optimization\matlab_code\legacy_v20\verify_all_v21.m | base_params |
| backup_before_codex_optimization\matlab_code\legacy_v20\verify_flutter_v21_step1.m | create_test_params |
| backup_before_codex_optimization\matlab_code\new_boley_callback_v22.m | boleyAnalysisCallback |
| backup_before_codex_optimization\matlab_code\new_separation_callback.m | separationMetricsCallback |
| backup_before_codex_optimization\matlab_code\quick_hf_test.m | local_ivp |
| backup_before_codex_optimization\matlab_code\results\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| backup_before_codex_optimization\matlab_code\results\escape_before_fix_detect_escape_time.m | detect_escape_time |
| backup_before_codex_optimization\matlab_code\results\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| backup_before_codex_optimization\matlab_code\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\separationMetricsCallback_v22.m | separationMetricsCallback |
| backup_before_codex_optimization\matlab_code\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\test_boley_gui_integration.m | local_default_params |
| backup_before_codex_optimization\matlab_code\test_core_model.m | local_cm_params |
| backup_before_codex_optimization\matlab_code\test_gravity_fem_check.m | local_default_params |
| backup_before_codex_optimization\matlab_code\test_gravity_regression.m | local_default_params |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | detect_escape_time |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | compute_effective_boley_analytical |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | compute_heat_flux_profile |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | evaluate_boley |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | material_database |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | orbit_presets |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | performThermalAnalysis_Enhanced |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | solve_structural_modes |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22_reviewed |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time.m | detect_escape_time |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22_reviewed |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | detect_escape_time |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | compute_effective_boley_analytical |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | compute_heat_flux_profile |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | evaluate_boley |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | material_database |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | orbit_presets |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | performThermalAnalysis_Enhanced |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | solve_structural_modes |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22_reviewed |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25.m | tiv_startup_v25_1 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_runtime_fix.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_unification.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_composite_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_gravity_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_growth_event_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_hub_beam_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_material_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_multi_radiation_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_sensitivity_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_separation_optimization.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_verified.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| backup_before_codex_optimization\matlab_code\v22_verified_delivery\ThermalResponseAnalysisSystem_v22_verified.m | ThermalResponseAnalysisSystem_v22 |
| backup_before_codex_optimization\matlab_code\validate_tiv_innovations.m | local_tiv_params |
| backup_before_codex_optimization\matlab_code\validation_results_v20\comprehensive_test.m | iif_str |
| backup_before_codex_optimization\matlab_code\validation_results_v20\comprehensive_test_v2.m | iif_str |
| backup_before_codex_optimization\matlab_code\validation_results_v20\generate_docx_report.m | convertMarkdownToHtml |
| backup_before_codex_optimization\matlab_code\verify_all_innovations.m | local_full_params |
| backup_before_codex_optimization\matlab_code\verify_blank_v28.m | local_bp |
| backup_before_codex_optimization\matlab_code\verify_boley_final.m | local_bp |
| backup_before_codex_optimization\matlab_code\verify_boley_runtime.m | local_bp |
| backup_before_codex_optimization\matlab_code\verify_boley_v25.m | local_boley_params |
| backup_before_codex_optimization\matlab_code\verify_figd.m | local_bp |
| backup_before_codex_optimization\matlab_code\verify_growth_v24.m | local_esc_params |
| backup_before_codex_optimization\matlab_code\verify_gui_v22.m | default_params |
| backup_before_codex_optimization\matlab_code\verify_hub_v24.m | local_hub_params |
| backup_before_codex_optimization\matlab_code\verify_p0.m | get_test_params |
| backup_before_codex_optimization\matlab_code\verify_sens_v24.m | local_sens_params |
| backup_before_codex_optimization\matlab_code\verify_sep_v24.m | local_sep_params |
| backup_before_codex_optimization\matlab_code\verify_table_v25.m | local_bp |
| backup_before_codex_optimization\tests\diagnose_2D_backend.m | iif |
| backup_before_codex_optimization\tests\run_debug_2D_plate.m | findN |
| backup_before_codex_optimization\tests\test_performThermalAnalysis2D_Enhanced.m | myok |
| backup_before_reorganization\common\newmark_solver.m | newmark_step |
| backup_before_reorganization\common\plot_settings.m | set_journal_style |
| backup_before_reorganization\common\thermal_load_model.m | compute_heat_flux_profile |
| backup_before_reorganization\model_2D\compute_2D_thermal_load.m | plate_heat_flux |
| backup_before_reorganization\model_2D\create_2D_plate_model.m | plate_params |
| backup_before_reorganization\model_2D\plate_analysis_modules.m | plate_angle_sweep |
| backup_before_reorganization\model_2D\solve_2D_plate_response.m | plate_solver_2D |
| backup_before_reorganization\plate\plate_analysis_modules.m | plate_angle_sweep |
| backup_before_reorganization\plate\plate_static_demo.m | solve_grillage_plate |
| backup_before_v21_verified\build_final_report_simple.m | iif_str |
| backup_before_v21_verified\debug_gui_axes.m | findButtonByText |
| backup_before_v21_verified\demo_flutter_criterion_v21_tmp.m | conditional_str |
| backup_before_v21_verified\generate_final_report.m | generate_markdown_report |
| backup_before_v21_verified\strict_gui_final.m | findBtn |
| backup_before_v21_verified\strict_gui_reproduction_v20.m | findButtonByText |
| backup_before_v21_verified\strict_gui_reproduction_v20_fixed.m | findButtonByText |
| backup_before_v21_verified\ThermalResponseAnalysisSystem_v21_verified.m | ThermalResponseAnalysisSystem_v20 |
| backup_before_v21_verified\verify_all_v21.m | base_params |
| backup_before_v21_verified\verify_flutter_v21_step1.m | create_test_params |
| backup_v20_migration\TIV_2D_GUI_v5_backup.m | TIV_2D_GUI |
| backup_v20_migration\TIV_2D_GUI_v6_backup.m | TIV_2D_GUI_v6 |
| examples\run_2D_TIV_optimized.m | myok |
| legacy\TIV_2D_GUI_v6_archived.m | TIV_2D_GUI_v6 |
| matlab_code\backup_before_material_revision_20260717_150458\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time.m | detect_escape_time |
| matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\debug_growth2.m | debug_esc_params2 |
| matlab_code\debug_growth_v24.m | debug_esc_params |
| matlab_code\debug_prestress.m | debug_default_params |
| matlab_code\diagnose_boley_render.m | local_bp |
| matlab_code\diagnose_inv_render.m | local_tiv |
| matlab_code\export_innovation_results.m | local_full_params |
| matlab_code\legacy_v20\build_final_report_simple.m | iif_str |
| matlab_code\legacy_v20\debug_gui_axes.m | findButtonByText |
| matlab_code\legacy_v20\demo_flutter_criterion_v21_tmp.m | conditional_str |
| matlab_code\legacy_v20\generate_final_report.m | generate_markdown_report |
| matlab_code\legacy_v20\strict_gui_final.m | findBtn |
| matlab_code\legacy_v20\strict_gui_reproduction_v20.m | findButtonByText |
| matlab_code\legacy_v20\strict_gui_reproduction_v20_fixed.m | findButtonByText |
| matlab_code\legacy_v20\verify_all_v21.m | base_params |
| matlab_code\legacy_v20\verify_flutter_v21_step1.m | create_test_params |
| matlab_code\new_boley_callback_v22.m | boleyAnalysisCallback |
| matlab_code\new_separation_callback.m | separationMetricsCallback |
| matlab_code\quick_hf_test.m | local_ivp |
| matlab_code\results\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| matlab_code\results\escape_before_fix_detect_escape_time.m | detect_escape_time |
| matlab_code\results\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| matlab_code\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\separationMetricsCallback_v22.m | separationMetricsCallback |
| matlab_code\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\test_boley_gui_integration.m | local_default_params |
| matlab_code\test_core_model.m | local_cm_params |
| matlab_code\test_gravity_fem_check.m | local_default_params |
| matlab_code\test_gravity_regression.m | local_default_params |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | detect_escape_time |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | compute_effective_boley_analytical |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | compute_heat_flux_profile |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | evaluate_boley |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | material_database |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | orbit_presets |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | performThermalAnalysis_Enhanced |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | solve_structural_modes |
| matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22_reviewed |
| matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time.m | detect_escape_time |
| matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22_reviewed |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | compute_escape_analysis_v23 |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | detect_escape_time |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | detect_escape_time_v21 |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | compute_effective_boley_analytical |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | compute_heat_flux_profile |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | evaluate_boley |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | material_database |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | orbit_presets |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | performThermalAnalysis_Enhanced |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | solve_structural_modes |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | ThermalResponseAnalysisSystem_v22_reviewed |
| matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25.m | tiv_startup_v25_1 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_runtime_fix.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_unification.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_composite_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_gravity_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_growth_event_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_hub_beam_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_material_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_multi_radiation_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_sensitivity_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_before_separation_optimization.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\ThermalResponseAnalysisSystem_v22_verified.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\v22_verified_delivery\src\escape\escape_callback_v24.m | escapeTimeAnalysisCallback |
| matlab_code\v22_verified_delivery\ThermalResponseAnalysisSystem_v22_verified.m | ThermalResponseAnalysisSystem_v22 |
| matlab_code\validate_tiv_innovations.m | local_tiv_params |
| matlab_code\validation_results_v20\comprehensive_test.m | iif_str |
| matlab_code\validation_results_v20\comprehensive_test_v2.m | iif_str |
| matlab_code\validation_results_v20\generate_docx_report.m | convertMarkdownToHtml |
| matlab_code\verify_all_innovations.m | local_full_params |
| matlab_code\verify_blank_v28.m | local_bp |
| matlab_code\verify_boley_final.m | local_bp |
| matlab_code\verify_boley_runtime.m | local_bp |
| matlab_code\verify_boley_v25.m | local_boley_params |
| matlab_code\verify_figd.m | local_bp |
| matlab_code\verify_growth_v24.m | local_esc_params |
| matlab_code\verify_gui_v22.m | default_params |
| matlab_code\verify_hub_v24.m | local_hub_params |
| matlab_code\verify_p0.m | get_test_params |
| matlab_code\verify_sens_v24.m | local_sens_params |
| matlab_code\verify_sep_v24.m | local_sep_params |
| matlab_code\verify_table_v25.m | local_bp |
| results\Claude对比分析\enhanced_verification_part1_4.m | export_fig |
| results\Claude对比分析\enhanced_verification_part5_7.m | export_fig |
| results\Claude对比分析\figure_scripts\fix_margins_v2.m | sty |
| results\Claude对比分析\run_all_verification_v21.m | export_fig |
| results\Claude对比分析\run_all_verification_v21_complete.m | export_fig |
| run_2D_TIV_optimized.m | myok |
| run_validation_v2.m | iif |
| src\common\newmark_solver.m | newmark_step |
| src\common\plot_settings.m | set_journal_style |
| src\common\thermal_load_model.m | compute_heat_flux_profile |
| src\model_1D\compute_1D_response.m | performThermalAnalysis_Enhanced |
| src\model_2D\compute_2D_thermal_load.m | plate_heat_flux |
| src\model_2D\create_2D_plate_model.m | plate_params |
| src\model_2D\plate_analysis_modules.m | plate_angle_sweep |
| src\model_2D\plate_static_demo.m | solve_grillage_plate |
| src\model_2D\solve_2D_plate_response.m | plate_solver_2D |
| src\plotting\plot_journal_style.m | styleAx |
| test_performThermalAnalysis2D_Enhanced.m | myok |
| tests\diagnose_2D_backend.m | iif |
| tests\run_debug_2D_plate.m | findN |
| tests\test_performThermalAnalysis2D_Enhanced.m | myok |
| TIV_Project\apps\TIV_2D_GUI_original.m | TIV_2D_GUI |
| TIV_Project\backup_before_2D_physical_fix\apps\TIV_2D_GUI_original.m | TIV_2D_GUI |
| TIV_Project\backup_before_2D_physical_fix\tests\test_performThermalAnalysis2D_Enhanced.m | myok |
| TIV_Project\backup_before_GUI_v51_refactor\apps\TIV_2D_GUI_original.m | TIV_2D_GUI |
| TIV_Project\backup_before_GUI_v51_refactor\tests\test_performThermalAnalysis2D_Enhanced.m | myok |
| TIV_Project\backup_before_strict_2D_refactor\apps\TIV_2D_GUI_original.m | TIV_2D_GUI |
| TIV_Project\backup_before_strict_2D_refactor\examples\isotropic_square_plate\run_2D_TIV_optimized.m | myok |
| TIV_Project\backup_before_strict_2D_refactor\legacy\grillage_screening_solver.m | plate_solver_2D_robust |
| TIV_Project\backup_before_strict_2D_refactor\legacy\plate_analysis_modules.m | plate_angle_sweep |
| TIV_Project\backup_before_strict_2D_refactor\legacy\plate_static_demo.m | solve_grillage_plate |
| TIV_Project\backup_before_strict_2D_refactor\legacy\solve_2D_TIV_response_legacy.m | run_tiv_2d_case |
| TIV_Project\backup_before_strict_2D_refactor\tests\test_performThermalAnalysis2D_Enhanced.m | myok |
| TIV_Project\examples\isotropic_square_plate\run_2D_TIV_optimized.m | myok |
| TIV_Project\legacy\grillage_screening_solver.m | plate_solver_2D_robust |
| TIV_Project\legacy\plate_analysis_modules.m | plate_angle_sweep |
| TIV_Project\legacy\plate_static_demo.m | solve_grillage_plate |
| TIV_Project\legacy\solve_2D_TIV_response_legacy.m | run_tiv_2d_case |
| TIV_Project\tests\test_performThermalAnalysis2D_Enhanced.m | myok |

## 全量文件清单

| 编号 | 相对路径 | 扩展名 | 字节数 | 修改时间 UTC |
| --- | --- | --- | --- | --- |
| 1 | 2D_ANCF_progressive_plan\二维热致振动代码与ANCF渐进改进路线报告.md | .md | 16085 | 2026-07-08T09:41:59.769440+00:00 |
| 2 | 2D_code_improvement_results\backup\plate_heat_flux_backup.m | .m | 3033 | 2026-07-08T08:54:30.856649+00:00 |
| 3 | 2D_code_improvement_results\backup\plate_params_backup.m | .m | 8197 | 2026-07-08T08:54:30.805960+00:00 |
| 4 | 2D_code_improvement_results\backup\plate_solver_2D_backup.m | .m | 9499 | 2026-07-08T08:54:30.831658+00:00 |
| 5 | 2D_code_improvement_results\backup\solve_2D_TIV_response_backup.m | .m | 6861 | 2026-07-08T08:54:30.885649+00:00 |
| 6 | 2D_code_improvement_results\case1_time_series.csv | .csv | 55037 | 2026-07-08T09:05:08.643970+00:00 |
| 7 | 2D_code_improvement_results\case2_time_series.csv | .csv | 71846 | 2026-07-08T09:05:08.671974+00:00 |
| 8 | 2D_code_improvement_results\case3_time_series.csv | .csv | 54902 | 2026-07-08T09:05:08.691966+00:00 |
| 9 | 2D_code_improvement_results\generate_all_improved_figures.m | .m | 26309 | 2026-07-08T09:03:26.583816+00:00 |
| 10 | 2D_code_improvement_results\plate_solver_2D_improved.m | .m | 19254 | 2026-07-08T08:58:35.599029+00:00 |
| 11 | 2D_code_improvement_results\results_data.mat | .mat | 4083414 | 2026-07-08T09:05:08.441810+00:00 |
| 12 | 2D_code_improvement_results\run_log_improved.txt | .txt | 5912 | 2026-07-08T09:05:08.345636+00:00 |
| 13 | 2D_code_improvement_results\二维热致振动代码改进与验证报告.md | .md | 15262 | 2026-07-08T09:08:07.177898+00:00 |
| 14 | 2D_code_review_results\generate_all_figures.m | .m | 17036 | 2026-07-08T06:39:11.647176+00:00 |
| 15 | 2D_code_review_results\run_log.txt | .txt | 2864 | 2026-07-08T06:42:43.511975+00:00 |
| 16 | 2D_code_review_results\二维热致振动代码勘察与结果正确性分析报告.md | .md | 33647 | 2026-07-08T06:42:14.917963+00:00 |
| 17 | 2D_heatFlux_DAF_results\validation_data.mat | .mat | 2815952 | 2026-07-08T15:14:39.107014+00:00 |
| 18 | 2D_heatFlux_DAF_results\validation_report.txt | .txt | 21001 | 2026-07-08T13:57:07.782795+00:00 |
| 19 | 2D_heatFlux_DAF_results\validation_report_2D_DAF_alpha.txt | .txt | 23925 | 2026-07-08T15:14:39.108016+00:00 |
| 20 | 2D_plate_improvement_results\caseA_time_series.csv | .csv | 45559 | 2026-07-08T09:46:22.947929+00:00 |
| 21 | 2D_plate_improvement_results\caseB_time_series.csv | .csv | 72566 | 2026-07-08T09:46:22.972932+00:00 |
| 22 | 2D_plate_improvement_results\caseC_time_series.csv | .csv | 54693 | 2026-07-08T09:46:22.993194+00:00 |
| 23 | 2D_plate_improvement_results\plate_solver_2D_robust.m | .m | 13948 | 2026-07-08T09:44:48.637623+00:00 |
| 24 | 2D_plate_improvement_results\results_data.mat | .mat | 2971824 | 2026-07-08T09:46:23.061486+00:00 |
| 25 | 2D_plate_improvement_results\run_log.txt | .txt | 5694 | 2026-07-08T09:46:23.063489+00:00 |
| 26 | 2D_plate_improvement_results\传统二维板热致振动代码改进与验证报告.md | .md | 9627 | 2026-07-08T09:47:56.750508+00:00 |
| 27 | 2D_TIV_optimized_results\final_2D_TIV_optimization_report.txt | .txt | 9991 | 2026-07-08T15:43:00.035324+00:00 |
| 28 | 2D_TIV_optimized_results\results_data.mat | .mat | 2952802 | 2026-07-08T15:43:00.035324+00:00 |
| 29 | 2D_TIV_optimized_results\run_log.txt | .txt | 2782 | 2026-07-08T09:56:06.431298+00:00 |
| 30 | 2D_TIV_optimized_results\test_performThermalAnalysis2D_Enhanced_report.txt | .txt | 60003 | 2026-07-09T03:23:55.169968+00:00 |
| 31 | 2D_TIV_optimized_results\time_series.csv | .csv | 70932 | 2026-07-08T09:56:06.396218+00:00 |
| 32 | 2D_TIV_optimized_results\二维结构热致振动代码优化与验证报告.md | .md | 15321 | 2026-07-08T09:57:43.877304+00:00 |
| 33 | _tmp_4model.m | .m | 982 | 2026-07-09T08:03:42.359134+00:00 |
| 34 | _tmp_4model_test.m | .m | 963 | 2026-07-09T08:03:10.655125+00:00 |
| 35 | apps\TIV_2D_GUI.m | .m | 30902 | 2026-07-09T08:55:00.571694+00:00 |
| 36 | backup_before_2D_literature_based_optimization\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-09T04:05:41.144038+00:00 |
| 37 | backup_before_2D_literature_based_optimization\common\daf_f_spectral.m | .m | 2732 | 2026-07-09T04:05:41.138037+00:00 |
| 38 | backup_before_2D_literature_based_optimization\common\export_results.m | .m | 1597 | 2026-07-09T04:05:41.167039+00:00 |
| 39 | backup_before_2D_literature_based_optimization\common\fft_analysis.m | .m | 3199 | 2026-07-09T04:05:41.155038+00:00 |
| 40 | backup_before_2D_literature_based_optimization\common\newmark_solver.m | .m | 1994 | 2026-07-09T04:05:41.150039+00:00 |
| 41 | backup_before_2D_literature_based_optimization\common\plot_settings.m | .m | 1156 | 2026-07-09T04:05:41.162048+00:00 |
| 42 | backup_before_2D_literature_based_optimization\common\thermal_load_model.m | .m | 5987 | 2026-07-09T04:05:41.137039+00:00 |
| 43 | backup_before_2D_literature_based_optimization\model_2D\compute_2D_temperature.m | .m | 1564 | 2026-07-09T04:05:41.102038+00:00 |
| 44 | backup_before_2D_literature_based_optimization\model_2D\compute_2D_thermal_load.m | .m | 3162 | 2026-07-09T04:05:41.101038+00:00 |
| 45 | backup_before_2D_literature_based_optimization\model_2D\create_2D_plate_model.m | .m | 8314 | 2026-07-09T04:05:41.099039+00:00 |
| 46 | backup_before_2D_literature_based_optimization\model_2D\plate_analysis_modules.m | .m | 7466 | 2026-07-09T04:05:41.097037+00:00 |
| 47 | backup_before_2D_literature_based_optimization\model_2D\plot_2D_results.m | .m | 8098 | 2026-07-09T04:05:41.098039+00:00 |
| 48 | backup_before_2D_literature_based_optimization\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-09T04:05:41.097037+00:00 |
| 49 | backup_before_2D_literature_based_optimization\model_2D\solve_2D_plate_response.m | .m | 11506 | 2026-07-09T04:05:41.099039+00:00 |
| 50 | backup_before_2D_literature_based_optimization\model_2D\solve_2D_TIV_response.m | .m | 6861 | 2026-07-09T04:05:41.101038+00:00 |
| 51 | backup_before_2D_literature_based_optimization\performThermalAnalysis2D_Enhanced.m | .m | 15367 | 2026-07-09T04:05:41.268038+00:00 |
| 52 | backup_before_2D_literature_based_optimization\performThermalAnalysis_Enhanced.m | .m | 90386 | 2026-07-09T04:05:41.203056+00:00 |
| 53 | backup_before_2D_literature_based_optimization\plate\assemble_plate_stiffness_mass.m | .m | 9388 | 2026-07-09T04:05:41.061038+00:00 |
| 54 | backup_before_2D_literature_based_optimization\plate\plate_analysis_modules.m | .m | 7466 | 2026-07-09T04:05:41.063038+00:00 |
| 55 | backup_before_2D_literature_based_optimization\plate\plate_export.m | .m | 9466 | 2026-07-09T04:05:41.062039+00:00 |
| 56 | backup_before_2D_literature_based_optimization\plate\plate_heat_flux.m | .m | 3033 | 2026-07-09T04:05:41.061038+00:00 |
| 57 | backup_before_2D_literature_based_optimization\plate\plate_params.m | .m | 8197 | 2026-07-09T04:05:41.065039+00:00 |
| 58 | backup_before_2D_literature_based_optimization\plate\plate_solver_2D.m | .m | 9499 | 2026-07-09T04:05:41.062039+00:00 |
| 59 | backup_before_2D_literature_based_optimization\plate\plate_static_demo.m | .m | 13553 | 2026-07-09T04:05:41.065039+00:00 |
| 60 | backup_before_2D_literature_based_optimization\plate_solver_2D_robust.m | .m | 13948 | 2026-07-09T04:05:41.295037+00:00 |
| 61 | backup_before_2D_literature_based_optimization\ThermalResponseAnalysisSystem_v20.m | .m | 258103 | 2026-07-09T04:05:41.238038+00:00 |
| 62 | backup_before_2D_literature_based_optimization\TIV_2D_GUI_original_backup.m | .m | 23202 | 2026-07-09T04:40:43.215838+00:00 |
| 63 | backup_before_2D_literature_based_optimization\TIV_2D_GUI_v6.m | .m | 29361 | 2026-07-09T04:05:41.032037+00:00 |
| 64 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\apps\ThermalResponseAnalysisSystem_v25.m | .m | 213811 | 2026-07-22T09:36:29.026709+00:00 |
| 65 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\apps\TIV_2D_GUI.m | .m | 31044 | 2026-07-22T09:36:29.027826+00:00 |
| 66 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\examples\cylindrical_shell_panel\README.md | .md | 149 | 2026-07-22T09:36:29.040407+00:00 |
| 67 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\examples\honeycomb_solar_array\README.md | .md | 189 | 2026-07-22T09:36:29.037403+00:00 |
| 68 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\examples\isotropic_square_plate\example_2D_plate_TIV.m | .m | 829 | 2026-07-22T09:36:29.039409+00:00 |
| 69 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\examples\isotropic_square_plate\run_2D_TIV_optimized.m | .m | 11772 | 2026-07-22T09:36:29.038408+00:00 |
| 70 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\examples\laminated_plate\README.md | .md | 173 | 2026-07-22T09:36:29.042408+00:00 |
| 71 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\compute_heat_flux_profile.m | .m | 8372 | 2026-07-22T09:36:28.972973+00:00 |
| 72 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-22T09:36:28.966085+00:00 |
| 73 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\daf_f_spectral.m | .m | 2742 | 2026-07-22T09:36:28.970851+00:00 |
| 74 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\export_results.m | .m | 1597 | 2026-07-22T09:36:28.964925+00:00 |
| 75 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\fft_analysis.m | .m | 3199 | 2026-07-22T09:36:28.969813+00:00 |
| 76 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\get_plot_colors.m | .m | 293 | 2026-07-22T09:36:28.973490+00:00 |
| 77 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\get_plot_linestyles.m | .m | 135 | 2026-07-22T09:36:28.968152+00:00 |
| 78 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\gravity_correction_factor.m | .m | 3754 | 2026-07-22T09:36:28.962924+00:00 |
| 79 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\journal_plot_style.m | .m | 1215 | 2026-07-22T09:36:28.962924+00:00 |
| 80 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\material_database.m | .m | 4602 | 2026-07-22T09:36:28.963924+00:00 |
| 81 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\newmark_solver.m | .m | 1994 | 2026-07-22T09:36:28.969293+00:00 |
| 82 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\orbit_presets.m | .m | 4183 | 2026-07-22T09:36:28.971366+00:00 |
| 83 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\save_figure.m | .m | 372 | 2026-07-22T09:36:28.967117+00:00 |
| 84 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\common\set_journal_style.m | .m | 424 | 2026-07-22T09:36:28.967635+00:00 |
| 85 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-22T09:36:28.976638+00:00 |
| 86 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-22T09:36:28.976117+00:00 |
| 87 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\compute_2d_boley_metrics.m | .m | 4011 | 2026-07-22T09:36:28.980341+00:00 |
| 88 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\compute_2d_daf_zones.m | .m | 252 | 2026-07-22T09:36:28.982340+00:00 |
| 89 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\compute_modal_coupling_matrix.m | .m | 599 | 2026-07-22T09:36:28.975602+00:00 |
| 90 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\compute_thermal_structural_modes.m | .m | 2795 | 2026-07-22T09:36:28.978335+00:00 |
| 91 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\computeDAFAlpha2D.m | .m | 9559 | 2026-07-22T09:36:28.979341+00:00 |
| 92 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-22T09:36:28.982340+00:00 |
| 93 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\computeThermalStress2D.m | .m | 3459 | 2026-07-22T09:36:28.981342+00:00 |
| 94 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\coupling\map_temperature_to_thermal_load.m | .m | 277 | 2026-07-22T09:36:28.983340+00:00 |
| 95 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\geometry\build_rectangular_plate_mesh.m | .m | 3144 | 2026-07-22T09:36:28.987341+00:00 |
| 96 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\geometry\build_shallow_shell_mesh.m | .m | 441 | 2026-07-22T09:36:28.986341+00:00 |
| 97 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\geometry\define_plate_boundary.m | .m | 2994 | 2026-07-22T09:36:28.986341+00:00 |
| 98 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\laminate\compute_laminate_abd.m | .m | 4756 | 2026-07-22T09:36:29.008339+00:00 |
| 99 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\laminate\compute_laminate_shear_matrix.m | .m | 1949 | 2026-07-22T09:36:29.006341+00:00 |
| 100 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\laminate\compute_thermal_resultants.m | .m | 1651 | 2026-07-22T09:36:29.007341+00:00 |
| 101 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\laminate\transform_lamina_properties.m | .m | 3149 | 2026-07-22T09:36:29.008339+00:00 |
| 102 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-22T09:36:28.998340+00:00 |
| 103 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate\apply_plate_bc.m | .m | 1336 | 2026-07-22T09:36:28.995340+00:00 |
| 104 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate\assemble_plate_system.m | .m | 9388 | 2026-07-22T09:36:28.996340+00:00 |
| 105 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate\element_mass_plate_q4.m | .m | 518 | 2026-07-22T09:36:28.994340+00:00 |
| 106 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate\element_mindlin_q4.m | .m | 992 | 2026-07-22T09:36:28.997341+00:00 |
| 107 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate\solve_plate_modes.m | .m | 3059 | 2026-07-22T09:36:28.997341+00:00 |
| 108 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_analysis_modules.m | .m | 7466 | 2026-07-22T09:36:28.989341+00:00 |
| 109 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_export.m | .m | 9466 | 2026-07-22T09:36:29.000340+00:00 |
| 110 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_params.m | .m | 8197 | 2026-07-22T09:36:28.988341+00:00 |
| 111 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_solver_2D_robust.m | .m | 13948 | 2026-07-22T09:36:29.004340+00:00 |
| 112 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plate_static_demo.m | .m | 13553 | 2026-07-22T09:36:29.005340+00:00 |
| 113 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\plot_2D_results.m | .m | 9217 | 2026-07-22T09:36:28.984340+00:00 |
| 114 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-22T09:36:28.984340+00:00 |
| 115 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\run_tiv_2d_case.m | .m | 6861 | 2026-07-22T09:36:28.999340+00:00 |
| 116 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\shell\assemble_shell_system.m | .m | 443 | 2026-07-22T09:36:29.002342+00:00 |
| 117 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\shell\compute_curvature_terms.m | .m | 407 | 2026-07-22T09:36:29.002342+00:00 |
| 118 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\shell\element_shallow_shell_q4.m | .m | 497 | 2026-07-22T09:36:29.003340+00:00 |
| 119 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\stability\compute_thermal_geometric_stiffness.m | .m | 1071 | 2026-07-22T09:36:28.991341+00:00 |
| 120 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\stability\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-22T09:36:28.990340+00:00 |
| 121 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\stability\solve_nonlinear_transient_plate.m | .m | 707 | 2026-07-22T09:36:28.992341+00:00 |
| 122 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\stability\solve_postbuckling_equilibrium.m | .m | 541 | 2026-07-22T09:36:28.991341+00:00 |
| 123 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\stability\solve_thermal_buckling.m | .m | 249 | 2026-07-22T09:36:28.993340+00:00 |
| 124 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\apply_radiation_boundary.m | .m | 1696 | 2026-07-22T09:36:29.009341+00:00 |
| 125 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\assemble_thermal_2d.m | .m | 466 | 2026-07-22T09:36:29.015340+00:00 |
| 126 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\build_surface_heat_flux.m | .m | 248 | 2026-07-22T09:36:29.016340+00:00 |
| 127 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\compute_2D_thermal_load.m | .m | 3162 | 2026-07-22T09:36:29.015340+00:00 |
| 128 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\element_heat_q4.m | .m | 638 | 2026-07-22T09:36:29.012341+00:00 |
| 129 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\heatFluxModel.m | .m | 4777 | 2026-07-22T09:36:29.013342+00:00 |
| 130 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\heatFluxModel2D.m | .m | 5203 | 2026-07-22T09:36:29.014341+00:00 |
| 131 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\recover_through_thickness_temperature.m | .m | 1776 | 2026-07-22T09:36:29.011341+00:00 |
| 132 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 7923 | 2026-07-22T09:36:29.011341+00:00 |
| 133 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\plotting\plot_buckling_path.m | .m | 298 | 2026-07-22T09:36:29.021341+00:00 |
| 134 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\plotting\plot_deflection_surface.m | .m | 1867 | 2026-07-22T09:36:29.019340+00:00 |
| 135 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\plotting\plot_frequency_temperature.m | .m | 346 | 2026-07-22T09:36:29.020340+00:00 |
| 136 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\plotting\plot_modal_energy_map.m | .m | 400 | 2026-07-22T09:36:29.020340+00:00 |
| 137 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\plotting\plot_modal_shapes_2d.m | .m | 339 | 2026-07-22T09:36:29.017341+00:00 |
| 138 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\plotting\plot_temperature_contour.m | .m | 2825 | 2026-07-22T09:36:29.018340+00:00 |
| 139 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\utils\audit_units.m | .m | 3174 | 2026-07-22T09:36:29.023340+00:00 |
| 140 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\utils\export_results_2d.m | .m | 2657 | 2026-07-22T09:36:29.024340+00:00 |
| 141 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\src\utils\validate_case_2d.m | .m | 5773 | 2026-07-22T09:36:29.024340+00:00 |
| 142 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\compare_2D_with_literature.m | .m | 13877 | 2026-07-22T09:36:29.033265+00:00 |
| 143 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-22T09:36:29.030436+00:00 |
| 144 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\run_validation_2D_backend.m | .m | 3480 | 2026-07-22T09:36:29.029386+00:00 |
| 145 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\run_validation_2D_plate.m | .m | 7440 | 2026-07-22T09:36:29.032228+00:00 |
| 146 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\test_heatFluxModel.m | .m | 1276 | 2026-07-22T09:36:29.031467+00:00 |
| 147 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-22T09:36:29.034297+00:00 |
| 148 | backup_before_2D_refactor\TIV_Project_backup_20260722_173628\tests\validate_result_physics.m | .m | 17344 | 2026-07-22T09:36:29.035845+00:00 |
| 149 | backup_before_codex_optimization\backup_manifest_sha256.csv | .csv | 148991 | 2026-07-26T06:15:30.623281+00:00 |
| 150 | backup_before_codex_optimization\git_status_before.txt | .txt | 2954 | 2026-07-26T06:15:24.333269+00:00 |
| 151 | backup_before_codex_optimization\matlab_code\adapt_time_step.m | .m | 2704 | 2026-07-04T15:15:54.033788+00:00 |
| 152 | backup_before_codex_optimization\matlab_code\adapt_time_step_v21.m | .m | 3133 | 2026-07-11T05:12:38.607921+00:00 |
| 153 | backup_before_codex_optimization\matlab_code\analyze_thermal_response_stability_v22.m | .m | 7010 | 2026-07-14T02:35:08.964748+00:00 |
| 154 | backup_before_codex_optimization\matlab_code\assemble_geometric_stiffness_beam.m | .m | 2947 | 2026-07-19T12:28:36.196620+00:00 |
| 155 | backup_before_codex_optimization\matlab_code\audit_phase0_v22.m | .m | 5972 | 2026-07-13T03:54:22.196386+00:00 |
| 156 | backup_before_codex_optimization\matlab_code\audit_phase1.m | .m | 6284 | 2026-07-12T04:39:34.440363+00:00 |
| 157 | backup_before_codex_optimization\matlab_code\audit_script_v21.m | .m | 7097 | 2026-07-11T04:24:39.635713+00:00 |
| 158 | backup_before_codex_optimization\matlab_code\backup_before_escape_fix_20260718_001728\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-17T16:17:28.912347+00:00 |
| 159 | backup_before_codex_optimization\matlab_code\backup_before_escape_fix_20260718_001728\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T16:17:28.891344+00:00 |
| 160 | backup_before_codex_optimization\matlab_code\backup_before_escape_fix_20260718_001728\ThermalResponseAnalysisSystem_v22.m | .m | 212089 | 2026-07-17T16:17:28.865864+00:00 |
| 161 | backup_before_codex_optimization\matlab_code\backup_before_gravity_revision_20260717_183821\ThermalResponseAnalysisSystem_v22.m | .m | 215691 | 2026-07-17T10:38:21.466768+00:00 |
| 162 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T07:04:58.603083+00:00 |
| 163 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\boley\plot_boley_sci_v24.m | .m | 9304 | 2026-07-17T07:04:58.605096+00:00 |
| 164 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T07:04:58.612097+00:00 |
| 165 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T07:04:58.611095+00:00 |
| 166 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T07:04:58.582979+00:00 |
| 167 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T07:04:58.585484+00:00 |
| 168 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T07:04:58.584487+00:00 |
| 169 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T07:04:58.600568+00:00 |
| 170 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-17T07:04:58.593066+00:00 |
| 171 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\compute_escape_analysis_v24.m | .m | 17007 | 2026-07-17T07:04:58.590067+00:00 |
| 172 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-17T07:04:58.596067+00:00 |
| 173 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-17T07:04:58.588052+00:00 |
| 174 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-17T07:04:58.594567+00:00 |
| 175 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-17T07:04:58.591567+00:00 |
| 176 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-17T07:04:58.592066+00:00 |
| 177 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-17T07:04:58.586992+00:00 |
| 178 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T07:04:58.597068+00:00 |
| 179 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-17T07:04:58.588557+00:00 |
| 180 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T07:04:58.608596+00:00 |
| 181 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T07:04:58.607096+00:00 |
| 182 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T07:04:58.648550+00:00 |
| 183 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-17T07:04:58.647040+00:00 |
| 184 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-17T07:04:58.649555+00:00 |
| 185 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T07:04:58.650061+00:00 |
| 186 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_150458\ThermalResponseAnalysisSystem_v22.m | .m | 216479 | 2026-07-17T07:04:58.546119+00:00 |
| 187 | backup_before_codex_optimization\matlab_code\backup_before_material_revision_20260717_180724\ThermalResponseAnalysisSystem_v22.m | .m | 214025 | 2026-07-17T10:07:24.329756+00:00 |
| 188 | backup_before_codex_optimization\matlab_code\backup_before_orbit_revision_20260717_183106\ThermalResponseAnalysisSystem_v22.m | .m | 214162 | 2026-07-17T10:31:06.284241+00:00 |
| 189 | backup_before_codex_optimization\matlab_code\backup_before_sensitivity_revision_20260717_190947\ThermalResponseAnalysisSystem_v22.m | .m | 216331 | 2026-07-17T11:09:47.132644+00:00 |
| 190 | backup_before_codex_optimization\matlab_code\backup_before_separation_fix\compute_separation_metrics.m | .m | 13982 | 2026-07-12T13:44:37.051193+00:00 |
| 191 | backup_before_codex_optimization\matlab_code\backup_before_separation_fix\compute_separation_metrics_v21.m | .m | 4794 | 2026-07-12T13:44:37.083199+00:00 |
| 192 | backup_before_codex_optimization\matlab_code\backup_before_separation_fix\performThermalAnalysis_Enhanced.m | .m | 90386 | 2026-07-12T13:44:37.124192+00:00 |
| 193 | backup_before_codex_optimization\matlab_code\backup_before_separation_fix\ThermalResponseAnalysisSystem_v21_verified.m | .m | 266025 | 2026-07-12T13:44:36.985667+00:00 |
| 194 | backup_before_codex_optimization\matlab_code\backup_before_separation_revision_20260717_184827\ThermalResponseAnalysisSystem_v22.m | .m | 216067 | 2026-07-17T10:48:27.256444+00:00 |
| 195 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-17T05:56:28.973601+00:00 |
| 196 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-17T05:56:29.011219+00:00 |
| 197 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-17T05:56:28.983608+00:00 |
| 198 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-17T05:56:29.007700+00:00 |
| 199 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T05:56:28.865983+00:00 |
| 200 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:56:28.868496+00:00 |
| 201 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T05:56:28.867491+00:00 |
| 202 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T05:56:28.886009+00:00 |
| 203 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-17T05:56:28.880000+00:00 |
| 204 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\compute_escape_analysis_v24.m | .m | 17007 | 2026-07-17T05:56:28.875000+00:00 |
| 205 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-17T05:56:28.882500+00:00 |
| 206 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-17T05:56:28.872500+00:00 |
| 207 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-17T05:56:28.881502+00:00 |
| 208 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-17T05:56:28.876501+00:00 |
| 209 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-17T05:56:28.878000+00:00 |
| 210 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-17T05:56:28.871000+00:00 |
| 211 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T05:56:28.884011+00:00 |
| 212 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-17T05:56:28.873500+00:00 |
| 213 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T05:56:28.890029+00:00 |
| 214 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T05:56:28.889023+00:00 |
| 215 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T05:56:28.929975+00:00 |
| 216 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-17T05:56:28.928975+00:00 |
| 217 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-17T05:56:28.930975+00:00 |
| 218 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T05:56:28.932475+00:00 |
| 219 | backup_before_codex_optimization\matlab_code\backup_before_v22_theory_revision_20260717_135628\ThermalResponseAnalysisSystem_v22.m | .m | 213999 | 2026-07-17T05:56:28.813017+00:00 |
| 220 | backup_before_codex_optimization\matlab_code\benchmark_tiv_solver_v22.m | .m | 2139 | 2026-07-13T04:34:27.953076+00:00 |
| 221 | backup_before_codex_optimization\matlab_code\build_phase2_deliverables.m | .m | 12579 | 2026-07-11T09:50:31.161408+00:00 |
| 222 | backup_before_codex_optimization\matlab_code\build_radiation_history_v22.m | .m | 6033 | 2026-07-13T04:05:42.415353+00:00 |
| 223 | backup_before_codex_optimization\matlab_code\build_rayleigh_damping.m | .m | 4513 | 2026-07-11T04:52:46.962281+00:00 |
| 224 | backup_before_codex_optimization\matlab_code\bulk_material_database_v22.m | .m | 6362 | 2026-07-14T01:21:05.523680+00:00 |
| 225 | backup_before_codex_optimization\matlab_code\check_ends.m | .m | 952 | 2026-07-14T03:02:56.455586+00:00 |
| 226 | backup_before_codex_optimization\matlab_code\classify_amplitude_regime_v24.m | .m | 8763 | 2026-07-19T14:45:40.849437+00:00 |
| 227 | backup_before_codex_optimization\matlab_code\classify_boley_screening_region.m | .m | 836 | 2026-07-19T17:15:58.842585+00:00 |
| 228 | backup_before_codex_optimization\matlab_code\composite_material_database_v24.m | .m | 10261 | 2026-07-17T04:32:42.340940+00:00 |
| 229 | backup_before_codex_optimization\matlab_code\compute_annular_section_v22.m | .m | 1434 | 2026-07-13T03:58:36.762381+00:00 |
| 230 | backup_before_codex_optimization\matlab_code\compute_boley_analysis_v22.m | .m | 7994 | 2026-07-14T06:06:08.932695+00:00 |
| 231 | backup_before_codex_optimization\matlab_code\compute_boley_scan_v23.m | .m | 3822 | 2026-07-14T09:28:52.381269+00:00 |
| 232 | backup_before_codex_optimization\matlab_code\compute_boley_screening_v22.m | .m | 26370 | 2026-07-21T06:00:22.839648+00:00 |
| 233 | backup_before_codex_optimization\matlab_code\compute_boley_sensitivity_v23.m | .m | 8195 | 2026-07-19T14:32:18.950581+00:00 |
| 234 | backup_before_codex_optimization\matlab_code\compute_composite_clt_v23.m | .m | 3606 | 2026-07-14T12:17:31.445377+00:00 |
| 235 | backup_before_codex_optimization\matlab_code\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 236 | backup_before_codex_optimization\matlab_code\compute_effective_boley_analytical.m | .m | 2076 | 2026-07-11T15:36:20.319257+00:00 |
| 237 | backup_before_codex_optimization\matlab_code\compute_escape_analysis_v23.m | .m | 8450 | 2026-07-14T10:31:51.714302+00:00 |
| 238 | backup_before_codex_optimization\matlab_code\compute_gravity_correction_v23.m | .m | 6788 | 2026-07-14T10:07:18.427885+00:00 |
| 239 | backup_before_codex_optimization\matlab_code\compute_gravity_correction_v24.m | .m | 11940 | 2026-07-19T12:37:52.243575+00:00 |
| 240 | backup_before_codex_optimization\matlab_code\compute_heat_flux_profile.m | .m | 108 | 2026-07-18T14:30:18.151326+00:00 |
| 241 | backup_before_codex_optimization\matlab_code\compute_heat_flux_profile_v25.m | .m | 5640 | 2026-07-18T14:30:18.158325+00:00 |
| 242 | backup_before_codex_optimization\matlab_code\compute_hub_beam_frequency.m | .m | 675 | 2026-07-14T02:59:10.142114+00:00 |
| 243 | backup_before_codex_optimization\matlab_code\compute_hub_beam_frequency_v21.m | .m | 9168 | 2026-07-12T05:46:04.355431+00:00 |
| 244 | backup_before_codex_optimization\matlab_code\compute_hub_beam_frequency_v22.m | .m | 4464 | 2026-07-14T02:57:05.159692+00:00 |
| 245 | backup_before_codex_optimization\matlab_code\compute_hub_beam_v23.m | .m | 3530 | 2026-07-14T12:11:09.993253+00:00 |
| 246 | backup_before_codex_optimization\matlab_code\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T04:59:27.852298+00:00 |
| 247 | backup_before_codex_optimization\matlab_code\compute_material_indices_v22.m | .m | 2819 | 2026-07-14T01:19:16.145218+00:00 |
| 248 | backup_before_codex_optimization\matlab_code\compute_material_properties_v22.m | .m | 5631 | 2026-07-14T01:24:54.200627+00:00 |
| 249 | backup_before_codex_optimization\matlab_code\compute_material_screening_v23.m | .m | 6041 | 2026-07-14T09:46:17.378236+00:00 |
| 250 | backup_before_codex_optimization\matlab_code\compute_multi_radiation_flux_v22.m | .m | 5624 | 2026-07-14T02:39:45.610002+00:00 |
| 251 | backup_before_codex_optimization\matlab_code\compute_multi_radiation_v23.m | .m | 8568 | 2026-07-19T14:56:39.569561+00:00 |
| 252 | backup_before_codex_optimization\matlab_code\compute_orbit_boley_v22.m | .m | 3291 | 2026-07-14T01:55:54.239393+00:00 |
| 253 | backup_before_codex_optimization\matlab_code\compute_orbit_comparison_v23.m | .m | 4583 | 2026-07-14T09:54:22.667607+00:00 |
| 254 | backup_before_codex_optimization\matlab_code\compute_orbit_comparison_v24.m | .m | 8860 | 2026-07-22T03:57:38.257881+00:00 |
| 255 | backup_before_codex_optimization\matlab_code\compute_orbit_environment_v22.m | .m | 3960 | 2026-07-14T01:54:19.498858+00:00 |
| 256 | backup_before_codex_optimization\matlab_code\compute_sensitivity_tornado.m | .m | 616 | 2026-07-13T04:40:00.150317+00:00 |
| 257 | backup_before_codex_optimization\matlab_code\compute_sensitivity_v21.m | .m | 4449 | 2026-07-11T05:11:27.015284+00:00 |
| 258 | backup_before_codex_optimization\matlab_code\compute_sensitivity_v22.m | .m | 7179 | 2026-07-13T04:33:56.583481+00:00 |
| 259 | backup_before_codex_optimization\matlab_code\compute_separation_comparison_v23.m | .m | 9472 | 2026-07-19T13:49:35.920684+00:00 |
| 260 | backup_before_codex_optimization\matlab_code\compute_separation_metrics.m | .m | 14184 | 2026-07-12T13:55:44.790505+00:00 |
| 261 | backup_before_codex_optimization\matlab_code\compute_separation_metrics_v21.m | .m | 4794 | 2026-07-12T05:05:15.240894+00:00 |
| 262 | backup_before_codex_optimization\matlab_code\compute_theoretical_f1.m | .m | 1072 | 2026-07-11T15:35:45.818456+00:00 |
| 263 | backup_before_codex_optimization\matlab_code\debug_boley_line.m | .m | 2137 | 2026-07-11T04:50:21.832948+00:00 |
| 264 | backup_before_codex_optimization\matlab_code\debug_growth2.m | .m | 1190 | 2026-07-19T14:49:25.385628+00:00 |
| 265 | backup_before_codex_optimization\matlab_code\debug_growth_v24.m | .m | 1002 | 2026-07-19T14:48:55.994019+00:00 |
| 266 | backup_before_codex_optimization\matlab_code\debug_prestress.m | .m | 703 | 2026-07-19T12:37:20.564712+00:00 |
| 267 | backup_before_codex_optimization\matlab_code\detect_escape_time.m | .m | 1807 | 2026-07-11T15:38:59.079381+00:00 |
| 268 | backup_before_codex_optimization\matlab_code\detect_escape_time_v21.m | .m | 2475 | 2026-07-12T05:08:46.411403+00:00 |
| 269 | backup_before_codex_optimization\matlab_code\diag_separation.m | .m | 1538 | 2026-07-12T13:45:49.490127+00:00 |
| 270 | backup_before_codex_optimization\matlab_code\diagnose_boley_render.m | .m | 2668 | 2026-07-20T08:35:38.864104+00:00 |
| 271 | backup_before_codex_optimization\matlab_code\diagnose_inv_render.m | .m | 2333 | 2026-07-23T13:20:31.998656+00:00 |
| 272 | backup_before_codex_optimization\matlab_code\displayFrequencyDomainAnalysis.m | .m | 10653 | 2026-07-03T15:47:12.335798+00:00 |
| 273 | backup_before_codex_optimization\matlab_code\element_factory.m | .m | 5960 | 2026-06-27T03:45:51.865566+00:00 |
| 274 | backup_before_codex_optimization\matlab_code\evaluate_boley.m | .m | 11810 | 2026-07-11T04:42:35.409215+00:00 |
| 275 | backup_before_codex_optimization\matlab_code\evaluate_boley_from_frequency_v22.m | .m | 3295 | 2026-07-14T06:07:03.661052+00:00 |
| 276 | backup_before_codex_optimization\matlab_code\evaluate_boley_v25.m | .m | 9392 | 2026-07-19T17:00:30.903677+00:00 |
| 277 | backup_before_codex_optimization\matlab_code\evaluate_stability_v22.m | .m | 4940 | 2026-07-13T04:35:02.410439+00:00 |
| 278 | backup_before_codex_optimization\matlab_code\export_boley_sci_v23.m | .m | 3700 | 2026-07-14T09:29:17.569577+00:00 |
| 279 | backup_before_codex_optimization\matlab_code\export_innovation_results.m | .m | 6890 | 2026-07-25T09:29:22.934169+00:00 |
| 280 | backup_before_codex_optimization\matlab_code\field_consistency_scan.m | .m | 2207 | 2026-07-13T15:17:59.442755+00:00 |
| 281 | backup_before_codex_optimization\matlab_code\fix_escape_table.m | .m | 2529 | 2026-07-11T16:13:09.830343+00:00 |
| 282 | backup_before_codex_optimization\matlab_code\fix_gravity_v21.m | .m | 4617 | 2026-07-12T05:36:51.513723+00:00 |
| 283 | backup_before_codex_optimization\matlab_code\fix_sensitivity_delegate.m | .m | 5879 | 2026-07-12T10:02:14.268401+00:00 |
| 284 | backup_before_codex_optimization\matlab_code\get_temperature_dof_map_v22.m | .m | 4662 | 2026-07-13T04:04:40.716509+00:00 |
| 285 | backup_before_codex_optimization\matlab_code\gravity_correction_factor.m | .m | 945 | 2026-07-14T03:11:35.945184+00:00 |
| 286 | backup_before_codex_optimization\matlab_code\gravity_correction_factor_v21.m | .m | 3029 | 2026-07-12T05:37:18.174456+00:00 |
| 287 | backup_before_codex_optimization\matlab_code\gravity_correction_factor_v22_fixed.m | .m | 5709 | 2026-07-14T02:06:25.450649+00:00 |
| 288 | backup_before_codex_optimization\matlab_code\iif_str.m | .m | 234 | 2026-07-19T08:42:42.851149+00:00 |
| 289 | backup_before_codex_optimization\matlab_code\initialize_hub_beam_result_v22.m | .m | 1327 | 2026-07-14T02:55:11.270422+00:00 |
| 290 | backup_before_codex_optimization\matlab_code\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T04:58:21.741774+00:00 |
| 291 | backup_before_codex_optimization\matlab_code\laminate_CLT_v21.m | .m | 11345 | 2026-07-11T05:05:41.414638+00:00 |
| 292 | backup_before_codex_optimization\matlab_code\laminate_CLT_v22.m | .m | 7581 | 2026-07-13T05:27:03.868961+00:00 |
| 293 | backup_before_codex_optimization\matlab_code\laminate_effective_props.m | .m | 448 | 2026-07-13T05:27:52.314167+00:00 |
| 294 | backup_before_codex_optimization\matlab_code\legacy_disabled\boley_old_versions\compute_boley_scan_optimized.m | .m | 17311 | 2026-07-19T02:42:55.945464+00:00 |
| 295 | backup_before_codex_optimization\matlab_code\legacy_disabled\boley_old_versions\plot_boley_sci_optimized.m | .m | 7783 | 2026-07-19T02:43:10.116972+00:00 |
| 296 | backup_before_codex_optimization\matlab_code\legacy_disabled\boley_old_versions\render_boley_gui_optimized.m | .m | 8056 | 2026-07-19T02:43:03.839310+00:00 |
| 297 | backup_before_codex_optimization\matlab_code\legacy_v20\build_final_report_simple.m | .m | 11834 | 2026-07-08T05:33:02.767556+00:00 |
| 298 | backup_before_codex_optimization\matlab_code\legacy_v20\daf_alpha_improved_v20.m | .m | 13421 | 2026-06-27T03:11:36.120443+00:00 |
| 299 | backup_before_codex_optimization\matlab_code\legacy_v20\debug_gui_axes.m | .m | 3974 | 2026-07-06T13:45:25.715055+00:00 |
| 300 | backup_before_codex_optimization\matlab_code\legacy_v20\debug_gui_axes2.m | .m | 2736 | 2026-07-06T13:46:31.598580+00:00 |
| 301 | backup_before_codex_optimization\matlab_code\legacy_v20\demo_flutter_criterion_v21.m | .m | 6399 | 2026-07-04T03:24:41.441911+00:00 |
| 302 | backup_before_codex_optimization\matlab_code\legacy_v20\demo_flutter_criterion_v21_tmp.m | .m | 10815 | 2026-07-04T03:24:02.939577+00:00 |
| 303 | backup_before_codex_optimization\matlab_code\legacy_v20\demo_orbit_comparison_v21.m | .m | 8111 | 2026-07-04T07:56:44.104091+00:00 |
| 304 | backup_before_codex_optimization\matlab_code\legacy_v20\displayDAFAlphaResults_v201.m | .m | 23729 | 2026-06-25T01:54:06.147696+00:00 |
| 305 | backup_before_codex_optimization\matlab_code\legacy_v20\generate_final_report.m | .m | 20347 | 2026-07-08T05:31:44.821929+00:00 |
| 306 | backup_before_codex_optimization\matlab_code\legacy_v20\generate_function_judgment_report.m | .m | 55052 | 2026-07-08T05:54:32.556713+00:00 |
| 307 | backup_before_codex_optimization\matlab_code\legacy_v20\generate_strict_comparison_report.m | .m | 15356 | 2026-07-06T13:43:15.453148+00:00 |
| 308 | backup_before_codex_optimization\matlab_code\legacy_v20\run_v20_selected_functions.m | .m | 17092 | 2026-07-06T06:07:50.670127+00:00 |
| 309 | backup_before_codex_optimization\matlab_code\legacy_v20\strict_gui_final.m | .m | 11472 | 2026-07-08T05:25:08.268157+00:00 |
| 310 | backup_before_codex_optimization\matlab_code\legacy_v20\strict_gui_reproduction_v20.m | .m | 17162 | 2026-07-06T09:22:51.032991+00:00 |
| 311 | backup_before_codex_optimization\matlab_code\legacy_v20\strict_gui_reproduction_v20_fixed.m | .m | 16491 | 2026-07-06T13:42:09.299916+00:00 |
| 312 | backup_before_codex_optimization\matlab_code\legacy_v20\ThermalResponseAnalysisSystem_v20.m | .m | 258104 | 2026-07-10T03:13:40.285753+00:00 |
| 313 | backup_before_codex_optimization\matlab_code\legacy_v20\verify_all_v21.m | .m | 9989 | 2026-07-04T16:01:34.401989+00:00 |
| 314 | backup_before_codex_optimization\matlab_code\legacy_v20\verify_flutter_v21_final.m | .m | 7603 | 2026-07-03T17:10:07.383913+00:00 |
| 315 | backup_before_codex_optimization\matlab_code\legacy_v20\verify_flutter_v21_step1.m | .m | 6840 | 2026-07-03T16:57:25.057420+00:00 |
| 316 | backup_before_codex_optimization\matlab_code\material_database_v24.m | .m | 5570 | 2026-07-17T10:17:37.727048+00:00 |
| 317 | backup_before_codex_optimization\matlab_code\model_to_params.m | .m | 1622 | 2026-06-27T03:47:19.262143+00:00 |
| 318 | backup_before_codex_optimization\matlab_code\myIif.m | .m | 421 | 2026-07-19T08:42:41.416811+00:00 |
| 319 | backup_before_codex_optimization\matlab_code\new_boley_callback_v22.m | .m | 9520 | 2026-07-13T16:29:26.773906+00:00 |
| 320 | backup_before_codex_optimization\matlab_code\new_separation_callback.m | .m | 7175 | 2026-07-12T13:49:17.671363+00:00 |
| 321 | backup_before_codex_optimization\matlab_code\normalize_heat_flux_mode_v26.m | .m | 1369 | 2026-07-25T03:41:52.415982+00:00 |
| 322 | backup_before_codex_optimization\matlab_code\orbit_presets.m | .m | 4183 | 2026-07-12T05:34:01.666771+00:00 |
| 323 | backup_before_codex_optimization\matlab_code\orbit_presets_v25.m | .m | 3722 | 2026-07-18T14:30:18.136259+00:00 |
| 324 | backup_before_codex_optimization\matlab_code\patch_separation_module_v22.m | .m | 3753 | 2026-07-12T11:10:20.988945+00:00 |
| 325 | backup_before_codex_optimization\matlab_code\performThermalAnalysis_Enhanced.m | .m | 90578 | 2026-07-13T15:15:00.411626+00:00 |
| 326 | backup_before_codex_optimization\matlab_code\plot_material_sci_optimized.m | .m | 2761 | 2026-07-19T11:31:01.089924+00:00 |
| 327 | backup_before_codex_optimization\matlab_code\quick_hf_test.m | .m | 993 | 2026-07-24T15:38:35.129623+00:00 |
| 328 | backup_before_codex_optimization\matlab_code\radiation_orbit_model_v21.m | .m | 7770 | 2026-07-11T05:08:37.446632+00:00 |
| 329 | backup_before_codex_optimization\matlab_code\render_boley_screening_v22.m | .m | 14591 | 2026-07-21T05:57:06.535478+00:00 |
| 330 | backup_before_codex_optimization\matlab_code\render_material_gui_optimized.m | .m | 13778 | 2026-07-19T11:30:43.645582+00:00 |
| 331 | backup_before_codex_optimization\matlab_code\replace_material_callback.m | .m | 773 | 2026-07-14T01:27:24.072781+00:00 |
| 332 | backup_before_codex_optimization\matlab_code\results\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-16T15:17:26.035787+00:00 |
| 333 | backup_before_codex_optimization\matlab_code\results\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-16T15:17:26.234534+00:00 |
| 334 | backup_before_codex_optimization\matlab_code\results\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-16T15:17:26.301534+00:00 |
| 335 | backup_before_codex_optimization\matlab_code\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-16T15:17:26.206536+00:00 |
| 336 | backup_before_codex_optimization\matlab_code\run_escape_parameter_sweep_v24.m | .m | 7409 | 2026-07-19T14:45:55.929452+00:00 |
| 337 | backup_before_codex_optimization\matlab_code\run_phase2_tests.m | .m | 3882 | 2026-07-12T04:55:51.470559+00:00 |
| 338 | backup_before_codex_optimization\matlab_code\run_phase3_tests.m | .m | 4274 | 2026-07-12T05:09:23.662004+00:00 |
| 339 | backup_before_codex_optimization\matlab_code\run_phase4_tests.m | .m | 2876 | 2026-07-12T05:38:33.741275+00:00 |
| 340 | backup_before_codex_optimization\matlab_code\run_phase5_tests.m | .m | 6275 | 2026-07-12T05:40:41.008424+00:00 |
| 341 | backup_before_codex_optimization\matlab_code\run_phase6_final.m | .m | 6465 | 2026-07-12T05:48:01.124115+00:00 |
| 342 | backup_before_codex_optimization\matlab_code\run_phase7_final_v22.m | .m | 4691 | 2026-07-13T05:44:37.634976+00:00 |
| 343 | backup_before_codex_optimization\matlab_code\run_tiv_case_v22.m | .m | 4981 | 2026-07-13T03:59:48.885997+00:00 |
| 344 | backup_before_codex_optimization\matlab_code\run_TIV_v21_verified.m | .m | 2501 | 2026-07-12T04:45:19.497701+00:00 |
| 345 | backup_before_codex_optimization\matlab_code\separationMetricsCallback_v22.m | .m | 8804 | 2026-07-12T11:10:25.037500+00:00 |
| 346 | backup_before_codex_optimization\matlab_code\solve_prestressed_modal.m | .m | 3731 | 2026-07-19T12:28:56.334283+00:00 |
| 347 | backup_before_codex_optimization\matlab_code\solve_structural_modes.m | .m | 6478 | 2026-07-11T04:51:30.967135+00:00 |
| 348 | backup_before_codex_optimization\matlab_code\solve_thermal_transient_v21.m | .m | 13212 | 2026-07-11T05:07:54.858288+00:00 |
| 349 | backup_before_codex_optimization\matlab_code\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T06:54:31.440338+00:00 |
| 350 | backup_before_codex_optimization\matlab_code\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-17T10:05:51.909996+00:00 |
| 351 | backup_before_codex_optimization\matlab_code\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T05:58:22.822496+00:00 |
| 352 | backup_before_codex_optimization\matlab_code\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T05:58:02.495249+00:00 |
| 353 | backup_before_codex_optimization\matlab_code\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T04:32:42.340940+00:00 |
| 354 | backup_before_codex_optimization\matlab_code\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 355 | backup_before_codex_optimization\matlab_code\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T04:33:59.450503+00:00 |
| 356 | backup_before_codex_optimization\matlab_code\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T05:35:11.010686+00:00 |
| 357 | backup_before_codex_optimization\matlab_code\src\escape\classify_amplitude_regime_v24.m | .m | 8763 | 2026-07-19T14:45:40.849437+00:00 |
| 358 | backup_before_codex_optimization\matlab_code\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-17T14:18:59.457606+00:00 |
| 359 | backup_before_codex_optimization\matlab_code\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-16T15:27:24.702924+00:00 |
| 360 | backup_before_codex_optimization\matlab_code\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-16T15:26:07.578729+00:00 |
| 361 | backup_before_codex_optimization\matlab_code\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-16T15:26:34.654353+00:00 |
| 362 | backup_before_codex_optimization\matlab_code\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-16T15:46:34.426750+00:00 |
| 363 | backup_before_codex_optimization\matlab_code\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-16T15:22:48.508171+00:00 |
| 364 | backup_before_codex_optimization\matlab_code\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-16T15:21:39.374873+00:00 |
| 365 | backup_before_codex_optimization\matlab_code\src\escape\run_escape_parameter_sweep_v24.m | .m | 7409 | 2026-07-19T14:45:55.929452+00:00 |
| 366 | backup_before_codex_optimization\matlab_code\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-16T15:33:18.704447+00:00 |
| 367 | backup_before_codex_optimization\matlab_code\src\gravity\compute_gravity_correction_v24.m | .m | 11940 | 2026-07-19T12:37:52.243575+00:00 |
| 368 | backup_before_codex_optimization\matlab_code\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T04:59:27.852298+00:00 |
| 369 | backup_before_codex_optimization\matlab_code\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T04:58:21.741774+00:00 |
| 370 | backup_before_codex_optimization\matlab_code\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-17T07:08:54.140479+00:00 |
| 371 | backup_before_codex_optimization\matlab_code\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-17T07:11:12.387102+00:00 |
| 372 | backup_before_codex_optimization\matlab_code\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-17T10:31:39.055921+00:00 |
| 373 | backup_before_codex_optimization\matlab_code\stable_solve_v22.m | .m | 1896 | 2026-07-13T03:58:54.346951+00:00 |
| 374 | backup_before_codex_optimization\matlab_code\surface_optical_database_v22.m | .m | 4252 | 2026-07-13T04:29:46.541081+00:00 |
| 375 | backup_before_codex_optimization\matlab_code\test_01_modal_no_tip.m | .m | 1832 | 2026-07-12T04:55:25.942088+00:00 |
| 376 | backup_before_codex_optimization\matlab_code\test_03_modal_mesh_convergence.m | .m | 1649 | 2026-07-12T04:51:55.031741+00:00 |
| 377 | backup_before_codex_optimization\matlab_code\test_04_boley_limits.m | .m | 3083 | 2026-07-12T04:54:31.708043+00:00 |
| 378 | backup_before_codex_optimization\matlab_code\test_boley_definition.m | .m | 3878 | 2026-07-11T04:42:59.967469+00:00 |
| 379 | backup_before_codex_optimization\matlab_code\test_boley_gui_integration.m | .m | 6080 | 2026-07-19T09:36:06.865084+00:00 |
| 380 | backup_before_codex_optimization\matlab_code\test_boley_v22_phase2.m | .m | 8836 | 2026-07-19T09:30:45.939648+00:00 |
| 381 | backup_before_codex_optimization\matlab_code\test_compute_separation_metrics.m | .m | 2656 | 2026-07-12T11:10:21.018805+00:00 |
| 382 | backup_before_codex_optimization\matlab_code\test_core_model.m | .m | 1255 | 2026-07-25T12:17:04.226485+00:00 |
| 383 | backup_before_codex_optimization\matlab_code\test_damping_gravity.m | .m | 2826 | 2026-07-11T04:54:00.555577+00:00 |
| 384 | backup_before_codex_optimization\matlab_code\test_escape_callback.m | .m | 2585 | 2026-07-11T15:57:40.439529+00:00 |
| 385 | backup_before_codex_optimization\matlab_code\test_gravity_fem_check.m | .m | 1634 | 2026-07-19T12:32:45.298115+00:00 |
| 386 | backup_before_codex_optimization\matlab_code\test_gravity_regression.m | .m | 3555 | 2026-07-19T12:11:00.167946+00:00 |
| 387 | backup_before_codex_optimization\matlab_code\test_gui_boley_complete.m | .m | 1244 | 2026-07-20T08:42:29.908808+00:00 |
| 388 | backup_before_codex_optimization\matlab_code\test_hub_beam_limits.m | .m | 4277 | 2026-07-11T05:01:56.817941+00:00 |
| 389 | backup_before_codex_optimization\matlab_code\test_laminate_ABD.m | .m | 4083 | 2026-07-11T05:05:02.222438+00:00 |
| 390 | backup_before_codex_optimization\matlab_code\test_material_regression.m | .m | 3852 | 2026-07-19T11:28:58.871231+00:00 |
| 391 | backup_before_codex_optimization\matlab_code\test_modal_frequency.m | .m | 3189 | 2026-07-11T04:39:23.441915+00:00 |
| 392 | backup_before_codex_optimization\matlab_code\test_phase2_v22.m | .m | 4428 | 2026-07-13T04:13:05.111988+00:00 |
| 393 | backup_before_codex_optimization\matlab_code\test_separation_v22.m | .m | 4463 | 2026-07-12T13:51:22.106667+00:00 |
| 394 | backup_before_codex_optimization\matlab_code\test_thermal_radiation_v21.m | .m | 4019 | 2026-07-11T05:09:49.836187+00:00 |
| 395 | backup_before_codex_optimization\matlab_code\test_v21_integration.m | .m | 4624 | 2026-07-11T05:13:33.649641+00:00 |
| 396 | backup_before_codex_optimization\matlab_code\test_v22_advanced.m | .m | 8733 | 2026-07-19T06:23:55.047773+00:00 |
| 397 | backup_before_codex_optimization\matlab_code\test_v22_functions.m | .m | 13969 | 2026-07-19T06:23:01.442068+00:00 |
| 398 | backup_before_codex_optimization\matlab_code\tests\run_boley_verification_v24.m | .m | 8121 | 2026-07-17T10:04:27.327292+00:00 |
| 399 | backup_before_codex_optimization\matlab_code\tests\run_gravity_verification_v24.m | .m | 3964 | 2026-07-17T10:40:17.948715+00:00 |
| 400 | backup_before_codex_optimization\matlab_code\tests\run_material_verification_v24.m | .m | 9601 | 2026-07-17T10:09:42.608254+00:00 |
| 401 | backup_before_codex_optimization\matlab_code\tests\run_orbit_verification_v24.m | .m | 5030 | 2026-07-17T10:33:08.098889+00:00 |
| 402 | backup_before_codex_optimization\matlab_code\tests\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-17T11:19:07.867361+00:00 |
| 403 | backup_before_codex_optimization\matlab_code\tests\run_separation_verification_v24.m | .m | 3938 | 2026-07-17T10:56:57.220648+00:00 |
| 404 | backup_before_codex_optimization\matlab_code\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T04:38:05.336416+00:00 |
| 405 | backup_before_codex_optimization\matlab_code\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-16T15:47:24.622467+00:00 |
| 406 | backup_before_codex_optimization\matlab_code\tests\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-17T16:18:46.437097+00:00 |
| 407 | backup_before_codex_optimization\matlab_code\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-16T15:47:59.831314+00:00 |
| 408 | backup_before_codex_optimization\matlab_code\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T05:00:07.618275+00:00 |
| 409 | backup_before_codex_optimization\matlab_code\tests\verify_four_modules_v24.m | .m | 3005 | 2026-07-17T14:22:50.207050+00:00 |
| 410 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\composite_material_database_v25.m | .m | 10326 | 2026-07-18T14:30:18.218332+00:00 |
| 411 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_boley_scan_v25.m | .m | 4366 | 2026-07-18T14:30:18.202326+00:00 |
| 412 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_boley_sensitivity_v25.m | .m | 4124 | 2026-07-18T14:30:18.195326+00:00 |
| 413 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_composite_clt_v25.m | .m | 4587 | 2026-07-18T14:30:18.232839+00:00 |
| 414 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_eclipse_circular_v25.m | .m | 995 | 2026-07-18T14:30:18.409903+00:00 |
| 415 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_escape_analysis_v25.m | .m | 269 | 2026-07-18T14:30:18.254484+00:00 |
| 416 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_gravity_correction_v25.m | .m | 5819 | 2026-07-18T14:30:18.172326+00:00 |
| 417 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_growth_event_analysis_v25.m | .m | 18785 | 2026-07-18T14:30:18.247483+00:00 |
| 418 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_heat_flux_profile.m | .m | 108 | 2026-07-18T14:30:18.151326+00:00 |
| 419 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_heat_flux_profile_v25.m | .m | 5640 | 2026-07-18T14:30:18.158325+00:00 |
| 420 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_hub_beam_v25.m | .m | 4851 | 2026-07-18T14:30:18.240484+00:00 |
| 421 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_linear_stability_v25.m | .m | 2496 | 2026-07-18T14:30:18.429903+00:00 |
| 422 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_material_analysis_v25.m | .m | 10574 | 2026-07-18T14:30:18.121188+00:00 |
| 423 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_multi_radiation_v25.m | .m | 3364 | 2026-07-18T14:30:18.165325+00:00 |
| 424 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_orbit_comparison_v25.m | .m | 6135 | 2026-07-18T14:30:18.144326+00:00 |
| 425 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_separation_comparison_v25.m | .m | 5109 | 2026-07-18T14:30:18.187325+00:00 |
| 426 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_separation_metrics.m | .m | 292 | 2026-07-18T14:30:18.180326+00:00 |
| 427 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_separation_metrics_v25.m | .m | 14188 | 2026-07-18T14:30:18.303903+00:00 |
| 428 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\evaluate_boley.m | .m | 363 | 2026-07-18T14:30:18.098871+00:00 |
| 429 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\evaluate_boley_v25.m | .m | 7130 | 2026-07-18T14:30:18.106717+00:00 |
| 430 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\export_sci_figure_v25.m | .m | 707 | 2026-07-18T14:30:18.324903+00:00 |
| 431 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\laminate_CLT_v25.m | .m | 5469 | 2026-07-18T14:30:18.225839+00:00 |
| 432 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | .m | 9565 | 2026-07-18T14:30:19.468560+00:00 |
| 433 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-18T14:30:18.812422+00:00 |
| 434 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-18T14:30:18.820424+00:00 |
| 435 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-18T14:30:18.827422+00:00 |
| 436 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-18T14:30:18.842422+00:00 |
| 437 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | .m | 2076 | 2026-07-18T14:30:18.786423+00:00 |
| 438 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | .m | 8372 | 2026-07-18T14:30:18.778423+00:00 |
| 439 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | .m | 11810 | 2026-07-18T14:30:18.756423+00:00 |
| 440 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | .m | 4602 | 2026-07-18T14:30:18.770422+00:00 |
| 441 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | .m | 4183 | 2026-07-18T14:30:18.763423+00:00 |
| 442 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | .m | 87865 | 2026-07-18T14:30:18.794423+00:00 |
| 443 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | .m | 6478 | 2026-07-18T14:30:18.748423+00:00 |
| 444 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | .m | 219459 | 2026-07-18T14:30:18.732423+00:00 |
| 445 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22_reviewed.m | .m | 219459 | 2026-07-18T14:30:18.740422+00:00 |
| 446 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_boley_verification_v24.m | .m | 8121 | 2026-07-18T14:30:19.369471+00:00 |
| 447 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_gravity_verification_v24.m | .m | 3964 | 2026-07-18T14:30:19.377470+00:00 |
| 448 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_material_verification_v24.m | .m | 9601 | 2026-07-18T14:30:19.385471+00:00 |
| 449 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_orbit_verification_v24.m | .m | 5030 | 2026-07-18T14:30:19.393471+00:00 |
| 450 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-18T14:30:19.402470+00:00 |
| 451 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_separation_verification_v24.m | .m | 3938 | 2026-07-18T14:30:19.409472+00:00 |
| 452 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_CLT_core_v24.m | .m | 5956 | 2026-07-18T14:30:19.417472+00:00 |
| 453 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-18T14:30:19.426471+00:00 |
| 454 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-18T14:30:19.434471+00:00 |
| 455 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_growth_rate_v24.m | .m | 5585 | 2026-07-18T14:30:19.442472+00:00 |
| 456 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-18T14:30:19.450477+00:00 |
| 457 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\verify_four_modules_v24.m | .m | 3005 | 2026-07-18T14:30:19.457477+00:00 |
| 458 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\material_database.m | .m | 729 | 2026-07-18T14:30:18.113725+00:00 |
| 459 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\material_database_v25.m | .m | 4177 | 2026-07-18T14:30:18.416903+00:00 |
| 460 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\orbit_presets.m | .m | 117 | 2026-07-18T14:30:18.128344+00:00 |
| 461 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\orbit_presets_v25.m | .m | 3722 | 2026-07-18T14:30:18.136259+00:00 |
| 462 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\performThermalAnalysis_Enhanced.m | .m | 186 | 2026-07-18T14:30:18.072647+00:00 |
| 463 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\performThermalAnalysis_Enhanced_v25.m | .m | 84357 | 2026-07-18T14:30:18.268483+00:00 |
| 464 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_boley_sci_v25.m | .m | 9301 | 2026-07-18T14:30:18.210332+00:00 |
| 465 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_composite_sci_v25.m | .m | 2687 | 2026-07-18T14:30:18.374903+00:00 |
| 466 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_gravity_sci_v25.m | .m | 2678 | 2026-07-18T14:30:18.345903+00:00 |
| 467 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_growth_event_sci_v25.m | .m | 2894 | 2026-07-18T14:30:18.388903+00:00 |
| 468 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_hub_beam_sci_v25.m | .m | 3447 | 2026-07-18T14:30:18.381902+00:00 |
| 469 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_material_sci_v25.m | .m | 3651 | 2026-07-18T14:30:18.310903+00:00 |
| 470 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_orbit_sci_v25.m | .m | 3010 | 2026-07-18T14:30:18.338903+00:00 |
| 471 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_radiation_sci_v25.m | .m | 2268 | 2026-07-18T14:30:18.367903+00:00 |
| 472 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_sensitivity_sci_v25.m | .m | 1995 | 2026-07-18T14:30:18.360903+00:00 |
| 473 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_separation_sci_v25.m | .m | 2477 | 2026-07-18T14:30:18.353903+00:00 |
| 474 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\run_growth_parameter_sweep_v25.m | .m | 7490 | 2026-07-18T14:30:18.261484+00:00 |
| 475 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\run_v25.m | .m | 750 | 2026-07-18T14:30:18.402902+00:00 |
| 476 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\run_v25_analysis_suite.m | .m | 2806 | 2026-07-18T14:30:18.395902+00:00 |
| 477 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\solve_structural_modes.m | .m | 222 | 2026-07-18T14:30:18.083649+00:00 |
| 478 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\solve_structural_modes_v25.m | .m | 5156 | 2026-07-18T14:30:18.091648+00:00 |
| 479 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-18T14:30:18.448905+00:00 |
| 480 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-18T14:30:18.455904+00:00 |
| 481 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\common\parse_numeric_vector3.m | .m | 3066 | 2026-07-18T14:30:18.466984+00:00 |
| 482 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\common\unified_result_structure.m | .m | 6649 | 2026-07-18T14:30:18.473485+00:00 |
| 483 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-18T14:30:18.483489+00:00 |
| 484 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-18T14:30:18.491560+00:00 |
| 485 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-18T14:30:18.498561+00:00 |
| 486 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-18T14:30:18.515417+00:00 |
| 487 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-18T14:30:18.523924+00:00 |
| 488 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-18T14:30:18.530923+00:00 |
| 489 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-18T14:30:18.537925+00:00 |
| 490 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-18T14:30:18.544976+00:00 |
| 491 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-18T14:30:18.551855+00:00 |
| 492 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-18T14:30:18.559412+00:00 |
| 493 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-18T14:30:18.565412+00:00 |
| 494 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\run_escape_parameter_sweep_v24.m | .m | 7478 | 2026-07-18T14:30:18.572411+00:00 |
| 495 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-18T14:30:18.579412+00:00 |
| 496 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\gravity\compute_gravity_correction_v24.m | .m | 7271 | 2026-07-18T14:30:18.589422+00:00 |
| 497 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-18T14:30:18.598423+00:00 |
| 498 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-18T14:30:18.606421+00:00 |
| 499 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-18T14:30:18.616422+00:00 |
| 500 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-18T14:30:18.623421+00:00 |
| 501 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-18T14:30:18.634423+00:00 |
| 502 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\style_sci_axes_v25.m | .m | 533 | 2026-07-18T14:30:18.317903+00:00 |
| 503 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tests_v25\run_all_tests_v25.m | .m | 179 | 2026-07-18T14:30:18.680422+00:00 |
| 504 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tests_v25\run_static_core_tests_v25.m | .m | 2414 | 2026-07-18T14:30:18.667423+00:00 |
| 505 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tests_v25\run_transient_validation_v25.m | .m | 782 | 2026-07-18T14:30:18.673421+00:00 |
| 506 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25.m | .m | 221367 | 2026-07-18T14:30:18.277395+00:00 |
| 507 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tiv_default_params_v25.m | .m | 958 | 2026-07-18T14:30:18.297904+00:00 |
| 508 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tiv_model_manifest_v25.m | .m | 721 | 2026-07-18T14:30:18.290903+00:00 |
| 509 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tiv_startup_v25.m | .m | 1273 | 2026-07-18T14:30:18.283903+00:00 |
| 510 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\write_result_table_v25.m | .m | 608 | 2026-07-18T14:30:18.331902+00:00 |
| 511 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\performThermalAnalysis_Enhanced.m | .m | 90578 | 2026-07-13T15:15:00.411626+00:00 |
| 512 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-16T15:17:26.035787+00:00 |
| 513 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-16T15:17:26.234534+00:00 |
| 514 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-16T15:17:26.301534+00:00 |
| 515 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-16T15:17:26.206536+00:00 |
| 516 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T06:54:31.440338+00:00 |
| 517 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-17T10:05:51.909996+00:00 |
| 518 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T05:58:22.822496+00:00 |
| 519 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T05:58:02.495249+00:00 |
| 520 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T04:32:42.340940+00:00 |
| 521 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 522 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T04:33:59.450503+00:00 |
| 523 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T05:35:11.010686+00:00 |
| 524 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-16T15:23:22.202682+00:00 |
| 525 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-17T14:18:59.457606+00:00 |
| 526 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-16T15:27:24.702924+00:00 |
| 527 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-16T15:26:07.578729+00:00 |
| 528 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-16T15:26:34.654353+00:00 |
| 529 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-16T15:46:34.426750+00:00 |
| 530 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-16T15:22:48.508171+00:00 |
| 531 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-16T15:21:39.374873+00:00 |
| 532 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\run_escape_parameter_sweep_v24.m | .m | 7478 | 2026-07-17T16:23:19.935390+00:00 |
| 533 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-16T15:33:18.704447+00:00 |
| 534 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\gravity\compute_gravity_correction_v24.m | .m | 7271 | 2026-07-17T10:40:53.712404+00:00 |
| 535 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T04:59:27.852298+00:00 |
| 536 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T04:58:21.741774+00:00 |
| 537 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-17T07:08:54.140479+00:00 |
| 538 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-17T07:11:12.387102+00:00 |
| 539 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-17T10:31:39.055921+00:00 |
| 540 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_boley_verification_v24.m | .m | 8121 | 2026-07-17T10:04:27.327292+00:00 |
| 541 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_gravity_verification_v24.m | .m | 3964 | 2026-07-17T10:40:17.948715+00:00 |
| 542 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_material_verification_v24.m | .m | 9601 | 2026-07-17T10:09:42.608254+00:00 |
| 543 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_orbit_verification_v24.m | .m | 5030 | 2026-07-17T10:33:08.098889+00:00 |
| 544 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-17T11:19:07.867361+00:00 |
| 545 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_separation_verification_v24.m | .m | 3938 | 2026-07-17T10:56:57.220648+00:00 |
| 546 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T04:38:05.336416+00:00 |
| 547 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-16T15:47:24.622467+00:00 |
| 548 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-17T16:18:46.437097+00:00 |
| 549 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-16T15:47:59.831314+00:00 |
| 550 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T05:00:07.618275+00:00 |
| 551 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\tests\verify_four_modules_v24.m | .m | 3005 | 2026-07-17T14:22:50.207050+00:00 |
| 552 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22.m | .m | 219459 | 2026-07-18T06:27:04.307121+00:00 |
| 553 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22_reviewed.m | .m | 219459 | 2026-07-18T06:26:34.272256+00:00 |
| 554 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\composite_material_database_v25.m | .m | 10326 | 2026-07-18T14:30:18.218332+00:00 |
| 555 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_boley_scan_v25.m | .m | 4366 | 2026-07-18T14:30:18.202326+00:00 |
| 556 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_boley_sensitivity_v25.m | .m | 4124 | 2026-07-18T14:30:18.195326+00:00 |
| 557 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_composite_clt_v25.m | .m | 4587 | 2026-07-18T14:30:18.232839+00:00 |
| 558 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_eclipse_circular_v25.m | .m | 995 | 2026-07-18T14:30:18.409903+00:00 |
| 559 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_escape_analysis_v25.m | .m | 269 | 2026-07-18T14:30:18.254484+00:00 |
| 560 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_gravity_correction_v25.m | .m | 5819 | 2026-07-18T14:30:18.172326+00:00 |
| 561 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_growth_event_analysis_v25.m | .m | 18785 | 2026-07-18T14:30:18.247483+00:00 |
| 562 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_heat_flux_profile.m | .m | 108 | 2026-07-18T14:30:18.151326+00:00 |
| 563 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_heat_flux_profile_v25.m | .m | 5640 | 2026-07-18T14:30:18.158325+00:00 |
| 564 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_hub_beam_v25.m | .m | 4851 | 2026-07-18T14:30:18.240484+00:00 |
| 565 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_linear_stability_v25.m | .m | 2496 | 2026-07-18T14:30:18.429903+00:00 |
| 566 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_material_analysis_v25.m | .m | 10574 | 2026-07-18T14:30:18.121188+00:00 |
| 567 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_multi_radiation_v25.m | .m | 3364 | 2026-07-18T14:30:18.165325+00:00 |
| 568 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_orbit_comparison_v25.m | .m | 6135 | 2026-07-18T14:30:18.144326+00:00 |
| 569 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_comparison_v25.m | .m | 5109 | 2026-07-18T14:30:18.187325+00:00 |
| 570 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_metrics.m | .m | 292 | 2026-07-18T14:30:18.180326+00:00 |
| 571 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_metrics_v25.m | .m | 14188 | 2026-07-18T14:30:18.303903+00:00 |
| 572 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\evaluate_boley.m | .m | 363 | 2026-07-18T14:30:18.098871+00:00 |
| 573 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\evaluate_boley_v25.m | .m | 7130 | 2026-07-18T14:30:18.106717+00:00 |
| 574 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\export_sci_figure_v25.m | .m | 707 | 2026-07-18T14:30:18.324903+00:00 |
| 575 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\laminate_CLT_v25.m | .m | 5469 | 2026-07-18T14:30:18.225839+00:00 |
| 576 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | .m | 9565 | 2026-07-18T14:30:19.468560+00:00 |
| 577 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-18T14:30:18.812422+00:00 |
| 578 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-18T14:30:18.820424+00:00 |
| 579 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-18T14:30:18.827422+00:00 |
| 580 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-18T14:30:18.842422+00:00 |
| 581 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | .m | 2076 | 2026-07-18T14:30:18.786423+00:00 |
| 582 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | .m | 8372 | 2026-07-18T14:30:18.778423+00:00 |
| 583 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | .m | 11810 | 2026-07-18T14:30:18.756423+00:00 |
| 584 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | .m | 4602 | 2026-07-18T14:30:18.770422+00:00 |
| 585 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | .m | 4183 | 2026-07-18T14:30:18.763423+00:00 |
| 586 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | .m | 87865 | 2026-07-18T14:30:18.794423+00:00 |
| 587 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | .m | 6478 | 2026-07-18T14:30:18.748423+00:00 |
| 588 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | .m | 219459 | 2026-07-18T14:30:18.732423+00:00 |
| 589 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22_reviewed.m | .m | 219459 | 2026-07-18T14:30:18.740422+00:00 |
| 590 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_boley_verification_v24.m | .m | 8121 | 2026-07-18T14:30:19.369471+00:00 |
| 591 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_gravity_verification_v24.m | .m | 3964 | 2026-07-18T14:30:19.377470+00:00 |
| 592 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_material_verification_v24.m | .m | 9601 | 2026-07-18T14:30:19.385471+00:00 |
| 593 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_orbit_verification_v24.m | .m | 5030 | 2026-07-18T14:30:19.393471+00:00 |
| 594 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-18T14:30:19.402470+00:00 |
| 595 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_separation_verification_v24.m | .m | 3938 | 2026-07-18T14:30:19.409472+00:00 |
| 596 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_CLT_core_v24.m | .m | 5956 | 2026-07-18T14:30:19.417472+00:00 |
| 597 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-18T14:30:19.426471+00:00 |
| 598 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-18T14:30:19.434471+00:00 |
| 599 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_growth_rate_v24.m | .m | 5585 | 2026-07-18T14:30:19.442472+00:00 |
| 600 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-18T14:30:19.450477+00:00 |
| 601 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\verify_four_modules_v24.m | .m | 3005 | 2026-07-18T14:30:19.457477+00:00 |
| 602 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\material_database.m | .m | 729 | 2026-07-18T14:30:18.113725+00:00 |
| 603 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\material_database_v25.m | .m | 4177 | 2026-07-18T14:30:18.416903+00:00 |
| 604 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\orbit_presets.m | .m | 117 | 2026-07-18T14:30:18.128344+00:00 |
| 605 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\orbit_presets_v25.m | .m | 3722 | 2026-07-18T14:30:18.136259+00:00 |
| 606 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\performThermalAnalysis_Enhanced.m | .m | 186 | 2026-07-18T14:30:18.072647+00:00 |
| 607 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\performThermalAnalysis_Enhanced_v25.m | .m | 86216 | 2026-07-18T15:56:58.968497+00:00 |
| 608 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_boley_sci_v25.m | .m | 9301 | 2026-07-18T14:30:18.210332+00:00 |
| 609 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_composite_sci_v25.m | .m | 2687 | 2026-07-18T14:30:18.374903+00:00 |
| 610 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_gravity_sci_v25.m | .m | 2678 | 2026-07-18T14:30:18.345903+00:00 |
| 611 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_growth_event_sci_v25.m | .m | 2894 | 2026-07-18T14:30:18.388903+00:00 |
| 612 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_hub_beam_sci_v25.m | .m | 3447 | 2026-07-18T14:30:18.381902+00:00 |
| 613 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_material_sci_v25.m | .m | 3651 | 2026-07-18T14:30:18.310903+00:00 |
| 614 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_orbit_sci_v25.m | .m | 3010 | 2026-07-18T14:30:18.338903+00:00 |
| 615 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_radiation_sci_v25.m | .m | 2268 | 2026-07-18T14:30:18.367903+00:00 |
| 616 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_sensitivity_sci_v25.m | .m | 1995 | 2026-07-18T14:30:18.360903+00:00 |
| 617 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_separation_sci_v25.m | .m | 2477 | 2026-07-18T14:30:18.353903+00:00 |
| 618 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_growth_parameter_sweep_v25.m | .m | 7490 | 2026-07-18T14:30:18.261484+00:00 |
| 619 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_v25.m | .m | 750 | 2026-07-18T14:30:18.402902+00:00 |
| 620 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_v25_1.m | .m | 1137 | 2026-07-18T15:32:33.873123+00:00 |
| 621 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_v25_analysis_suite.m | .m | 2806 | 2026-07-18T14:30:18.395902+00:00 |
| 622 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\solve_structural_modes.m | .m | 222 | 2026-07-18T14:30:18.083649+00:00 |
| 623 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\solve_structural_modes_v25.m | .m | 5156 | 2026-07-18T14:30:18.091648+00:00 |
| 624 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-18T14:30:18.448905+00:00 |
| 625 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\compute_effective_boley_analytical_v25_1.m | .m | 5586 | 2026-07-18T15:16:51.415319+00:00 |
| 626 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\evaluate_daf_model_v25_1.m | .m | 7440 | 2026-07-18T15:18:53.777097+00:00 |
| 627 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-18T14:30:18.455904+00:00 |
| 628 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\render_boley_screening_v22.m | .m | 14375 | 2026-07-19T17:21:48.125124+00:00 |
| 629 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\compute_theoretical_f1_v25_1.m | .m | 614 | 2026-07-18T15:17:14.354023+00:00 |
| 630 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\parse_numeric_vector3.m | .m | 3066 | 2026-07-18T14:30:18.466984+00:00 |
| 631 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\parse_numeric_vector3_v25_1.m | .m | 3622 | 2026-07-18T15:15:32.993514+00:00 |
| 632 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\unified_result_structure.m | .m | 6649 | 2026-07-18T14:30:18.473485+00:00 |
| 633 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\validate_and_normalize_params_v25_1.m | .m | 6761 | 2026-07-18T15:16:10.176968+00:00 |
| 634 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-18T14:30:18.483489+00:00 |
| 635 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-18T14:30:18.491560+00:00 |
| 636 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-18T14:30:18.498561+00:00 |
| 637 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-18T14:30:18.515417+00:00 |
| 638 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\classify_amplitude_regime_v24.m | .m | 8763 | 2026-07-19T14:45:40.849437+00:00 |
| 639 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-18T14:30:18.530923+00:00 |
| 640 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-18T14:30:18.537925+00:00 |
| 641 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-18T14:30:18.544976+00:00 |
| 642 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-18T14:30:18.551855+00:00 |
| 643 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-18T14:30:18.559412+00:00 |
| 644 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-18T14:30:18.565412+00:00 |
| 645 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\run_escape_parameter_sweep_v24.m | .m | 7409 | 2026-07-19T14:45:55.929452+00:00 |
| 646 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-18T14:30:18.579412+00:00 |
| 647 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\gravity\compute_gravity_correction_v24.m | .m | 11940 | 2026-07-19T12:37:52.243575+00:00 |
| 648 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\gui\gui_missing_callbacks_v25_1.m | .m | 20078 | 2026-07-18T15:27:52.762021+00:00 |
| 649 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-18T14:30:18.598423+00:00 |
| 650 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-18T14:30:18.606421+00:00 |
| 651 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-18T14:30:18.616422+00:00 |
| 652 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-18T14:30:18.623421+00:00 |
| 653 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\materials\resolve_material_properties_v25_1.m | .m | 3584 | 2026-07-18T15:18:57.508820+00:00 |
| 654 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-18T14:30:18.634423+00:00 |
| 655 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\structural\build_gravity_correction_v25_1.m | .m | 8235 | 2026-07-18T15:23:00.513444+00:00 |
| 656 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\structural\decompose_displacement_v25_1.m | .m | 6999 | 2026-07-18T15:19:04.017614+00:00 |
| 657 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\thermal\detect_escape_time_v25_1.m | .m | 6563 | 2026-07-18T15:16:22.687840+00:00 |
| 658 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\style_sci_axes_v25.m | .m | 533 | 2026-07-18T14:30:18.317903+00:00 |
| 659 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\run_all_tests_v25.m | .m | 179 | 2026-07-18T14:30:18.680422+00:00 |
| 660 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\run_static_core_tests_v25.m | .m | 2414 | 2026-07-18T15:47:24.532907+00:00 |
| 661 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\run_transient_validation_v25.m | .m | 782 | 2026-07-18T14:30:18.673421+00:00 |
| 662 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\test_gui_callback_registry_v25_1.m | .m | 3663 | 2026-07-18T15:23:10.092245+00:00 |
| 663 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25.m | .m | 221367 | 2026-07-18T14:30:18.277395+00:00 |
| 664 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25_1.m | .m | 221878 | 2026-07-18T15:34:27.841553+00:00 |
| 665 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_default_params_v25.m | .m | 958 | 2026-07-18T14:30:18.297904+00:00 |
| 666 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_default_params_v25_1.m | .m | 3657 | 2026-07-18T15:23:06.506363+00:00 |
| 667 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_model_manifest_v25.m | .m | 721 | 2026-07-18T14:30:18.290903+00:00 |
| 668 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25.m | .m | 1348 | 2026-07-18T15:32:05.396846+00:00 |
| 669 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25_1.m | .m | 1348 | 2026-07-18T15:34:18.681992+00:00 |
| 670 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\write_result_table_v25.m | .m | 608 | 2026-07-18T14:30:18.331902+00:00 |
| 671 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\apply_v26_patch.m | .m | 1682 | 2026-07-19T02:05:35.570268+00:00 |
| 672 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\docs\STATIC_AUDIT_RESULT_v26.json | .json | 146 | 2026-07-19T02:05:35.873029+00:00 |
| 673 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\run_v26.m | .m | 564 | 2026-07-19T02:05:35.564155+00:00 |
| 674 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_boley_scan_v26.m | .m | 3956 | 2026-07-19T02:05:35.613619+00:00 |
| 675 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_boley_sensitivity_v26.m | .m | 4018 | 2026-07-19T02:05:35.663619+00:00 |
| 676 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_composite_clt_v26.m | .m | 7502 | 2026-07-19T02:05:35.682862+00:00 |
| 677 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_effective_boley_analytical.m | .m | 989 | 2026-07-19T02:05:35.778699+00:00 |
| 678 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_gravity_correction_v26.m | .m | 5024 | 2026-07-19T02:05:35.650619+00:00 |
| 679 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_growth_event_v26.m | .m | 7832 | 2026-07-19T02:05:35.669618+00:00 |
| 680 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_heat_flux_profile.m | .m | 4900 | 2026-07-19T02:05:35.765692+00:00 |
| 681 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_hub_beam_frequency.m | .m | 1224 | 2026-07-19T02:05:35.784699+00:00 |
| 682 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_hub_beam_sweep_v26.m | .m | 6591 | 2026-07-19T02:05:35.689868+00:00 |
| 683 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_material_analysis_v26.m | .m | 3149 | 2026-07-19T02:05:35.637619+00:00 |
| 684 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_multi_radiation_v26.m | .m | 2751 | 2026-07-19T02:05:35.675619+00:00 |
| 685 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_orbit_comparison_v26.m | .m | 3024 | 2026-07-19T02:05:35.643619+00:00 |
| 686 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_performance_benchmark_v26.m | .m | 5528 | 2026-07-19T02:05:35.822445+00:00 |
| 687 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_separation_comparison_v26.m | .m | 6088 | 2026-07-19T02:05:35.656619+00:00 |
| 688 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_separation_metrics.m | .m | 2687 | 2026-07-19T02:05:35.797204+00:00 |
| 689 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\evaluate_boley.m | .m | 1862 | 2026-07-19T02:05:35.816377+00:00 |
| 690 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\gravity_correction_factor.m | .m | 1253 | 2026-07-19T02:05:35.803205+00:00 |
| 691 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\material_database.m | .m | 1755 | 2026-07-19T02:05:35.791204+00:00 |
| 692 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\orbit_geometry_circular_beta0_v26.m | .m | 1124 | 2026-07-19T02:05:35.833747+00:00 |
| 693 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\orbit_presets.m | .m | 1830 | 2026-07-19T02:05:35.771692+00:00 |
| 694 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\parse_numeric_vector3_v26.m | .m | 4021 | 2026-07-19T02:05:35.619619+00:00 |
| 695 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_boley_sci_v26.m | .m | 1789 | 2026-07-19T02:05:35.695867+00:00 |
| 696 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_composite_sci_v26.m | .m | 2058 | 2026-07-19T02:05:35.744787+00:00 |
| 697 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_gravity_sci_v26.m | .m | 1267 | 2026-07-19T02:05:35.713379+00:00 |
| 698 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_growth_event_sci_v26.m | .m | 1908 | 2026-07-19T02:05:35.732787+00:00 |
| 699 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_hub_beam_sci_v26.m | .m | 1718 | 2026-07-19T02:05:35.751792+00:00 |
| 700 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_material_sci_v26.m | .m | 1315 | 2026-07-19T02:05:35.701868+00:00 |
| 701 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_orbit_sci_v26.m | .m | 1299 | 2026-07-19T02:05:35.707379+00:00 |
| 702 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_performance_sci_v26.m | .m | 1603 | 2026-07-19T02:05:35.827446+00:00 |
| 703 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_radiation_sci_v26.m | .m | 1662 | 2026-07-19T02:05:35.738787+00:00 |
| 704 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_sensitivity_sci_v26.m | .m | 1786 | 2026-07-19T02:05:35.726379+00:00 |
| 705 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_separation_sci_v26.m | .m | 1444 | 2026-07-19T02:05:35.719379+00:00 |
| 706 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\solve_structural_modes.m | .m | 218 | 2026-07-19T02:05:35.810371+00:00 |
| 707 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\solve_structural_modes_v26.m | .m | 2201 | 2026-07-19T02:05:35.759793+00:00 |
| 708 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_apply_sci_style_v26.m | .m | 687 | 2026-07-19T02:05:35.625619+00:00 |
| 709 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_call_boley_v26.m | .m | 3127 | 2026-07-19T02:05:35.601618+00:00 |
| 710 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_call_modal_v26.m | .m | 1036 | 2026-07-19T02:05:35.595619+00:00 |
| 711 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_call_transient_v26.m | .m | 1288 | 2026-07-19T02:05:35.607619+00:00 |
| 712 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_export_figure_v26.m | .m | 651 | 2026-07-19T02:05:35.632618+00:00 |
| 713 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\tests_v26\run_code_analyzer_v26.m | .m | 529 | 2026-07-19T02:05:35.850584+00:00 |
| 714 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\tests_v26\run_v26_smoke_tests.m | .m | 3991 | 2026-07-19T02:05:35.844583+00:00 |
| 715 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\ThermalResponseAnalysisSystem_v26_reviewed.m | .m | 201820 | 2026-07-19T02:05:35.551154+00:00 |
| 716 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\tiv_startup_v26.m | .m | 2764 | 2026-07-19T02:05:35.558154+00:00 |
| 717 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v21_verified.m | .m | 266025 | 2026-07-12T09:55:54.336519+00:00 |
| 718 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22.m | .m | 335873 | 2026-07-23T13:23:29.437376+00:00 |
| 719 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_optimization.m | .m | 302290 | 2026-07-19T08:33:13.892589+00:00 |
| 720 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_runtime_fix.m | .m | 307924 | 2026-07-19T15:33:21.918513+00:00 |
| 721 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_unification.m | .m | 308812 | 2026-07-20T07:50:37.927643+00:00 |
| 722 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_composite_optimization.m | .m | 305669 | 2026-07-19T14:57:49.008786+00:00 |
| 723 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_gravity_optimization.m | .m | 304368 | 2026-07-19T11:44:13.940623+00:00 |
| 724 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_growth_event_optimization.m | .m | 304894 | 2026-07-19T14:32:51.821542+00:00 |
| 725 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_hub_beam_optimization.m | .m | 306166 | 2026-07-19T15:17:15.155239+00:00 |
| 726 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_material_optimization.m | .m | 303305 | 2026-07-19T09:30:10.268825+00:00 |
| 727 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_multi_radiation_optimization.m | .m | 305527 | 2026-07-19T14:46:52.971941+00:00 |
| 728 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_sensitivity_optimization.m | .m | 304660 | 2026-07-19T13:49:55.101405+00:00 |
| 729 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_before_separation_optimization.m | .m | 304666 | 2026-07-19T12:13:30.439734+00:00 |
| 730 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 352092 | 2026-07-26T05:39:53.345771+00:00 |
| 731 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_separation_verified.m | .m | 269149 | 2026-07-12T13:50:54.975134+00:00 |
| 732 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v22_verified.m | .m | 213811 | 2026-07-17T07:11:42.287591+00:00 |
| 733 | backup_before_codex_optimization\matlab_code\ThermalResponseAnalysisSystem_v25.m | .m | 221367 | 2026-07-18T14:30:18.277395+00:00 |
| 734 | backup_before_codex_optimization\matlab_code\TIV_CoreModel.m | .m | 13222 | 2026-07-25T12:15:54.142461+00:00 |
| 735 | backup_before_codex_optimization\matlab_code\tiv_innovation_core.m | .m | 21484 | 2026-07-22T11:19:39.538574+00:00 |
| 736 | backup_before_codex_optimization\matlab_code\TIV_Model.m | .m | 7442 | 2026-06-27T03:47:29.967778+00:00 |
| 737 | backup_before_codex_optimization\matlab_code\TIV_solve.m | .m | 4761 | 2026-06-27T03:46:12.483652+00:00 |
| 738 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\apply_journal_style_v28.m | .m | 3960 | 2026-07-25T15:05:32.192168+00:00 |
| 739 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_boley_sensitivity_v23.m | .m | 5649 | 2026-07-25T13:05:51.026017+00:00 |
| 740 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 741 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_gravity_correction_v24.m | .m | 6898 | 2026-07-25T13:02:47.803042+00:00 |
| 742 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_hub_beam_v24.m | .m | 3997 | 2026-07-25T13:08:54.565905+00:00 |
| 743 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_multi_radiation_v23.m | .m | 4578 | 2026-07-25T13:07:21.841611+00:00 |
| 744 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_orbit_comparison_v24.m | .m | 4994 | 2026-07-25T13:00:56.952949+00:00 |
| 745 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_probabilistic_risk_v22opt.m | .m | 4437 | 2026-07-25T13:11:53.691821+00:00 |
| 746 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_separation_comparison_v23.m | .m | 9049 | 2026-07-25T13:04:21.823047+00:00 |
| 747 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\compute_spectral_screening_v22opt.m | .m | 2067 | 2026-07-25T13:11:51.493944+00:00 |
| 748 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\export_journal_figure_v28.m | .m | 1474 | 2026-07-25T15:05:33.811594+00:00 |
| 749 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\generate_journal_figures_v28.m | .m | 12684 | 2026-07-26T02:38:50.037796+00:00 |
| 750 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\inverse_heat_flux_tikhonov_v28.m | .m | 7967 | 2026-07-25T15:01:00.450833+00:00 |
| 751 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\orbit_presets_v25.m | .m | 4766 | 2026-07-25T13:00:10.808933+00:00 |
| 752 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\performThermalAnalysis_Enhanced.m | .m | 91983 | 2026-07-26T03:33:12.770279+00:00 |
| 753 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\run_gui_callback_suite_v28.m | .m | 595 | 2026-07-26T03:34:16.516104+00:00 |
| 754 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\run_optimized_v22.m | .m | 811 | 2026-07-25T13:17:12.919237+00:00 |
| 755 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\run_static_audit_v28.m | .m | 1286 | 2026-07-26T03:47:29.688156+00:00 |
| 756 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\simulate_lumped_temperature_v28.m | .m | 3226 | 2026-07-25T15:00:58.648640+00:00 |
| 757 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\smoke_test_callbacks_v22opt.m | .m | 2589 | 2026-07-26T02:43:47.794922+00:00 |
| 758 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\solve_prestressed_modal.m | .m | 2557 | 2026-07-25T13:01:40.056714+00:00 |
| 759 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\src\escape\compute_escape_analysis_v24.m | .m | 18776 | 2026-07-25T13:09:43.765259+00:00 |
| 760 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 340419 | 2026-07-26T03:43:53.309705+00:00 |
| 761 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\tiv_default_params_v28.m | .m | 971 | 2026-07-25T15:06:43.805480+00:00 |
| 762 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\validate_optimized_v22.m | .m | 7764 | 2026-07-26T03:33:15.718380+00:00 |
| 763 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit\verify_gui_layout_v28.m | .m | 3322 | 2026-07-26T03:40:45.853025+00:00 |
| 764 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_boley_sensitivity_v23.m | .m | 5649 | 2026-07-25T13:05:51.026017+00:00 |
| 765 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 766 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_gravity_correction_v24.m | .m | 6898 | 2026-07-25T13:02:47.803042+00:00 |
| 767 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_hub_beam_v24.m | .m | 3997 | 2026-07-25T13:08:54.565905+00:00 |
| 768 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_multi_radiation_v23.m | .m | 4578 | 2026-07-25T13:07:21.841611+00:00 |
| 769 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_orbit_comparison_v24.m | .m | 4994 | 2026-07-25T13:00:56.952949+00:00 |
| 770 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_probabilistic_risk_v22opt.m | .m | 4437 | 2026-07-25T13:11:53.691821+00:00 |
| 771 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_separation_comparison_v23.m | .m | 9049 | 2026-07-25T13:04:21.823047+00:00 |
| 772 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_spectral_screening_v22opt.m | .m | 2067 | 2026-07-25T13:11:51.493944+00:00 |
| 773 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\orbit_presets_v25.m | .m | 4766 | 2026-07-25T13:00:10.808933+00:00 |
| 774 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\run_optimized_v22.m | .m | 811 | 2026-07-25T13:17:12.919237+00:00 |
| 775 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\smoke_test_callbacks_v22opt.m | .m | 2054 | 2026-07-25T13:28:13.601513+00:00 |
| 776 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\solve_prestressed_modal.m | .m | 2557 | 2026-07-25T13:01:40.056714+00:00 |
| 777 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\src\escape\compute_escape_analysis_v24.m | .m | 18776 | 2026-07-25T13:09:43.765259+00:00 |
| 778 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 336568 | 2026-07-25T13:26:08.274315+00:00 |
| 779 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\validate_optimized_v22.m | .m | 5926 | 2026-07-25T13:30:32.908555+00:00 |
| 780 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\apply_journal_style_v28.m | .m | 3960 | 2026-07-25T15:05:32+00:00 |
| 781 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_boley_sensitivity_v23.m | .m | 5649 | 2026-07-25T13:05:50+00:00 |
| 782 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:42+00:00 |
| 783 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_gravity_correction_v24.m | .m | 6898 | 2026-07-25T13:02:46+00:00 |
| 784 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_hub_beam_v24.m | .m | 3997 | 2026-07-25T13:08:54+00:00 |
| 785 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_multi_radiation_v23.m | .m | 4578 | 2026-07-25T13:07:20+00:00 |
| 786 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_orbit_comparison_v24.m | .m | 4994 | 2026-07-25T13:00:56+00:00 |
| 787 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_probabilistic_risk_v22opt.m | .m | 4437 | 2026-07-25T13:11:52+00:00 |
| 788 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_separation_comparison_v23.m | .m | 9049 | 2026-07-25T13:04:20+00:00 |
| 789 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\compute_spectral_screening_v22opt.m | .m | 2067 | 2026-07-25T13:11:50+00:00 |
| 790 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\export_journal_figure_v28.m | .m | 1474 | 2026-07-25T15:05:32+00:00 |
| 791 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\generate_journal_figures_v28.m | .m | 12684 | 2026-07-26T02:38:50+00:00 |
| 792 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\inverse_heat_flux_tikhonov_v28.m | .m | 7967 | 2026-07-25T15:01:00+00:00 |
| 793 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\orbit_presets_v25.m | .m | 4766 | 2026-07-25T13:00:10+00:00 |
| 794 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\performThermalAnalysis_Enhanced.m | .m | 91983 | 2026-07-26T03:33:12+00:00 |
| 795 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\run_gui_callback_suite_v28.m | .m | 595 | 2026-07-26T03:34:16+00:00 |
| 796 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\run_optimized_v22.m | .m | 811 | 2026-07-25T13:17:12+00:00 |
| 797 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\run_static_audit_v28.m | .m | 1286 | 2026-07-26T03:47:28+00:00 |
| 798 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\simulate_lumped_temperature_v28.m | .m | 3226 | 2026-07-25T15:00:58+00:00 |
| 799 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\smoke_test_callbacks_v22opt.m | .m | 2589 | 2026-07-26T02:43:46+00:00 |
| 800 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\solve_prestressed_modal.m | .m | 2557 | 2026-07-25T13:01:40+00:00 |
| 801 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\src\escape\compute_escape_analysis_v24.m | .m | 18776 | 2026-07-25T13:09:42+00:00 |
| 802 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 340419 | 2026-07-26T03:43:52+00:00 |
| 803 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\tiv_default_params_v28.m | .m | 971 | 2026-07-25T15:06:42+00:00 |
| 804 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\validate_optimized_v22.m | .m | 7764 | 2026-07-26T03:33:14+00:00 |
| 805 | backup_before_codex_optimization\matlab_code\TIV_v22_optimized_reanalysis_v28\verify_gui_layout_v28.m | .m | 3322 | 2026-07-26T03:40:44+00:00 |
| 806 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\audit_dependencies_v22opt.m | .m | 4986 | 2026-07-26T04:04:08.464358+00:00 |
| 807 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_boley_sensitivity_v23.m | .m | 5658 | 2026-07-26T04:04:08.498358+00:00 |
| 808 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_composite_clt_v24.m | .m | 9746 | 2026-07-26T04:04:08.541041+00:00 |
| 809 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_gravity_correction_v24.m | .m | 7442 | 2026-07-26T04:04:08.556633+00:00 |
| 810 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_hub_beam_v24.m | .m | 4642 | 2026-07-26T04:04:08.434093+00:00 |
| 811 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_multi_radiation_v23.m | .m | 4832 | 2026-07-26T04:04:08.564633+00:00 |
| 812 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_orbit_comparison_v24.m | .m | 5246 | 2026-07-26T04:04:08.646281+00:00 |
| 813 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_probabilistic_risk_v22opt.m | .m | 4783 | 2026-07-26T04:04:08.480358+00:00 |
| 814 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_separation_comparison_v23.m | .m | 10147 | 2026-07-26T04:04:08.572221+00:00 |
| 815 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_spectral_screening_v22opt.m | .m | 3271 | 2026-07-26T04:04:08.447352+00:00 |
| 816 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\INDEPENDENT_FORMULA_CHECKS.json | .json | 658 | 2026-07-26T04:04:08.532876+00:00 |
| 817 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\orbit_presets_v25.m | .m | 4766 | 2026-07-26T04:04:08.456358+00:00 |
| 818 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\run_optimized_v22.m | .m | 972 | 2026-07-26T04:04:08.600536+00:00 |
| 819 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\smoke_test_callbacks_v22opt.m | .m | 2682 | 2026-07-26T04:04:08.631884+00:00 |
| 820 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\solve_prestressed_modal.m | .m | 3152 | 2026-07-26T04:04:08.526876+00:00 |
| 821 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\src\escape\compute_escape_analysis_v24.m | .m | 19844 | 2026-07-26T04:04:08.754596+00:00 |
| 822 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 337557 | 2026-07-26T04:05:37.483891+00:00 |
| 823 | backup_before_codex_optimization\matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\validate_optimized_v22.m | .m | 9041 | 2026-07-26T04:04:08.580533+00:00 |
| 824 | backup_before_codex_optimization\matlab_code\untitled.m | .m | 3649 | 2026-06-08T07:28:39.361212+00:00 |
| 825 | backup_before_codex_optimization\matlab_code\v20_gui_report_results\build_final_gui_report.m | .m | 21365 | 2026-07-06T09:05:10.367652+00:00 |
| 826 | backup_before_codex_optimization\matlab_code\v20_gui_report_results\build_gui_report.m | .m | 8000 | 2026-07-06T08:59:14.093350+00:00 |
| 827 | backup_before_codex_optimization\matlab_code\v20_selected_results\build_final_docx.m | .m | 9088 | 2026-07-06T08:19:07.515536+00:00 |
| 828 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T07:03:30.696769+00:00 |
| 829 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\boley\plot_boley_sci_v24.m | .m | 9304 | 2026-07-17T07:03:30.698279+00:00 |
| 830 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T06:06:08.062199+00:00 |
| 831 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T06:06:08.062199+00:00 |
| 832 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T06:06:08.064722+00:00 |
| 833 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T06:06:08.067222+00:00 |
| 834 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T06:06:08.065721+00:00 |
| 835 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T06:06:08.086763+00:00 |
| 836 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-17T06:06:08.078233+00:00 |
| 837 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\compute_escape_analysis_v24.m | .m | 17007 | 2026-07-17T06:06:08.073722+00:00 |
| 838 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-17T06:06:08.081249+00:00 |
| 839 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-17T06:06:08.071222+00:00 |
| 840 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-17T06:06:08.080243+00:00 |
| 841 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-17T06:06:08.075223+00:00 |
| 842 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-17T06:06:08.076221+00:00 |
| 843 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-17T06:06:08.069722+00:00 |
| 844 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T06:06:08.082253+00:00 |
| 845 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-17T06:06:08.072222+00:00 |
| 846 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T06:06:08.090263+00:00 |
| 847 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T06:06:08.089264+00:00 |
| 848 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-17T07:11:42.338151+00:00 |
| 849 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-17T07:11:42.342149+00:00 |
| 850 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T06:06:08.127298+00:00 |
| 851 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-17T06:06:08.129798+00:00 |
| 852 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-17T06:06:08.133298+00:00 |
| 853 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T06:06:08.136798+00:00 |
| 854 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\ThermalResponseAnalysisSystem_v22_verified.m | .m | 213811 | 2026-07-17T07:11:42.313118+00:00 |
| 855 | backup_before_codex_optimization\matlab_code\v22_verified_delivery\validation_cases\case_template.m | .m | 3000 | 2026-07-17T06:06:08.301284+00:00 |
| 856 | backup_before_codex_optimization\matlab_code\validate_and_complete_params_v21.m | .m | 5033 | 2026-07-12T04:48:01.610916+00:00 |
| 857 | backup_before_codex_optimization\matlab_code\validate_and_normalize_params_v22.m | .m | 4138 | 2026-07-13T03:59:20.858519+00:00 |
| 858 | backup_before_codex_optimization\matlab_code\validate_tiv_innovations.m | .m | 2990 | 2026-07-22T11:19:50.632192+00:00 |
| 859 | backup_before_codex_optimization\matlab_code\validation_cases\case_template.m | .m | 3000 | 2026-07-17T05:58:53.608173+00:00 |
| 860 | backup_before_codex_optimization\matlab_code\validation_results_v20\00_environment\env_check.m | .m | 2266 | 2026-07-10T03:25:32.631029+00:00 |
| 861 | backup_before_codex_optimization\matlab_code\validation_results_v20\comprehensive_test.m | .m | 48033 | 2026-07-10T03:38:41.112401+00:00 |
| 862 | backup_before_codex_optimization\matlab_code\validation_results_v20\comprehensive_test_v2.m | .m | 28993 | 2026-07-10T03:44:54.017683+00:00 |
| 863 | backup_before_codex_optimization\matlab_code\validation_results_v20\generate_docx_report.m | .m | 8657 | 2026-07-10T08:12:59.660424+00:00 |
| 864 | backup_before_codex_optimization\matlab_code\validation_results_v20\gui_launch_test.m | .m | 2862 | 2026-07-10T03:48:07.387908+00:00 |
| 865 | backup_before_codex_optimization\matlab_code\verify_all_innovations.m | .m | 8056 | 2026-07-23T14:39:04.791597+00:00 |
| 866 | backup_before_codex_optimization\matlab_code\verify_blank_v28.m | .m | 1643 | 2026-07-20T13:39:19.864546+00:00 |
| 867 | backup_before_codex_optimization\matlab_code\verify_boley_final.m | .m | 1730 | 2026-07-20T09:26:11.880985+00:00 |
| 868 | backup_before_codex_optimization\matlab_code\verify_boley_runtime.m | .m | 1910 | 2026-07-19T17:16:06.267476+00:00 |
| 869 | backup_before_codex_optimization\matlab_code\verify_boley_v22.m | .m | 12731 | 2026-07-19T08:59:46.680999+00:00 |
| 870 | backup_before_codex_optimization\matlab_code\verify_boley_v25.m | .m | 2957 | 2026-07-19T16:59:15.562321+00:00 |
| 871 | backup_before_codex_optimization\matlab_code\verify_escape_time_detailed.m | .m | 8979 | 2026-07-04T16:03:17.149724+00:00 |
| 872 | backup_before_codex_optimization\matlab_code\verify_figd.m | .m | 1289 | 2026-07-19T17:23:15.350798+00:00 |
| 873 | backup_before_codex_optimization\matlab_code\verify_growth_v24.m | .m | 1869 | 2026-07-19T14:49:59.888121+00:00 |
| 874 | backup_before_codex_optimization\matlab_code\verify_gui_v22.m | .m | 17051 | 2026-07-19T08:43:11.621773+00:00 |
| 875 | backup_before_codex_optimization\matlab_code\verify_hub_v24.m | .m | 2150 | 2026-07-19T15:35:37.031973+00:00 |
| 876 | backup_before_codex_optimization\matlab_code\verify_p0.m | .m | 2412 | 2026-07-19T08:19:13.952928+00:00 |
| 877 | backup_before_codex_optimization\matlab_code\verify_sens_v24.m | .m | 1791 | 2026-07-19T14:29:16.461528+00:00 |
| 878 | backup_before_codex_optimization\matlab_code\verify_sep_v24.m | .m | 2143 | 2026-07-19T13:50:31.231102+00:00 |
| 879 | backup_before_codex_optimization\matlab_code\verify_table_v25.m | .m | 1333 | 2026-07-19T22:07:21.288059+00:00 |
| 880 | backup_before_codex_optimization\matlab_code\verify_v21_load.m | .m | 2056 | 2026-07-11T04:37:48.886043+00:00 |
| 881 | backup_before_codex_optimization\matlab_code\verify_v21_wiring.m | .m | 3784 | 2026-07-11T15:39:33.595740+00:00 |
| 882 | backup_before_codex_optimization\matlab_code\wire_v21_functions.m | .m | 6374 | 2026-07-11T15:33:14.445797+00:00 |
| 883 | backup_before_codex_optimization\tests\compare_1D_cases.m | .m | 11946 | 2026-07-01T03:43:11.039600+00:00 |
| 884 | backup_before_codex_optimization\tests\compare_2D_with_literature.m | .m | 13877 | 2026-06-27T15:07:05.026237+00:00 |
| 885 | backup_before_codex_optimization\tests\compare_all_2D_cases.m | .m | 18173 | 2026-06-28T08:15:56.366872+00:00 |
| 886 | backup_before_codex_optimization\tests\diagnose_2D_backend.m | .m | 12972 | 2026-06-27T09:28:23.980647+00:00 |
| 887 | backup_before_codex_optimization\tests\final_literature_comparison.m | .m | 18900 | 2026-06-27T15:30:27.231815+00:00 |
| 888 | backup_before_codex_optimization\tests\run_2D_GUI_display_validation.m | .m | 13852 | 2026-06-28T05:16:41.191650+00:00 |
| 889 | backup_before_codex_optimization\tests\run_2D_GUI_feature_gallery.m | .m | 26886 | 2026-06-27T16:34:58.059414+00:00 |
| 890 | backup_before_codex_optimization\tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-09T04:54:12.213705+00:00 |
| 891 | backup_before_codex_optimization\tests\run_case_with_auto_validation.m | .m | 12543 | 2026-07-01T07:35:00.357645+00:00 |
| 892 | backup_before_codex_optimization\tests\run_debug_2D_plate.m | .m | 21731 | 2026-06-27T09:58:58.864118+00:00 |
| 893 | backup_before_codex_optimization\tests\run_literature_case.m | .m | 11896 | 2026-07-01T07:07:47.466667+00:00 |
| 894 | backup_before_codex_optimization\tests\run_validation_1D.m | .m | 1559 | 2026-06-27T06:08:47.762318+00:00 |
| 895 | backup_before_codex_optimization\tests\run_validation_2D_backend.m | .m | 3480 | 2026-06-27T06:40:37.499234+00:00 |
| 896 | backup_before_codex_optimization\tests\run_validation_2D_plate.m | .m | 7440 | 2026-06-27T08:04:12.206905+00:00 |
| 897 | backup_before_codex_optimization\tests\supplement_1D_cases.m | .m | 17454 | 2026-07-01T05:29:48.901053+00:00 |
| 898 | backup_before_codex_optimization\tests\test_heatFluxModel.m | .m | 1276 | 2026-07-09T04:54:12.139705+00:00 |
| 899 | backup_before_codex_optimization\tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-09T04:54:12.097704+00:00 |
| 900 | backup_before_codex_optimization\tests\validate_result_physics.m | .m | 17344 | 2026-07-01T07:32:48.339494+00:00 |
| 901 | backup_before_reorganization\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-09T04:54:10.347617+00:00 |
| 902 | backup_before_reorganization\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-09T04:54:10.093432+00:00 |
| 903 | backup_before_reorganization\common\daf_f_spectral.m | .m | 2732 | 2026-07-09T04:54:10.092431+00:00 |
| 904 | backup_before_reorganization\common\export_results.m | .m | 1597 | 2026-07-09T04:54:10.095432+00:00 |
| 905 | backup_before_reorganization\common\fft_analysis.m | .m | 3199 | 2026-07-09T04:54:10.094433+00:00 |
| 906 | backup_before_reorganization\common\newmark_solver.m | .m | 1994 | 2026-07-09T04:54:10.093432+00:00 |
| 907 | backup_before_reorganization\common\plot_settings.m | .m | 1156 | 2026-07-09T04:54:10.094433+00:00 |
| 908 | backup_before_reorganization\common\thermal_load_model.m | .m | 5987 | 2026-07-09T04:54:10.092431+00:00 |
| 909 | backup_before_reorganization\computeDAFAlpha2D.m | .m | 9559 | 2026-07-09T04:54:10.235619+00:00 |
| 910 | backup_before_reorganization\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-09T04:54:10.262619+00:00 |
| 911 | backup_before_reorganization\computeThermalStress2D.m | .m | 3459 | 2026-07-09T04:54:10.291618+00:00 |
| 912 | backup_before_reorganization\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-09T04:54:10.319618+00:00 |
| 913 | backup_before_reorganization\heatFluxModel.m | .m | 4777 | 2026-07-09T04:54:10.175610+00:00 |
| 914 | backup_before_reorganization\heatFluxModel2D.m | .m | 5203 | 2026-07-09T04:54:10.209043+00:00 |
| 915 | backup_before_reorganization\model_2D\compute_2D_temperature.m | .m | 1564 | 2026-07-09T04:54:10.056432+00:00 |
| 916 | backup_before_reorganization\model_2D\compute_2D_thermal_load.m | .m | 3162 | 2026-07-09T04:54:10.055431+00:00 |
| 917 | backup_before_reorganization\model_2D\create_2D_plate_model.m | .m | 8314 | 2026-07-09T04:54:10.054431+00:00 |
| 918 | backup_before_reorganization\model_2D\plate_analysis_modules.m | .m | 7466 | 2026-07-09T04:54:10.052432+00:00 |
| 919 | backup_before_reorganization\model_2D\plot_2D_results.m | .m | 8098 | 2026-07-09T04:54:10.053432+00:00 |
| 920 | backup_before_reorganization\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-09T04:54:10.053432+00:00 |
| 921 | backup_before_reorganization\model_2D\solve_2D_plate_response.m | .m | 11506 | 2026-07-09T04:54:10.054431+00:00 |
| 922 | backup_before_reorganization\model_2D\solve_2D_TIV_response.m | .m | 6861 | 2026-07-09T04:54:10.056432+00:00 |
| 923 | backup_before_reorganization\performThermalAnalysis2D_Enhanced.m | .m | 17312 | 2026-07-09T04:54:10.147611+00:00 |
| 924 | backup_before_reorganization\plate\assemble_plate_stiffness_mass.m | .m | 9388 | 2026-07-09T04:54:10.017433+00:00 |
| 925 | backup_before_reorganization\plate\plate_analysis_modules.m | .m | 7466 | 2026-07-09T04:54:10.019432+00:00 |
| 926 | backup_before_reorganization\plate\plate_export.m | .m | 9466 | 2026-07-09T04:54:10.019432+00:00 |
| 927 | backup_before_reorganization\plate\plate_heat_flux.m | .m | 3033 | 2026-07-09T04:54:10.018433+00:00 |
| 928 | backup_before_reorganization\plate\plate_params.m | .m | 8197 | 2026-07-09T04:54:10.021431+00:00 |
| 929 | backup_before_reorganization\plate\plate_solver_2D.m | .m | 9499 | 2026-07-09T04:54:10.018433+00:00 |
| 930 | backup_before_reorganization\plate\plate_static_demo.m | .m | 13553 | 2026-07-09T04:54:10.020432+00:00 |
| 931 | backup_before_reorganization\TIV_2D_GUI.m | .m | 23529 | 2026-07-09T04:54:09.988432+00:00 |
| 932 | backup_before_v21_verified\adapt_time_step.m | .m | 2704 | 2026-07-12T04:38:43.970306+00:00 |
| 933 | backup_before_v21_verified\adapt_time_step_v21.m | .m | 3133 | 2026-07-12T04:38:43.977820+00:00 |
| 934 | backup_before_v21_verified\audit_script_v21.m | .m | 7097 | 2026-07-12T04:38:43.986323+00:00 |
| 935 | backup_before_v21_verified\build_final_report_simple.m | .m | 11834 | 2026-07-12T04:38:44.004349+00:00 |
| 936 | backup_before_v21_verified\build_phase2_deliverables.m | .m | 12579 | 2026-07-12T04:38:44.012359+00:00 |
| 937 | backup_before_v21_verified\build_rayleigh_damping.m | .m | 4513 | 2026-07-12T04:38:44.022868+00:00 |
| 938 | backup_before_v21_verified\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-12T04:38:44.048394+00:00 |
| 939 | backup_before_v21_verified\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-12T04:38:44.056398+00:00 |
| 940 | backup_before_v21_verified\compute_effective_boley_analytical.m | .m | 2076 | 2026-07-12T04:38:44.100454+00:00 |
| 941 | backup_before_v21_verified\compute_heat_flux_profile.m | .m | 8372 | 2026-07-12T04:38:44.115679+00:00 |
| 942 | backup_before_v21_verified\compute_hub_beam_frequency.m | .m | 938 | 2026-07-12T04:38:44.130194+00:00 |
| 943 | backup_before_v21_verified\compute_hub_beam_frequency_v21.m | .m | 9149 | 2026-07-12T04:38:44.138203+00:00 |
| 944 | backup_before_v21_verified\compute_sensitivity_tornado.m | .m | 2775 | 2026-07-12T04:38:44.155715+00:00 |
| 945 | backup_before_v21_verified\compute_sensitivity_v21.m | .m | 4449 | 2026-07-12T04:38:44.164725+00:00 |
| 946 | backup_before_v21_verified\compute_separation_metrics.m | .m | 3029 | 2026-07-12T04:38:44.180743+00:00 |
| 947 | backup_before_v21_verified\compute_theoretical_f1.m | .m | 1072 | 2026-07-12T04:38:44.193753+00:00 |
| 948 | backup_before_v21_verified\computeDAFAlpha2D.m | .m | 9559 | 2026-07-12T04:38:44.069424+00:00 |
| 949 | backup_before_v21_verified\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-12T04:38:44.077426+00:00 |
| 950 | backup_before_v21_verified\computeThermalStress2D.m | .m | 3459 | 2026-07-12T04:38:44.084932+00:00 |
| 951 | backup_before_v21_verified\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-12T04:38:44.207767+00:00 |
| 952 | backup_before_v21_verified\daf_f_spectral.m | .m | 2742 | 2026-07-12T04:38:44.215274+00:00 |
| 953 | backup_before_v21_verified\debug_boley_line.m | .m | 2137 | 2026-07-12T04:38:44.222279+00:00 |
| 954 | backup_before_v21_verified\debug_gui_axes.m | .m | 3974 | 2026-07-12T04:38:44.239796+00:00 |
| 955 | backup_before_v21_verified\debug_gui_axes2.m | .m | 2736 | 2026-07-12T04:38:44.256314+00:00 |
| 956 | backup_before_v21_verified\demo_flutter_criterion_v21.m | .m | 6399 | 2026-07-12T04:38:44.271832+00:00 |
| 957 | backup_before_v21_verified\demo_flutter_criterion_v21_tmp.m | .m | 10815 | 2026-07-12T04:38:44.286345+00:00 |
| 958 | backup_before_v21_verified\demo_orbit_comparison_v21.m | .m | 8111 | 2026-07-12T04:38:44.301367+00:00 |
| 959 | backup_before_v21_verified\detect_escape_time.m | .m | 1807 | 2026-07-12T04:38:44.317894+00:00 |
| 960 | backup_before_v21_verified\detect_escape_time_v21.m | .m | 5121 | 2026-07-12T04:38:44.327902+00:00 |
| 961 | backup_before_v21_verified\displayDAFAlphaResults_v201.m | .m | 23729 | 2026-07-12T04:38:44.344415+00:00 |
| 962 | backup_before_v21_verified\displayFrequencyDomainAnalysis.m | .m | 10653 | 2026-07-12T04:38:44.358426+00:00 |
| 963 | backup_before_v21_verified\element_factory.m | .m | 5960 | 2026-07-12T04:38:44.371937+00:00 |
| 964 | backup_before_v21_verified\evaluate_boley.m | .m | 11810 | 2026-07-12T04:38:44.387954+00:00 |
| 965 | backup_before_v21_verified\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-12T04:38:44.379949+00:00 |
| 966 | backup_before_v21_verified\fix_escape_table.m | .m | 2529 | 2026-07-12T04:38:44.400465+00:00 |
| 967 | backup_before_v21_verified\generate_final_report.m | .m | 20347 | 2026-07-12T04:38:44.423492+00:00 |
| 968 | backup_before_v21_verified\generate_function_judgment_report.m | .m | 55052 | 2026-07-12T04:38:44.443512+00:00 |
| 969 | backup_before_v21_verified\generate_strict_comparison_report.m | .m | 15356 | 2026-07-12T04:38:44.466526+00:00 |
| 970 | backup_before_v21_verified\gravity_correction_factor.m | .m | 1500 | 2026-07-12T04:38:44.489550+00:00 |
| 971 | backup_before_v21_verified\gravity_correction_factor_v21.m | .m | 8916 | 2026-07-12T04:38:44.497555+00:00 |
| 972 | backup_before_v21_verified\heatFluxModel.m | .m | 4777 | 2026-07-12T04:38:44.514574+00:00 |
| 973 | backup_before_v21_verified\heatFluxModel2D.m | .m | 5203 | 2026-07-12T04:38:44.523582+00:00 |
| 974 | backup_before_v21_verified\laminate_CLT_v21.m | .m | 11345 | 2026-07-12T04:38:44.530588+00:00 |
| 975 | backup_before_v21_verified\laminate_effective_props.m | .m | 1752 | 2026-07-12T04:38:44.550105+00:00 |
| 976 | backup_before_v21_verified\material_database.m | .m | 4602 | 2026-07-12T04:38:44.567617+00:00 |
| 977 | backup_before_v21_verified\model_to_params.m | .m | 1622 | 2026-07-12T04:38:44.580630+00:00 |
| 978 | backup_before_v21_verified\orbit_presets.m | .m | 3761 | 2026-07-12T04:38:44.593140+00:00 |
| 979 | backup_before_v21_verified\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-12T04:38:44.601649+00:00 |
| 980 | backup_before_v21_verified\performThermalAnalysis_Enhanced.m | .m | 90386 | 2026-07-12T04:38:44.616165+00:00 |
| 981 | backup_before_v21_verified\radiation_orbit_model_v21.m | .m | 7770 | 2026-07-12T04:38:44.623672+00:00 |
| 982 | backup_before_v21_verified\run_v20_selected_functions.m | .m | 17092 | 2026-07-12T04:38:44.641686+00:00 |
| 983 | backup_before_v21_verified\solve_structural_modes.m | .m | 6478 | 2026-07-12T04:38:44.652190+00:00 |
| 984 | backup_before_v21_verified\solve_thermal_transient_v21.m | .m | 13212 | 2026-07-12T04:38:44.662196+00:00 |
| 985 | backup_before_v21_verified\strict_gui_final.m | .m | 11472 | 2026-07-12T04:38:44.679717+00:00 |
| 986 | backup_before_v21_verified\strict_gui_reproduction_v20.m | .m | 17162 | 2026-07-12T04:38:44.693723+00:00 |
| 987 | backup_before_v21_verified\strict_gui_reproduction_v20_fixed.m | .m | 16491 | 2026-07-12T04:38:44.708751+00:00 |
| 988 | backup_before_v21_verified\test_boley_definition.m | .m | 3878 | 2026-07-12T04:38:44.716752+00:00 |
| 989 | backup_before_v21_verified\test_damping_gravity.m | .m | 2826 | 2026-07-12T04:38:44.725257+00:00 |
| 990 | backup_before_v21_verified\test_escape_callback.m | .m | 2585 | 2026-07-12T04:38:44.734766+00:00 |
| 991 | backup_before_v21_verified\test_hub_beam_limits.m | .m | 4277 | 2026-07-12T04:38:44.743272+00:00 |
| 992 | backup_before_v21_verified\test_laminate_ABD.m | .m | 4083 | 2026-07-12T04:38:44.751778+00:00 |
| 993 | backup_before_v21_verified\test_modal_frequency.m | .m | 3189 | 2026-07-12T04:38:44.761287+00:00 |
| 994 | backup_before_v21_verified\test_thermal_radiation_v21.m | .m | 4019 | 2026-07-12T04:38:44.768793+00:00 |
| 995 | backup_before_v21_verified\test_v21_integration.m | .m | 4624 | 2026-07-12T04:38:44.776796+00:00 |
| 996 | backup_before_v21_verified\ThermalResponseAnalysisSystem_v20.m | .m | 258104 | 2026-07-12T04:38:43.947775+00:00 |
| 997 | backup_before_v21_verified\ThermalResponseAnalysisSystem_v21_verified.m | .m | 265371 | 2026-07-12T04:38:43.955281+00:00 |
| 998 | backup_before_v21_verified\TIV_Model.m | .m | 7442 | 2026-07-12T04:38:43.928761+00:00 |
| 999 | backup_before_v21_verified\TIV_solve.m | .m | 4761 | 2026-07-12T04:38:43.937767+00:00 |
| 1000 | backup_before_v21_verified\untitled.m | .m | 3649 | 2026-07-12T04:38:44.792819+00:00 |
| 1001 | backup_before_v21_verified\verify_all_v21.m | .m | 9989 | 2026-07-12T04:38:44.809343+00:00 |
| 1002 | backup_before_v21_verified\verify_escape_time_detailed.m | .m | 8979 | 2026-07-12T04:38:44.831866+00:00 |
| 1003 | backup_before_v21_verified\verify_flutter_v21_final.m | .m | 7603 | 2026-07-12T04:38:44.853394+00:00 |
| 1004 | backup_before_v21_verified\verify_flutter_v21_step1.m | .m | 6840 | 2026-07-12T04:38:44.871919+00:00 |
| 1005 | backup_before_v21_verified\verify_v21_load.m | .m | 2056 | 2026-07-12T04:38:44.883936+00:00 |
| 1006 | backup_before_v21_verified\verify_v21_wiring.m | .m | 3784 | 2026-07-12T04:38:44.894447+00:00 |
| 1007 | backup_before_v21_verified\wire_v21_functions.m | .m | 6374 | 2026-07-12T04:38:44.902956+00:00 |
| 1008 | backup_v20_migration\compute_heat_flux_profile.m | .m | 8372 | 2026-07-08T13:52:34.665014+00:00 |
| 1009 | backup_v20_migration\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-08T13:52:34.597764+00:00 |
| 1010 | backup_v20_migration\daf_f_spectral.m | .m | 2732 | 2026-07-08T13:52:34.453358+00:00 |
| 1011 | backup_v20_migration\plate_heat_flux.m | .m | 3033 | 2026-07-08T13:52:34.956067+00:00 |
| 1012 | backup_v20_migration\plate_params.m | .m | 8197 | 2026-07-08T13:52:34.808047+00:00 |
| 1013 | backup_v20_migration\plate_solver_2D.m | .m | 9499 | 2026-07-08T13:52:34.916193+00:00 |
| 1014 | backup_v20_migration\ThermalResponseAnalysisSystem_v20.m | .m | 258103 | 2026-07-08T13:52:34.280437+00:00 |
| 1015 | backup_v20_migration\TIV_2D_GUI_v5_backup.m | .m | 23202 | 2026-07-09T02:57:07.646060+00:00 |
| 1016 | backup_v20_migration\TIV_2D_GUI_v6_backup.m | .m | 28999 | 2026-07-09T03:18:40.078149+00:00 |
| 1017 | cases\case_001_manuscript_baseline.json | .json | 2418 | 2026-07-01T07:02:28.243228+00:00 |
| 1018 | cases\case_002_Fan_2020_experiment.json | .json | 2707 | 2026-07-01T07:02:56.367011+00:00 |
| 1019 | cases\case_003_Bi_2024_experiment.json | .json | 2532 | 2026-07-01T07:21:35.340354+00:00 |
| 1020 | cases\paper_case_01_2D_plate.m | .m | 4202 | 2026-06-27T09:53:34.733120+00:00 |
| 1021 | CLAUDE.md | .md | 8076 | 2026-06-27T02:48:48.013115+00:00 |
| 1022 | data\2D_literature_case_registry.csv | .csv | 2829 | 2026-06-27T09:53:11.510763+00:00 |
| 1023 | docs\2D_GUI_display_map.md | .md | 1925 | 2026-06-28T04:23:49.991942+00:00 |
| 1024 | docs\2D_GUI_function_map.md | .md | 3647 | 2026-06-27T16:50:07.686664+00:00 |
| 1025 | docs\2D_literature_case_review.md | .md | 7555 | 2026-06-27T09:52:23.467931+00:00 |
| 1026 | docs\function_index.md | .md | 2151 | 2026-07-09T04:55:29.077681+00:00 |
| 1027 | examples\example_1D_TIV.m | .m | 908 | 2026-06-27T06:08:09.852441+00:00 |
| 1028 | examples\example_2D_plate_TIV.m | .m | 829 | 2026-06-27T06:08:20.541029+00:00 |
| 1029 | examples\run_2D_TIV_optimized.m | .m | 11772 | 2026-07-09T04:54:12.533432+00:00 |
| 1030 | legacy\TIV_2D_GUI_v6_archived.m | .m | 30347 | 2026-07-09T04:21:21.163647+00:00 |
| 1031 | manuscript\空间柔性结构热致响应分析中的太阳热流时变模型研究(大纲)6.1日版本.docx | .docx | 6795661 | 2026-06-23T07:46:12.026574+00:00 |
| 1032 | manuscript_extracted.txt | .txt | 0 | 2026-06-25T02:15:55.029515+00:00 |
| 1033 | manuscript_text.txt | .txt | 57715 | 2026-06-25T02:17:10.690455+00:00 |
| 1034 | manuscript_text5.txt | .txt | 38287 | 2026-06-25T02:18:48.446522+00:00 |
| 1035 | matlab_code\01_literature_inventory.csv | .csv | 110623 | 2026-07-11T09:33:42.784662+00:00 |
| 1036 | matlab_code\02_unreadable_or_uncertain_files.md | .md | 6028 | 2026-07-11T09:39:09.476680+00:00 |
| 1037 | matlab_code\03_duplicate_literature_mapping.csv | .csv | 30539 | 2026-07-11T09:38:07.512979+00:00 |
| 1038 | matlab_code\04_literature_topic_review.md | .md | 10579 | 2026-07-11T09:52:54.388510+00:00 |
| 1039 | matlab_code\05_formula_evidence_matrix.csv | .csv | 5968 | 2026-07-11T09:51:09.439321+00:00 |
| 1040 | matlab_code\06_literature_code_traceability.csv | .csv | 4656 | 2026-07-11T09:51:09.445336+00:00 |
| 1041 | matlab_code\07_model_recommendations_before_coding.md | .md | 4438 | 2026-07-11T09:53:40.959262+00:00 |
| 1042 | matlab_code\08_physical_model_specification.md | .md | 8568 | 2026-07-11T10:19:54.699686+00:00 |
| 1043 | matlab_code\09_data_dictionary.md | .md | 6853 | 2026-07-11T10:22:45.590535+00:00 |
| 1044 | matlab_code\10_validation_plan.md | .md | 5138 | 2026-07-11T10:23:40.599618+00:00 |
| 1045 | matlab_code\adapt_time_step.m | .m | 2704 | 2026-07-04T15:15:54.033788+00:00 |
| 1046 | matlab_code\adapt_time_step_v21.m | .m | 3133 | 2026-07-11T05:12:38.607921+00:00 |
| 1047 | matlab_code\analyze_thermal_response_stability_v22.m | .m | 7010 | 2026-07-14T02:35:08.964748+00:00 |
| 1048 | matlab_code\assemble_geometric_stiffness_beam.m | .m | 2947 | 2026-07-19T12:28:36.196620+00:00 |
| 1049 | matlab_code\audit\function_inventory.csv | .csv | 3821 | 2026-07-17T05:57:25.485767+00:00 |
| 1050 | matlab_code\audit\theory_equation_map.md | .md | 5784 | 2026-07-17T06:00:46.492299+00:00 |
| 1051 | matlab_code\audit_phase0_v22.m | .m | 5972 | 2026-07-13T03:54:22.196386+00:00 |
| 1052 | matlab_code\audit_phase1.m | .m | 6284 | 2026-07-12T04:39:34.440363+00:00 |
| 1053 | matlab_code\audit_phase1_log.txt | .txt | 17688 | 2026-07-12T04:40:56.998614+00:00 |
| 1054 | matlab_code\audit_script_v21.m | .m | 7097 | 2026-07-11T04:24:39.635713+00:00 |
| 1055 | matlab_code\audit_v21_log.txt | .txt | 5497 | 2026-07-11T04:28:25.512510+00:00 |
| 1056 | matlab_code\backup_before_escape_fix_20260718_001728\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-17T16:17:28.912347+00:00 |
| 1057 | matlab_code\backup_before_escape_fix_20260718_001728\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T16:17:28.891344+00:00 |
| 1058 | matlab_code\backup_before_escape_fix_20260718_001728\ThermalResponseAnalysisSystem_v22.m | .m | 212089 | 2026-07-17T16:17:28.865864+00:00 |
| 1059 | matlab_code\backup_before_gravity_revision_20260717_183821\ThermalResponseAnalysisSystem_v22.m | .m | 215691 | 2026-07-17T10:38:21.466768+00:00 |
| 1060 | matlab_code\backup_before_material_revision_20260717_150458\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T07:04:58.603083+00:00 |
| 1061 | matlab_code\backup_before_material_revision_20260717_150458\src\boley\plot_boley_sci_v24.m | .m | 9304 | 2026-07-17T07:04:58.605096+00:00 |
| 1062 | matlab_code\backup_before_material_revision_20260717_150458\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T07:04:58.612097+00:00 |
| 1063 | matlab_code\backup_before_material_revision_20260717_150458\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T07:04:58.611095+00:00 |
| 1064 | matlab_code\backup_before_material_revision_20260717_150458\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T07:04:58.582979+00:00 |
| 1065 | matlab_code\backup_before_material_revision_20260717_150458\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T07:04:58.585484+00:00 |
| 1066 | matlab_code\backup_before_material_revision_20260717_150458\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T07:04:58.584487+00:00 |
| 1067 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T07:04:58.600568+00:00 |
| 1068 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-17T07:04:58.593066+00:00 |
| 1069 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\compute_escape_analysis_v24.m | .m | 17007 | 2026-07-17T07:04:58.590067+00:00 |
| 1070 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-17T07:04:58.596067+00:00 |
| 1071 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-17T07:04:58.588052+00:00 |
| 1072 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-17T07:04:58.594567+00:00 |
| 1073 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-17T07:04:58.591567+00:00 |
| 1074 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-17T07:04:58.592066+00:00 |
| 1075 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-17T07:04:58.586992+00:00 |
| 1076 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T07:04:58.597068+00:00 |
| 1077 | matlab_code\backup_before_material_revision_20260717_150458\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-17T07:04:58.588557+00:00 |
| 1078 | matlab_code\backup_before_material_revision_20260717_150458\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T07:04:58.608596+00:00 |
| 1079 | matlab_code\backup_before_material_revision_20260717_150458\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T07:04:58.607096+00:00 |
| 1080 | matlab_code\backup_before_material_revision_20260717_150458\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T07:04:58.648550+00:00 |
| 1081 | matlab_code\backup_before_material_revision_20260717_150458\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-17T07:04:58.647040+00:00 |
| 1082 | matlab_code\backup_before_material_revision_20260717_150458\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-17T07:04:58.649555+00:00 |
| 1083 | matlab_code\backup_before_material_revision_20260717_150458\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T07:04:58.650061+00:00 |
| 1084 | matlab_code\backup_before_material_revision_20260717_150458\ThermalResponseAnalysisSystem_v22.m | .m | 216479 | 2026-07-17T07:04:58.546119+00:00 |
| 1085 | matlab_code\backup_before_material_revision_20260717_180724\ThermalResponseAnalysisSystem_v22.m | .m | 214025 | 2026-07-17T10:07:24.329756+00:00 |
| 1086 | matlab_code\backup_before_orbit_revision_20260717_183106\ThermalResponseAnalysisSystem_v22.m | .m | 214162 | 2026-07-17T10:31:06.284241+00:00 |
| 1087 | matlab_code\backup_before_sensitivity_revision_20260717_190947\ThermalResponseAnalysisSystem_v22.m | .m | 216331 | 2026-07-17T11:09:47.132644+00:00 |
| 1088 | matlab_code\backup_before_separation_fix\compute_separation_metrics.m | .m | 13982 | 2026-07-12T13:44:37.051193+00:00 |
| 1089 | matlab_code\backup_before_separation_fix\compute_separation_metrics_v21.m | .m | 4794 | 2026-07-12T13:44:37.083199+00:00 |
| 1090 | matlab_code\backup_before_separation_fix\performThermalAnalysis_Enhanced.m | .m | 90386 | 2026-07-12T13:44:37.124192+00:00 |
| 1091 | matlab_code\backup_before_separation_fix\ThermalResponseAnalysisSystem_v21_verified.m | .m | 266025 | 2026-07-12T13:44:36.985667+00:00 |
| 1092 | matlab_code\backup_before_separation_revision_20260717_184827\ThermalResponseAnalysisSystem_v22.m | .m | 216067 | 2026-07-17T10:48:27.256444+00:00 |
| 1093 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\Composite_Active_Function_Audit_v24.md | .md | 2825 | 2026-07-17T05:56:29.061402+00:00 |
| 1094 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\Composite_CLT_Validation_v24.md | .md | 4908 | 2026-07-17T05:56:29.063901+00:00 |
| 1095 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\escape_literature_to_code_matrix.md | .md | 15111 | 2026-07-17T05:56:29.049890+00:00 |
| 1096 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\escape_module_audit.md | .md | 12028 | 2026-07-17T05:56:29.073432+00:00 |
| 1097 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\escape_path_conflict_report.txt | .txt | 10749 | 2026-07-17T05:56:29.069434+00:00 |
| 1098 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\escape_refactor_summary_v24.md | .md | 7134 | 2026-07-17T05:56:29.050890+00:00 |
| 1099 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\HubBeam_Active_Function_Audit_v24.md | .md | 2927 | 2026-07-17T05:56:29.070933+00:00 |
| 1100 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\HubBeam_Model_Derivation_v24.md | .md | 5054 | 2026-07-17T05:56:29.066411+00:00 |
| 1101 | matlab_code\backup_before_v22_theory_revision_20260717_135628\docs\separation_module_audit.md | .md | 3536 | 2026-07-17T05:56:29.059402+00:00 |
| 1102 | matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix.csv | .csv | 2348 | 2026-07-17T05:56:29.019780+00:00 |
| 1103 | matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-17T05:56:28.973601+00:00 |
| 1104 | matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-17T05:56:29.011219+00:00 |
| 1105 | matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-17T05:56:28.983608+00:00 |
| 1106 | matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_new_esc_cb_v23.txt | .txt | 2941 | 2026-07-17T05:56:29.019006+00:00 |
| 1107 | matlab_code\backup_before_v22_theory_revision_20260717_135628\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-17T05:56:29.007700+00:00 |
| 1108 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T05:56:28.865983+00:00 |
| 1109 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:56:28.868496+00:00 |
| 1110 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T05:56:28.867491+00:00 |
| 1111 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T05:56:28.886009+00:00 |
| 1112 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-17T05:56:28.880000+00:00 |
| 1113 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\compute_escape_analysis_v24.m | .m | 17007 | 2026-07-17T05:56:28.875000+00:00 |
| 1114 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-17T05:56:28.882500+00:00 |
| 1115 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-17T05:56:28.872500+00:00 |
| 1116 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-17T05:56:28.881502+00:00 |
| 1117 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-17T05:56:28.876501+00:00 |
| 1118 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-17T05:56:28.878000+00:00 |
| 1119 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-17T05:56:28.871000+00:00 |
| 1120 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T05:56:28.884011+00:00 |
| 1121 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-17T05:56:28.873500+00:00 |
| 1122 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T05:56:28.890029+00:00 |
| 1123 | matlab_code\backup_before_v22_theory_revision_20260717_135628\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T05:56:28.889023+00:00 |
| 1124 | matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T05:56:28.929975+00:00 |
| 1125 | matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-17T05:56:28.928975+00:00 |
| 1126 | matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-17T05:56:28.930975+00:00 |
| 1127 | matlab_code\backup_before_v22_theory_revision_20260717_135628\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T05:56:28.932475+00:00 |
| 1128 | matlab_code\backup_before_v22_theory_revision_20260717_135628\ThermalResponseAnalysisSystem_v22.m | .m | 213999 | 2026-07-17T05:56:28.813017+00:00 |
| 1129 | matlab_code\before_after_results.md | .md | 4131 | 2026-07-11T10:47:49.113588+00:00 |
| 1130 | matlab_code\benchmark_tiv_solver_v22.m | .m | 2139 | 2026-07-13T04:34:27.953076+00:00 |
| 1131 | matlab_code\Boley_analysis_results.csv | .csv | 564 | 2026-07-14T08:19:29.101314+00:00 |
| 1132 | matlab_code\boley_sci_output\Boley_a_B_number.pdf | .pdf | 52300 | 2026-07-14T09:33:24.580201+00:00 |
| 1133 | matlab_code\boley_sci_output\Boley_b_DAF.pdf | .pdf | 49531 | 2026-07-14T09:33:27.413268+00:00 |
| 1134 | matlab_code\boley_sci_output\Boley_c_tau.pdf | .pdf | 48045 | 2026-07-14T09:33:29.469700+00:00 |
| 1135 | matlab_code\build_phase2_deliverables.m | .m | 12579 | 2026-07-11T09:50:31.161408+00:00 |
| 1136 | matlab_code\build_radiation_history_v22.m | .m | 6033 | 2026-07-13T04:05:42.415353+00:00 |
| 1137 | matlab_code\build_rayleigh_damping.m | .m | 4513 | 2026-07-11T04:52:46.962281+00:00 |
| 1138 | matlab_code\bulk_material_database_v22.m | .m | 6362 | 2026-07-14T01:21:05.523680+00:00 |
| 1139 | matlab_code\change_log.md | .md | 6249 | 2026-07-11T04:58:07.831049+00:00 |
| 1140 | matlab_code\check_ends.m | .m | 952 | 2026-07-14T03:02:56.455586+00:00 |
| 1141 | matlab_code\classify_amplitude_regime_v24.m | .m | 8763 | 2026-07-19T14:45:40.849437+00:00 |
| 1142 | matlab_code\classify_boley_screening_region.m | .m | 836 | 2026-07-19T17:15:58.842585+00:00 |
| 1143 | matlab_code\code_audit_before_modification.md | .md | 9948 | 2026-07-11T04:32:40.057139+00:00 |
| 1144 | matlab_code\CODE_AUDIT_REPORT.md | .md | 8311 | 2026-07-06T05:44:06.546014+00:00 |
| 1145 | matlab_code\composite_material_database_v24.m | .m | 10261 | 2026-07-17T04:32:42.340940+00:00 |
| 1146 | matlab_code\compute_annular_section_v22.m | .m | 1434 | 2026-07-13T03:58:36.762381+00:00 |
| 1147 | matlab_code\compute_boley_analysis_v22.m | .m | 7994 | 2026-07-14T06:06:08.932695+00:00 |
| 1148 | matlab_code\compute_boley_scan_v23.m | .m | 3822 | 2026-07-14T09:28:52.381269+00:00 |
| 1149 | matlab_code\compute_boley_screening_v22.m | .m | 26370 | 2026-07-21T06:00:22.839648+00:00 |
| 1150 | matlab_code\compute_boley_sensitivity_v23.m | .m | 8195 | 2026-07-19T14:32:18.950581+00:00 |
| 1151 | matlab_code\compute_composite_clt_v23.m | .m | 3606 | 2026-07-14T12:17:31.445377+00:00 |
| 1152 | matlab_code\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 1153 | matlab_code\compute_effective_boley_analytical.m | .m | 2076 | 2026-07-11T15:36:20.319257+00:00 |
| 1154 | matlab_code\compute_escape_analysis_v23.m | .m | 8450 | 2026-07-14T10:31:51.714302+00:00 |
| 1155 | matlab_code\compute_gravity_correction_v23.m | .m | 6788 | 2026-07-14T10:07:18.427885+00:00 |
| 1156 | matlab_code\compute_gravity_correction_v24.m | .m | 11940 | 2026-07-19T12:37:52.243575+00:00 |
| 1157 | matlab_code\compute_heat_flux_profile.m | .m | 108 | 2026-07-18T14:30:18.151326+00:00 |
| 1158 | matlab_code\compute_heat_flux_profile_v25.m | .m | 5640 | 2026-07-18T14:30:18.158325+00:00 |
| 1159 | matlab_code\compute_hub_beam_frequency.m | .m | 675 | 2026-07-14T02:59:10.142114+00:00 |
| 1160 | matlab_code\compute_hub_beam_frequency_v21.m | .m | 9168 | 2026-07-12T05:46:04.355431+00:00 |
| 1161 | matlab_code\compute_hub_beam_frequency_v22.m | .m | 4464 | 2026-07-14T02:57:05.159692+00:00 |
| 1162 | matlab_code\compute_hub_beam_v23.m | .m | 3530 | 2026-07-14T12:11:09.993253+00:00 |
| 1163 | matlab_code\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T04:59:27.852298+00:00 |
| 1164 | matlab_code\compute_material_indices_v22.m | .m | 2819 | 2026-07-14T01:19:16.145218+00:00 |
| 1165 | matlab_code\compute_material_properties_v22.m | .m | 5631 | 2026-07-14T01:24:54.200627+00:00 |
| 1166 | matlab_code\compute_material_screening_v23.m | .m | 6041 | 2026-07-14T09:46:17.378236+00:00 |
| 1167 | matlab_code\compute_multi_radiation_flux_v22.m | .m | 5624 | 2026-07-14T02:39:45.610002+00:00 |
| 1168 | matlab_code\compute_multi_radiation_v23.m | .m | 8568 | 2026-07-19T14:56:39.569561+00:00 |
| 1169 | matlab_code\compute_orbit_boley_v22.m | .m | 3291 | 2026-07-14T01:55:54.239393+00:00 |
| 1170 | matlab_code\compute_orbit_comparison_v23.m | .m | 4583 | 2026-07-14T09:54:22.667607+00:00 |
| 1171 | matlab_code\compute_orbit_comparison_v24.m | .m | 8860 | 2026-07-22T03:57:38.257881+00:00 |
| 1172 | matlab_code\compute_orbit_environment_v22.m | .m | 3960 | 2026-07-14T01:54:19.498858+00:00 |
| 1173 | matlab_code\compute_sensitivity_tornado.m | .m | 616 | 2026-07-13T04:40:00.150317+00:00 |
| 1174 | matlab_code\compute_sensitivity_v21.m | .m | 4449 | 2026-07-11T05:11:27.015284+00:00 |
| 1175 | matlab_code\compute_sensitivity_v22.m | .m | 7179 | 2026-07-13T04:33:56.583481+00:00 |
| 1176 | matlab_code\compute_separation_comparison_v23.m | .m | 9472 | 2026-07-19T13:49:35.920684+00:00 |
| 1177 | matlab_code\compute_separation_metrics.m | .m | 14184 | 2026-07-12T13:55:44.790505+00:00 |
| 1178 | matlab_code\compute_separation_metrics_v21.m | .m | 4794 | 2026-07-12T05:05:15.240894+00:00 |
| 1179 | matlab_code\compute_theoretical_f1.m | .m | 1072 | 2026-07-11T15:35:45.818456+00:00 |
| 1180 | matlab_code\debug_boley_line.m | .m | 2137 | 2026-07-11T04:50:21.832948+00:00 |
| 1181 | matlab_code\debug_growth2.m | .m | 1190 | 2026-07-19T14:49:25.385628+00:00 |
| 1182 | matlab_code\debug_growth_v24.m | .m | 1002 | 2026-07-19T14:48:55.994019+00:00 |
| 1183 | matlab_code\debug_prestress.m | .m | 703 | 2026-07-19T12:37:20.564712+00:00 |
| 1184 | matlab_code\detect_escape_time.m | .m | 1807 | 2026-07-11T15:38:59.079381+00:00 |
| 1185 | matlab_code\detect_escape_time_v21.m | .m | 2475 | 2026-07-12T05:08:46.411403+00:00 |
| 1186 | matlab_code\diag_separation.m | .m | 1538 | 2026-07-12T13:45:49.490127+00:00 |
| 1187 | matlab_code\diagnose_boley_render.m | .m | 2668 | 2026-07-20T08:35:38.864104+00:00 |
| 1188 | matlab_code\diagnose_inv_render.m | .m | 2333 | 2026-07-23T13:20:31.998656+00:00 |
| 1189 | matlab_code\diagnostics\separation_path_diagnostics.txt | .txt | 14432 | 2026-07-12T13:46:16.321347+00:00 |
| 1190 | matlab_code\displayFrequencyDomainAnalysis.m | .m | 10653 | 2026-07-03T15:47:12.335798+00:00 |
| 1191 | matlab_code\docs\CHANGELOG_v22_verified.md | .md | 5580 | 2026-07-17T05:59:46.107675+00:00 |
| 1192 | matlab_code\docs\Composite_Active_Function_Audit_v24.md | .md | 2825 | 2026-07-17T04:23:26.540748+00:00 |
| 1193 | matlab_code\docs\Composite_CLT_Validation_v24.md | .md | 4908 | 2026-07-17T04:38:32.132097+00:00 |
| 1194 | matlab_code\docs\escape_growth_event_fix_report.md | .md | 4618 | 2026-07-17T16:19:51.580672+00:00 |
| 1195 | matlab_code\docs\escape_literature_to_code_matrix.md | .md | 15111 | 2026-07-16T15:15:33.798023+00:00 |
| 1196 | matlab_code\docs\escape_module_audit.md | .md | 12028 | 2026-07-16T15:07:24.282550+00:00 |
| 1197 | matlab_code\docs\escape_path_conflict_report.txt | .txt | 10749 | 2026-07-16T15:08:18.618282+00:00 |
| 1198 | matlab_code\docs\escape_refactor_summary_v24.md | .md | 7134 | 2026-07-16T15:48:57.320174+00:00 |
| 1199 | matlab_code\docs\HubBeam_Active_Function_Audit_v24.md | .md | 2927 | 2026-07-17T04:49:39.692249+00:00 |
| 1200 | matlab_code\docs\HubBeam_Model_Derivation_v24.md | .md | 5054 | 2026-07-17T05:00:56.489275+00:00 |
| 1201 | matlab_code\docs\separation_module_audit.md | .md | 3536 | 2026-07-16T08:27:06.089005+00:00 |
| 1202 | matlab_code\docs\UNRESOLVED_ISSUES.md | .md | 3971 | 2026-07-17T06:00:09.984728+00:00 |
| 1203 | matlab_code\docs\VALIDATION_REPORT_v22_verified.md | .md | 7668 | 2026-07-17T06:01:28.290401+00:00 |
| 1204 | matlab_code\element_factory.m | .m | 5960 | 2026-06-27T03:45:51.865566+00:00 |
| 1205 | matlab_code\evaluate_boley.m | .m | 11810 | 2026-07-11T04:42:35.409215+00:00 |
| 1206 | matlab_code\evaluate_boley_from_frequency_v22.m | .m | 3295 | 2026-07-14T06:07:03.661052+00:00 |
| 1207 | matlab_code\evaluate_boley_v25.m | .m | 9392 | 2026-07-19T17:00:30.903677+00:00 |
| 1208 | matlab_code\evaluate_stability_v22.m | .m | 4940 | 2026-07-13T04:35:02.410439+00:00 |
| 1209 | matlab_code\export_boley_sci_v23.m | .m | 3700 | 2026-07-14T09:29:17.569577+00:00 |
| 1210 | matlab_code\export_innovation_results.m | .m | 6890 | 2026-07-25T09:29:22.934169+00:00 |
| 1211 | matlab_code\field_consistency_report.txt | .txt | 1456 | 2026-07-13T15:18:26.852689+00:00 |
| 1212 | matlab_code\field_consistency_scan.m | .m | 2207 | 2026-07-13T15:17:59.442755+00:00 |
| 1213 | matlab_code\fix_escape_table.m | .m | 2529 | 2026-07-11T16:13:09.830343+00:00 |
| 1214 | matlab_code\fix_gravity_v21.m | .m | 4617 | 2026-07-12T05:36:51.513723+00:00 |
| 1215 | matlab_code\fix_sensitivity_delegate.m | .m | 5879 | 2026-07-12T10:02:14.268401+00:00 |
| 1216 | matlab_code\formula_source_mapping.csv | .csv | 2083 | 2026-07-11T10:49:01.872445+00:00 |
| 1217 | matlab_code\frequency_validation.csv | .csv | 345 | 2026-07-11T04:39:44.794288+00:00 |
| 1218 | matlab_code\get_temperature_dof_map_v22.m | .m | 4662 | 2026-07-13T04:04:40.716509+00:00 |
| 1219 | matlab_code\gravity_correction_factor.m | .m | 945 | 2026-07-14T03:11:35.945184+00:00 |
| 1220 | matlab_code\gravity_correction_factor_v21.m | .m | 3029 | 2026-07-12T05:37:18.174456+00:00 |
| 1221 | matlab_code\gravity_correction_factor_v22_fixed.m | .m | 5709 | 2026-07-14T02:06:25.450649+00:00 |
| 1222 | matlab_code\iif_str.m | .m | 234 | 2026-07-19T08:42:42.851149+00:00 |
| 1223 | matlab_code\initialize_hub_beam_result_v22.m | .m | 1327 | 2026-07-14T02:55:11.270422+00:00 |
| 1224 | matlab_code\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T04:58:21.741774+00:00 |
| 1225 | matlab_code\laminate_CLT_v21.m | .m | 11345 | 2026-07-11T05:05:41.414638+00:00 |
| 1226 | matlab_code\laminate_CLT_v22.m | .m | 7581 | 2026-07-13T05:27:03.868961+00:00 |
| 1227 | matlab_code\laminate_effective_props.m | .m | 448 | 2026-07-13T05:27:52.314167+00:00 |
| 1228 | matlab_code\legacy_disabled\boley_old_versions\compute_boley_scan_optimized.m | .m | 17311 | 2026-07-19T02:42:55.945464+00:00 |
| 1229 | matlab_code\legacy_disabled\boley_old_versions\plot_boley_sci_optimized.m | .m | 7783 | 2026-07-19T02:43:10.116972+00:00 |
| 1230 | matlab_code\legacy_disabled\boley_old_versions\render_boley_gui_optimized.m | .m | 8056 | 2026-07-19T02:43:03.839310+00:00 |
| 1231 | matlab_code\legacy_v20\build_final_report_simple.m | .m | 11834 | 2026-07-08T05:33:02.767556+00:00 |
| 1232 | matlab_code\legacy_v20\daf_alpha_improved_v20.m | .m | 13421 | 2026-06-27T03:11:36.120443+00:00 |
| 1233 | matlab_code\legacy_v20\debug_gui_axes.m | .m | 3974 | 2026-07-06T13:45:25.715055+00:00 |
| 1234 | matlab_code\legacy_v20\debug_gui_axes2.m | .m | 2736 | 2026-07-06T13:46:31.598580+00:00 |
| 1235 | matlab_code\legacy_v20\demo_flutter_criterion_v21.m | .m | 6399 | 2026-07-04T03:24:41.441911+00:00 |
| 1236 | matlab_code\legacy_v20\demo_flutter_criterion_v21_tmp.m | .m | 10815 | 2026-07-04T03:24:02.939577+00:00 |
| 1237 | matlab_code\legacy_v20\demo_orbit_comparison_v21.m | .m | 8111 | 2026-07-04T07:56:44.104091+00:00 |
| 1238 | matlab_code\legacy_v20\displayDAFAlphaResults_v201.m | .m | 23729 | 2026-06-25T01:54:06.147696+00:00 |
| 1239 | matlab_code\legacy_v20\generate_final_report.m | .m | 20347 | 2026-07-08T05:31:44.821929+00:00 |
| 1240 | matlab_code\legacy_v20\generate_function_judgment_report.m | .m | 55052 | 2026-07-08T05:54:32.556713+00:00 |
| 1241 | matlab_code\legacy_v20\generate_strict_comparison_report.m | .m | 15356 | 2026-07-06T13:43:15.453148+00:00 |
| 1242 | matlab_code\legacy_v20\run_v20_selected_functions.m | .m | 17092 | 2026-07-06T06:07:50.670127+00:00 |
| 1243 | matlab_code\legacy_v20\strict_gui_final.m | .m | 11472 | 2026-07-08T05:25:08.268157+00:00 |
| 1244 | matlab_code\legacy_v20\strict_gui_reproduction_v20.m | .m | 17162 | 2026-07-06T09:22:51.032991+00:00 |
| 1245 | matlab_code\legacy_v20\strict_gui_reproduction_v20_fixed.m | .m | 16491 | 2026-07-06T13:42:09.299916+00:00 |
| 1246 | matlab_code\legacy_v20\ThermalResponseAnalysisSystem_v20.m | .m | 258104 | 2026-07-10T03:13:40.285753+00:00 |
| 1247 | matlab_code\legacy_v20\verify_all_v21.m | .m | 9989 | 2026-07-04T16:01:34.401989+00:00 |
| 1248 | matlab_code\legacy_v20\verify_flutter_v21_final.m | .m | 7603 | 2026-07-03T17:10:07.383913+00:00 |
| 1249 | matlab_code\legacy_v20\verify_flutter_v21_step1.m | .m | 6840 | 2026-07-03T16:57:25.057420+00:00 |
| 1250 | matlab_code\literature_guided_validation_v20\03_code_mapping\module_code_literature_mapping.md | .md | 11981 | 2026-07-10T09:07:51.218034+00:00 |
| 1251 | matlab_code\literature_guided_validation_v20\19_final_report\ThermalResponseAnalysisSystem_v20_文献驱动完整验证报告.md | .md | 13847 | 2026-07-10T09:09:16.356435+00:00 |
| 1252 | matlab_code\material_database_v24.m | .m | 5570 | 2026-07-17T10:17:37.727048+00:00 |
| 1253 | matlab_code\model_to_params.m | .m | 1622 | 2026-06-27T03:47:19.262143+00:00 |
| 1254 | matlab_code\myIif.m | .m | 421 | 2026-07-19T08:42:41.416811+00:00 |
| 1255 | matlab_code\new_boley_callback_v22.m | .m | 9520 | 2026-07-13T16:29:26.773906+00:00 |
| 1256 | matlab_code\new_boley_cb_final.txt | .txt | 3317 | 2026-07-14T09:29:44.994051+00:00 |
| 1257 | matlab_code\new_comp_callback_fixed.txt | .txt | 5566 | 2026-07-14T02:49:19.113265+00:00 |
| 1258 | matlab_code\new_comp_cb_final.txt | .txt | 6128 | 2026-07-14T07:08:27.829133+00:00 |
| 1259 | matlab_code\new_comp_cb_v23.txt | .txt | 2313 | 2026-07-14T12:17:49.035587+00:00 |
| 1260 | matlab_code\new_esc_cb_final.txt | .txt | 9067 | 2026-07-14T06:52:56.969373+00:00 |
| 1261 | matlab_code\new_esc_cb_v23.txt | .txt | 2941 | 2026-07-14T11:51:59.741185+00:00 |
| 1262 | matlab_code\new_escape_callback_fixed.txt | .txt | 6689 | 2026-07-14T02:35:44.131097+00:00 |
| 1263 | matlab_code\new_grav_cb_final.txt | .txt | 5624 | 2026-07-14T06:25:39.508990+00:00 |
| 1264 | matlab_code\new_grav_cb_v23.txt | .txt | 2687 | 2026-07-14T10:07:42.590529+00:00 |
| 1265 | matlab_code\new_hub_callback_fixed.txt | .txt | 3972 | 2026-07-14T02:59:42.564258+00:00 |
| 1266 | matlab_code\new_hub_cb_final.txt | .txt | 4252 | 2026-07-14T07:24:16.815139+00:00 |
| 1267 | matlab_code\new_hub_cb_v23.txt | .txt | 3670 | 2026-07-14T12:11:48.797774+00:00 |
| 1268 | matlab_code\new_mat_callback_v22_final.txt | .txt | 5995 | 2026-07-14T06:09:35.765502+00:00 |
| 1269 | matlab_code\new_mat_cb_v23.txt | .txt | 2978 | 2026-07-14T09:46:39.632293+00:00 |
| 1270 | matlab_code\new_mat_cb_v24.txt | .txt | 6273 | 2026-07-16T07:31:30.258108+00:00 |
| 1271 | matlab_code\new_material_callback_v22.txt | .txt | 6969 | 2026-07-14T01:28:02.603569+00:00 |
| 1272 | matlab_code\new_orbit_callback_v22.txt | .txt | 5937 | 2026-07-14T01:57:12.275759+00:00 |
| 1273 | matlab_code\new_orbit_cb_final.txt | .txt | 5806 | 2026-07-14T06:13:48.802975+00:00 |
| 1274 | matlab_code\new_orbit_cb_v23.txt | .txt | 2695 | 2026-07-14T09:54:39.697144+00:00 |
| 1275 | matlab_code\new_rad_callback_fixed.txt | .txt | 5524 | 2026-07-14T02:40:16.832361+00:00 |
| 1276 | matlab_code\new_rad_cb_final.txt | .txt | 6345 | 2026-07-14T06:56:56.095385+00:00 |
| 1277 | matlab_code\new_rad_cb_v23.txt | .txt | 2153 | 2026-07-14T11:58:54.785189+00:00 |
| 1278 | matlab_code\new_sens_callback_fixed.txt | .txt | 6525 | 2026-07-14T02:29:05.423765+00:00 |
| 1279 | matlab_code\new_sens_cb_final.txt | .txt | 4645 | 2026-07-14T06:46:32.100613+00:00 |
| 1280 | matlab_code\new_sens_cb_v23.txt | .txt | 3007 | 2026-07-14T10:25:17.164393+00:00 |
| 1281 | matlab_code\new_sep_callback_fixed.txt | .txt | 7492 | 2026-07-14T02:20:45.858452+00:00 |
| 1282 | matlab_code\new_sep_cb_final.txt | .txt | 6867 | 2026-07-14T06:40:24.808157+00:00 |
| 1283 | matlab_code\new_sep_cb_v23.txt | .txt | 2844 | 2026-07-14T10:16:38.972593+00:00 |
| 1284 | matlab_code\new_separation_callback.m | .m | 7175 | 2026-07-12T13:49:17.671363+00:00 |
| 1285 | matlab_code\normalize_heat_flux_mode_v26.m | .m | 1369 | 2026-07-25T03:41:52.415982+00:00 |
| 1286 | matlab_code\orbit_presets.m | .m | 4183 | 2026-07-12T05:34:01.666771+00:00 |
| 1287 | matlab_code\orbit_presets_v25.m | .m | 3722 | 2026-07-18T14:30:18.136259+00:00 |
| 1288 | matlab_code\patch_separation_module_v22.m | .m | 3753 | 2026-07-12T11:10:20.988945+00:00 |
| 1289 | matlab_code\performThermalAnalysis_Enhanced.m | .m | 90578 | 2026-07-13T15:15:00.411626+00:00 |
| 1290 | matlab_code\PHASE1_AUDIT_REPORT.md | .md | 4788 | 2026-07-12T04:41:45.723453+00:00 |
| 1291 | matlab_code\plot_material_sci_optimized.m | .m | 2761 | 2026-07-19T11:31:01.089924+00:00 |
| 1292 | matlab_code\quick_hf_test.m | .m | 993 | 2026-07-24T15:38:35.129623+00:00 |
| 1293 | matlab_code\radiation_orbit_model_v21.m | .m | 7770 | 2026-07-11T05:08:37.446632+00:00 |
| 1294 | matlab_code\README_separation_fix_v22.md | .md | 2204 | 2026-07-12T11:10:25.024278+00:00 |
| 1295 | matlab_code\render_boley_screening_v22.m | .m | 14591 | 2026-07-21T05:57:06.535478+00:00 |
| 1296 | matlab_code\render_material_gui_optimized.m | .m | 13778 | 2026-07-19T11:30:43.645582+00:00 |
| 1297 | matlab_code\replace_material_callback.m | .m | 773 | 2026-07-14T01:27:24.072781+00:00 |
| 1298 | matlab_code\result_source_mapping.csv | .csv | 1019 | 2026-07-11T10:49:01.878461+00:00 |
| 1299 | matlab_code\results\boley_analysis\boley_scan_20260722_121255.csv | .csv | 2707 | 2026-07-22T04:12:55.171678+00:00 |
| 1300 | matlab_code\results\boley_analysis\boley_scan_20260725_161918.csv | .csv | 2707 | 2026-07-25T08:19:18.238898+00:00 |
| 1301 | matlab_code\results\boley_analysis\boley_scan_20260726_131848.csv | .csv | 3178 | 2026-07-26T05:18:48.828024+00:00 |
| 1302 | matlab_code\results\boley_analysis\boley_scan_20260726_133224.csv | .csv | 3178 | 2026-07-26T05:32:24.088153+00:00 |
| 1303 | matlab_code\results\boley_analysis\boley_scan_20260726_134022.csv | .csv | 3178 | 2026-07-26T05:40:22.915663+00:00 |
| 1304 | matlab_code\results\boley_analysis\boley_scan_20260726_134600.csv | .csv | 2707 | 2026-07-26T05:46:00.557480+00:00 |
| 1305 | matlab_code\results\boley_analysis\boley_screening_20260722_121255.pdf | .pdf | 72435 | 2026-07-22T04:12:57.890795+00:00 |
| 1306 | matlab_code\results\boley_analysis\boley_screening_20260725_161918.pdf | .pdf | 72435 | 2026-07-25T08:19:21.911422+00:00 |
| 1307 | matlab_code\results\boley_analysis\boley_screening_20260726_131849.pdf | .pdf | 54097 | 2026-07-26T05:18:51.778496+00:00 |
| 1308 | matlab_code\results\boley_analysis\boley_screening_20260726_133224.pdf | .pdf | 54097 | 2026-07-26T05:32:25.433497+00:00 |
| 1309 | matlab_code\results\boley_analysis\boley_screening_20260726_134022.pdf | .pdf | 54097 | 2026-07-26T05:40:24.249250+00:00 |
| 1310 | matlab_code\results\boley_analysis\boley_screening_20260726_134600.pdf | .pdf | 72435 | 2026-07-26T05:46:01.905653+00:00 |
| 1311 | matlab_code\results\boley_optimized\Boley_parameter_analysis.pdf | .pdf | 109479 | 2026-07-19T09:01:30.622719+00:00 |
| 1312 | matlab_code\results\boley_optimized\Boley_parameter_data.csv | .csv | 2751 | 2026-07-19T09:01:29.483717+00:00 |
| 1313 | matlab_code\results\boley_optimized\Boley_parameter_result.mat | .mat | 22559 | 2026-07-19T09:01:29.486718+00:00 |
| 1314 | matlab_code\results\boley_validation_v25\Boley_v25_20260720_155001.csv | .csv | 4062 | 2026-07-20T07:50:01.474145+00:00 |
| 1315 | matlab_code\results\boley_validation_v25\Boley_v25_20260720_155001.mat | .mat | 26209 | 2026-07-20T07:50:01.507145+00:00 |
| 1316 | matlab_code\results\boley_validation_v25\Boley_v25_20260720_155001.pdf | .pdf | 109239 | 2026-07-20T07:50:05.365199+00:00 |
| 1317 | matlab_code\results\escape_before_fix.csv | .csv | 2348 | 2026-07-16T15:17:53.680781+00:00 |
| 1318 | matlab_code\results\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-16T15:17:26.035787+00:00 |
| 1319 | matlab_code\results\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-16T15:17:26.234534+00:00 |
| 1320 | matlab_code\results\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-16T15:17:26.301534+00:00 |
| 1321 | matlab_code\results\escape_before_fix_new_esc_cb_v23.txt | .txt | 2941 | 2026-07-16T15:17:26.368534+00:00 |
| 1322 | matlab_code\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-16T15:17:26.206536+00:00 |
| 1323 | matlab_code\results\Fig_Risk_CDF.pdf | .pdf | 43186 | 2026-07-25T04:56:35.580662+00:00 |
| 1324 | matlab_code\results\Fig_USF_4model.pdf | .pdf | 68736 | 2026-07-25T04:56:24.252347+00:00 |
| 1325 | matlab_code\results\Fig_USF_vs_DAF.pdf | .pdf | 32588 | 2026-07-25T04:56:31.784835+00:00 |
| 1326 | matlab_code\results\innovation_usf_results.csv | .csv | 263 | 2026-07-25T04:56:38.726113+00:00 |
| 1327 | matlab_code\results\material_optimized\Material_property_audit.csv | .csv | 2343 | 2026-07-26T05:46:09.887563+00:00 |
| 1328 | matlab_code\results\material_optimized\Material_property_audit.mat | .mat | 11600 | 2026-07-26T05:46:09.894560+00:00 |
| 1329 | matlab_code\results\material_optimized\Material_property_audit.pdf | .pdf | 14777 | 2026-07-26T05:46:10.597632+00:00 |
| 1330 | matlab_code\results\material_optimized\Material_property_audit_summary.txt | .txt | 2236 | 2026-07-26T05:46:09.896560+00:00 |
| 1331 | matlab_code\results\material_optimized\Material_property_screening_summary.csv | .csv | 690 | 2026-07-26T05:46:09.889567+00:00 |
| 1332 | matlab_code\results\v22_verified\boley\audit_boley_module.md | .md | 3189 | 2026-07-17T06:53:57.468038+00:00 |
| 1333 | matlab_code\results\v22_verified\boley\boley_consistency_check.md | .md | 3812 | 2026-07-17T07:02:36.983291+00:00 |
| 1334 | matlab_code\results\v22_verified\boley\boley_summary.txt | .txt | 1394 | 2026-07-17T10:05:10.923974+00:00 |
| 1335 | matlab_code\results\v22_verified\boley\CHANGELOG_boley.md | .md | 1951 | 2026-07-17T07:03:23.018098+00:00 |
| 1336 | matlab_code\results\v22_verified\boley\csv\boley_results.csv | .csv | 1853 | 2026-07-17T10:05:10.917473+00:00 |
| 1337 | matlab_code\results\v22_verified\boley\figures\boley_B_vs_risetime.pdf | .pdf | 17423 | 2026-07-19T04:10:15.918337+00:00 |
| 1338 | matlab_code\results\v22_verified\boley\figures\boley_DAF_vs_alpha.pdf | .pdf | 10775 | 2026-07-19T04:10:23.399279+00:00 |
| 1339 | matlab_code\results\v22_verified\boley\figures\boley_DAF_vs_risetime.pdf | .pdf | 22399 | 2026-07-19T04:10:18.320031+00:00 |
| 1340 | matlab_code\results\v22_verified\boley\figures\boley_tau_vs_risetime.pdf | .pdf | 15969 | 2026-07-19T04:10:20.931205+00:00 |
| 1341 | matlab_code\results\v22_verified\boley\mat\boley_results.mat | .mat | 6643 | 2026-07-17T10:05:10.921471+00:00 |
| 1342 | matlab_code\results\v22_verified\gravity\csv\gravity_results.csv | .csv | 1457 | 2026-07-17T10:41:11.376285+00:00 |
| 1343 | matlab_code\results\v22_verified\gravity\gravity_summary.txt | .txt | 757 | 2026-07-17T10:41:11.386307+00:00 |
| 1344 | matlab_code\results\v22_verified\gravity\mat\gravity_results.mat | .mat | 2899 | 2026-07-17T10:41:11.384301+00:00 |
| 1345 | matlab_code\results\v22_verified\material\audit_material_module.md | .md | 1317 | 2026-07-17T07:06:13.588026+00:00 |
| 1346 | matlab_code\results\v22_verified\material\CHANGELOG_material.md | .md | 1770 | 2026-07-17T07:11:29.140811+00:00 |
| 1347 | matlab_code\results\v22_verified\material\csv\material_properties.csv | .csv | 619 | 2026-07-17T10:18:20.404741+00:00 |
| 1348 | matlab_code\results\v22_verified\material\figures\material_derived_indicators.pdf | .pdf | 20478 | 2026-07-19T04:25:18.837240+00:00 |
| 1349 | matlab_code\results\v22_verified\material\figures\material_properties_T_dependent.pdf | .pdf | 14029 | 2026-07-19T04:25:14.488091+00:00 |
| 1350 | matlab_code\results\v22_verified\material\mat\material_property_curves.mat | .mat | 5050 | 2026-07-17T10:18:20.411745+00:00 |
| 1351 | matlab_code\results\v22_verified\material\material_summary.txt | .txt | 1148 | 2026-07-17T10:18:20.415745+00:00 |
| 1352 | matlab_code\results\v22_verified\orbit\csv\orbit_results.csv | .csv | 763 | 2026-07-17T10:33:34.421621+00:00 |
| 1353 | matlab_code\results\v22_verified\orbit\mat\orbit_results.mat | .mat | 7045 | 2026-07-17T10:33:34.439674+00:00 |
| 1354 | matlab_code\results\v22_verified\orbit\orbit_summary.txt | .txt | 1123 | 2026-07-17T10:33:34.444689+00:00 |
| 1355 | matlab_code\results\v22_verified\sensitivity\csv\sensitivity_results.csv | .csv | 1131 | 2026-07-17T11:19:29.680985+00:00 |
| 1356 | matlab_code\results\v22_verified\sensitivity\mat\sensitivity_results.mat | .mat | 3100 | 2026-07-17T11:19:29.689579+00:00 |
| 1357 | matlab_code\results\v22_verified\sensitivity\sensitivity_summary.txt | .txt | 863 | 2026-07-17T11:19:29.692588+00:00 |
| 1358 | matlab_code\results\v22_verified\separation\csv\separation_results.csv | .csv | 512 | 2026-07-17T10:57:42.848825+00:00 |
| 1359 | matlab_code\results\v22_verified\separation\mat\separation_results.mat | .mat | 132162 | 2026-07-17T10:57:42.860842+00:00 |
| 1360 | matlab_code\results\v22_verified\separation\separation_summary.txt | .txt | 853 | 2026-07-17T10:57:42.863842+00:00 |
| 1361 | matlab_code\results_v25\Fig_Risk_CDF.pdf | .pdf | 43186 | 2026-07-25T09:34:09.232215+00:00 |
| 1362 | matlab_code\results_v25\Fig_USF_4model.pdf | .pdf | 68736 | 2026-07-25T09:33:58.383106+00:00 |
| 1363 | matlab_code\results_v25\Fig_USF_vs_DAF.pdf | .pdf | 32588 | 2026-07-25T09:34:05.636280+00:00 |
| 1364 | matlab_code\results_v25\innovation_usf_results.csv | .csv | 263 | 2026-07-25T09:34:12.033412+00:00 |
| 1365 | matlab_code\run_escape_parameter_sweep_v24.m | .m | 7409 | 2026-07-19T14:45:55.929452+00:00 |
| 1366 | matlab_code\run_phase2_tests.m | .m | 3882 | 2026-07-12T04:55:51.470559+00:00 |
| 1367 | matlab_code\run_phase3_tests.m | .m | 4274 | 2026-07-12T05:09:23.662004+00:00 |
| 1368 | matlab_code\run_phase4_tests.m | .m | 2876 | 2026-07-12T05:38:33.741275+00:00 |
| 1369 | matlab_code\run_phase5_tests.m | .m | 6275 | 2026-07-12T05:40:41.008424+00:00 |
| 1370 | matlab_code\run_phase6_final.m | .m | 6465 | 2026-07-12T05:48:01.124115+00:00 |
| 1371 | matlab_code\run_phase7_final_v22.m | .m | 4691 | 2026-07-13T05:44:37.634976+00:00 |
| 1372 | matlab_code\run_tiv_case_v22.m | .m | 4981 | 2026-07-13T03:59:48.885997+00:00 |
| 1373 | matlab_code\run_TIV_v21_verified.m | .m | 2501 | 2026-07-12T04:45:19.497701+00:00 |
| 1374 | matlab_code\separationMetricsCallback_v22.m | .m | 8804 | 2026-07-12T11:10:25.037500+00:00 |
| 1375 | matlab_code\solve_prestressed_modal.m | .m | 3731 | 2026-07-19T12:28:56.334283+00:00 |
| 1376 | matlab_code\solve_structural_modes.m | .m | 6478 | 2026-07-11T04:51:30.967135+00:00 |
| 1377 | matlab_code\solve_thermal_transient_v21.m | .m | 13212 | 2026-07-11T05:07:54.858288+00:00 |
| 1378 | matlab_code\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T06:54:31.440338+00:00 |
| 1379 | matlab_code\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-17T10:05:51.909996+00:00 |
| 1380 | matlab_code\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T05:58:22.822496+00:00 |
| 1381 | matlab_code\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T05:58:02.495249+00:00 |
| 1382 | matlab_code\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T04:32:42.340940+00:00 |
| 1383 | matlab_code\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 1384 | matlab_code\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T04:33:59.450503+00:00 |
| 1385 | matlab_code\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T05:35:11.010686+00:00 |
| 1386 | matlab_code\src\escape\classify_amplitude_regime_v24.m | .m | 8763 | 2026-07-19T14:45:40.849437+00:00 |
| 1387 | matlab_code\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-17T14:18:59.457606+00:00 |
| 1388 | matlab_code\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-16T15:27:24.702924+00:00 |
| 1389 | matlab_code\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-16T15:26:07.578729+00:00 |
| 1390 | matlab_code\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-16T15:26:34.654353+00:00 |
| 1391 | matlab_code\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-16T15:46:34.426750+00:00 |
| 1392 | matlab_code\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-16T15:22:48.508171+00:00 |
| 1393 | matlab_code\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-16T15:21:39.374873+00:00 |
| 1394 | matlab_code\src\escape\run_escape_parameter_sweep_v24.m | .m | 7409 | 2026-07-19T14:45:55.929452+00:00 |
| 1395 | matlab_code\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-16T15:33:18.704447+00:00 |
| 1396 | matlab_code\src\gravity\compute_gravity_correction_v24.m | .m | 11940 | 2026-07-19T12:37:52.243575+00:00 |
| 1397 | matlab_code\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T04:59:27.852298+00:00 |
| 1398 | matlab_code\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T04:58:21.741774+00:00 |
| 1399 | matlab_code\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-17T07:08:54.140479+00:00 |
| 1400 | matlab_code\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-17T07:11:12.387102+00:00 |
| 1401 | matlab_code\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-17T10:31:39.055921+00:00 |
| 1402 | matlab_code\stable_solve_v22.m | .m | 1896 | 2026-07-13T03:58:54.346951+00:00 |
| 1403 | matlab_code\surface_optical_database_v22.m | .m | 4252 | 2026-07-13T04:29:46.541081+00:00 |
| 1404 | matlab_code\test_01_modal_no_tip.m | .m | 1832 | 2026-07-12T04:55:25.942088+00:00 |
| 1405 | matlab_code\test_03_modal_mesh_convergence.m | .m | 1649 | 2026-07-12T04:51:55.031741+00:00 |
| 1406 | matlab_code\test_04_boley_limits.m | .m | 3083 | 2026-07-12T04:54:31.708043+00:00 |
| 1407 | matlab_code\test_boley_definition.m | .m | 3878 | 2026-07-11T04:42:59.967469+00:00 |
| 1408 | matlab_code\test_boley_gui_integration.m | .m | 6080 | 2026-07-19T09:36:06.865084+00:00 |
| 1409 | matlab_code\test_boley_v22_phase2.m | .m | 8836 | 2026-07-19T09:30:45.939648+00:00 |
| 1410 | matlab_code\test_compute_separation_metrics.m | .m | 2656 | 2026-07-12T11:10:21.018805+00:00 |
| 1411 | matlab_code\test_core_model.m | .m | 1255 | 2026-07-25T12:17:04.226485+00:00 |
| 1412 | matlab_code\test_damping_gravity.m | .m | 2826 | 2026-07-11T04:54:00.555577+00:00 |
| 1413 | matlab_code\test_escape_callback.m | .m | 2585 | 2026-07-11T15:57:40.439529+00:00 |
| 1414 | matlab_code\test_gravity_fem_check.m | .m | 1634 | 2026-07-19T12:32:45.298115+00:00 |
| 1415 | matlab_code\test_gravity_regression.m | .m | 3555 | 2026-07-19T12:11:00.167946+00:00 |
| 1416 | matlab_code\test_gui_boley_complete.m | .m | 1244 | 2026-07-20T08:42:29.908808+00:00 |
| 1417 | matlab_code\test_hub_beam_limits.m | .m | 4277 | 2026-07-11T05:01:56.817941+00:00 |
| 1418 | matlab_code\test_laminate_ABD.m | .m | 4083 | 2026-07-11T05:05:02.222438+00:00 |
| 1419 | matlab_code\test_material_regression.m | .m | 3852 | 2026-07-19T11:28:58.871231+00:00 |
| 1420 | matlab_code\test_modal_frequency.m | .m | 3189 | 2026-07-11T04:39:23.441915+00:00 |
| 1421 | matlab_code\test_phase2_v22.m | .m | 4428 | 2026-07-13T04:13:05.111988+00:00 |
| 1422 | matlab_code\test_results.md | .md | 2321 | 2026-07-11T10:47:18.675504+00:00 |
| 1423 | matlab_code\test_separation_v22.m | .m | 4463 | 2026-07-12T13:51:22.106667+00:00 |
| 1424 | matlab_code\test_thermal_radiation_v21.m | .m | 4019 | 2026-07-11T05:09:49.836187+00:00 |
| 1425 | matlab_code\test_v21_integration.m | .m | 4624 | 2026-07-11T05:13:33.649641+00:00 |
| 1426 | matlab_code\test_v22_advanced.m | .m | 8733 | 2026-07-19T06:23:55.047773+00:00 |
| 1427 | matlab_code\test_v22_functions.m | .m | 13969 | 2026-07-19T06:23:01.442068+00:00 |
| 1428 | matlab_code\tests\run_boley_verification_v24.m | .m | 8121 | 2026-07-17T10:04:27.327292+00:00 |
| 1429 | matlab_code\tests\run_gravity_verification_v24.m | .m | 3964 | 2026-07-17T10:40:17.948715+00:00 |
| 1430 | matlab_code\tests\run_material_verification_v24.m | .m | 9601 | 2026-07-17T10:09:42.608254+00:00 |
| 1431 | matlab_code\tests\run_orbit_verification_v24.m | .m | 5030 | 2026-07-17T10:33:08.098889+00:00 |
| 1432 | matlab_code\tests\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-17T11:19:07.867361+00:00 |
| 1433 | matlab_code\tests\run_separation_verification_v24.m | .m | 3938 | 2026-07-17T10:56:57.220648+00:00 |
| 1434 | matlab_code\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T04:38:05.336416+00:00 |
| 1435 | matlab_code\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-16T15:47:24.622467+00:00 |
| 1436 | matlab_code\tests\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-17T16:18:46.437097+00:00 |
| 1437 | matlab_code\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-16T15:47:59.831314+00:00 |
| 1438 | matlab_code\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T05:00:07.618275+00:00 |
| 1439 | matlab_code\tests\verify_four_modules_v24.m | .m | 3005 | 2026-07-17T14:22:50.207050+00:00 |
| 1440 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\composite_material_database_v25.m | .m | 10326 | 2026-07-18T14:30:18.218332+00:00 |
| 1441 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_boley_scan_v25.m | .m | 4366 | 2026-07-18T14:30:18.202326+00:00 |
| 1442 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_boley_sensitivity_v25.m | .m | 4124 | 2026-07-18T14:30:18.195326+00:00 |
| 1443 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_composite_clt_v25.m | .m | 4587 | 2026-07-18T14:30:18.232839+00:00 |
| 1444 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_eclipse_circular_v25.m | .m | 995 | 2026-07-18T14:30:18.409903+00:00 |
| 1445 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_escape_analysis_v25.m | .m | 269 | 2026-07-18T14:30:18.254484+00:00 |
| 1446 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_gravity_correction_v25.m | .m | 5819 | 2026-07-18T14:30:18.172326+00:00 |
| 1447 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_growth_event_analysis_v25.m | .m | 18785 | 2026-07-18T14:30:18.247483+00:00 |
| 1448 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_heat_flux_profile.m | .m | 108 | 2026-07-18T14:30:18.151326+00:00 |
| 1449 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_heat_flux_profile_v25.m | .m | 5640 | 2026-07-18T14:30:18.158325+00:00 |
| 1450 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_hub_beam_v25.m | .m | 4851 | 2026-07-18T14:30:18.240484+00:00 |
| 1451 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_linear_stability_v25.m | .m | 2496 | 2026-07-18T14:30:18.429903+00:00 |
| 1452 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_material_analysis_v25.m | .m | 10574 | 2026-07-18T14:30:18.121188+00:00 |
| 1453 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_multi_radiation_v25.m | .m | 3364 | 2026-07-18T14:30:18.165325+00:00 |
| 1454 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_orbit_comparison_v25.m | .m | 6135 | 2026-07-18T14:30:18.144326+00:00 |
| 1455 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_separation_comparison_v25.m | .m | 5109 | 2026-07-18T14:30:18.187325+00:00 |
| 1456 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_separation_metrics.m | .m | 292 | 2026-07-18T14:30:18.180326+00:00 |
| 1457 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\compute_separation_metrics_v25.m | .m | 14188 | 2026-07-18T14:30:18.303903+00:00 |
| 1458 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\docs\CHANGELOG_v25.md | .md | 1822 | 2026-07-18T14:30:18.649423+00:00 |
| 1459 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\docs\DELIVERY_MANIFEST_v25.md | .md | 1093 | 2026-07-18T14:30:18.657423+00:00 |
| 1460 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\docs\MATLAB_VALIDATION_REQUIRED.md | .md | 3834 | 2026-07-18T14:30:18.645423+00:00 |
| 1461 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\docs\OPTIMIZATION_REPORT_v25.md | .md | 11887 | 2026-07-18T14:30:18.640423+00:00 |
| 1462 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\docs\浼樺寲鏂规涓庣粨鏋淿v25.md | .md | 9161 | 2026-07-18T14:30:18.653423+00:00 |
| 1463 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\evaluate_boley.m | .m | 363 | 2026-07-18T14:30:18.098871+00:00 |
| 1464 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\evaluate_boley_v25.m | .m | 7130 | 2026-07-18T14:30:18.106717+00:00 |
| 1465 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\export_sci_figure_v25.m | .m | 707 | 2026-07-18T14:30:18.324903+00:00 |
| 1466 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\laminate_CLT_v25.m | .m | 5469 | 2026-07-18T14:30:18.225839+00:00 |
| 1467 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | .m | 9565 | 2026-07-18T14:30:19.468560+00:00 |
| 1468 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix.csv | .csv | 2348 | 2026-07-18T14:30:18.804421+00:00 |
| 1469 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-18T14:30:18.812422+00:00 |
| 1470 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-18T14:30:18.820424+00:00 |
| 1471 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-18T14:30:18.827422+00:00 |
| 1472 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_new_esc_cb_v23.txt | .txt | 2941 | 2026-07-18T14:30:18.834423+00:00 |
| 1473 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-18T14:30:18.842422+00:00 |
| 1474 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\audit_boley_module.md | .md | 3189 | 2026-07-18T14:30:18.853423+00:00 |
| 1475 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\boley_consistency_check.md | .md | 3812 | 2026-07-18T14:30:18.858423+00:00 |
| 1476 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\boley_summary.txt | .txt | 1394 | 2026-07-18T14:30:18.864427+00:00 |
| 1477 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\CHANGELOG_boley.md | .md | 1951 | 2026-07-18T14:30:18.869428+00:00 |
| 1478 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\csv\boley_results.csv | .csv | 1853 | 2026-07-18T14:30:18.880026+00:00 |
| 1479 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_B_vs_risetime.pdf | .pdf | 17423 | 2026-07-18T14:30:18.889921+00:00 |
| 1480 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_DAF_vs_alpha.pdf | .pdf | 10775 | 2026-07-18T14:30:18.992173+00:00 |
| 1481 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_DAF_vs_risetime.pdf | .pdf | 22399 | 2026-07-18T14:30:19.017382+00:00 |
| 1482 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_tau_vs_risetime.pdf | .pdf | 15969 | 2026-07-18T14:30:19.041896+00:00 |
| 1483 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\mat\boley_results.mat | .mat | 6643 | 2026-07-18T14:30:19.083707+00:00 |
| 1484 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\gravity\csv\gravity_results.csv | .csv | 1457 | 2026-07-18T14:30:19.108522+00:00 |
| 1485 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\gravity\gravity_summary.txt | .txt | 757 | 2026-07-18T14:30:19.097712+00:00 |
| 1486 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\gravity\mat\gravity_results.mat | .mat | 2899 | 2026-07-18T14:30:19.125610+00:00 |
| 1487 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\audit_material_module.md | .md | 1317 | 2026-07-18T14:30:19.136610+00:00 |
| 1488 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\CHANGELOG_material.md | .md | 1770 | 2026-07-18T14:30:19.142611+00:00 |
| 1489 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\csv\material_properties.csv | .csv | 619 | 2026-07-18T14:30:19.158610+00:00 |
| 1490 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\figures\material_derived_indicators.pdf | .pdf | 20478 | 2026-07-18T14:30:19.168611+00:00 |
| 1491 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\figures\material_properties_T_dependent.pdf | .pdf | 14029 | 2026-07-18T14:30:19.198610+00:00 |
| 1492 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\mat\material_property_curves.mat | .mat | 5050 | 2026-07-18T14:30:19.240795+00:00 |
| 1493 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\material_summary.txt | .txt | 1148 | 2026-07-18T14:30:19.149610+00:00 |
| 1494 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\orbit\csv\orbit_results.csv | .csv | 763 | 2026-07-18T14:30:19.260947+00:00 |
| 1495 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\orbit\mat\orbit_results.mat | .mat | 7045 | 2026-07-18T14:30:19.277947+00:00 |
| 1496 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\orbit\orbit_summary.txt | .txt | 1123 | 2026-07-18T14:30:19.251310+00:00 |
| 1497 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\sensitivity\csv\sensitivity_results.csv | .csv | 1131 | 2026-07-18T14:30:19.297947+00:00 |
| 1498 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\sensitivity\mat\sensitivity_results.mat | .mat | 3100 | 2026-07-18T14:30:19.313946+00:00 |
| 1499 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\sensitivity\sensitivity_summary.txt | .txt | 863 | 2026-07-18T14:30:19.288947+00:00 |
| 1500 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\separation\csv\separation_results.csv | .csv | 512 | 2026-07-18T14:30:19.335950+00:00 |
| 1501 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\separation\mat\separation_results.mat | .mat | 132162 | 2026-07-18T14:30:19.357413+00:00 |
| 1502 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\separation\separation_summary.txt | .txt | 853 | 2026-07-18T14:30:19.324947+00:00 |
| 1503 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | .m | 2076 | 2026-07-18T14:30:18.786423+00:00 |
| 1504 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | .m | 8372 | 2026-07-18T14:30:18.778423+00:00 |
| 1505 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | .m | 11810 | 2026-07-18T14:30:18.756423+00:00 |
| 1506 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | .m | 4602 | 2026-07-18T14:30:18.770422+00:00 |
| 1507 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | .m | 4183 | 2026-07-18T14:30:18.763423+00:00 |
| 1508 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | .m | 87865 | 2026-07-18T14:30:18.794423+00:00 |
| 1509 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | .m | 6478 | 2026-07-18T14:30:18.748423+00:00 |
| 1510 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | .m | 219459 | 2026-07-18T14:30:18.732423+00:00 |
| 1511 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22_reviewed.m | .m | 219459 | 2026-07-18T14:30:18.740422+00:00 |
| 1512 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_boley_verification_v24.m | .m | 8121 | 2026-07-18T14:30:19.369471+00:00 |
| 1513 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_gravity_verification_v24.m | .m | 3964 | 2026-07-18T14:30:19.377470+00:00 |
| 1514 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_material_verification_v24.m | .m | 9601 | 2026-07-18T14:30:19.385471+00:00 |
| 1515 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_orbit_verification_v24.m | .m | 5030 | 2026-07-18T14:30:19.393471+00:00 |
| 1516 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-18T14:30:19.402470+00:00 |
| 1517 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\run_separation_verification_v24.m | .m | 3938 | 2026-07-18T14:30:19.409472+00:00 |
| 1518 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_CLT_core_v24.m | .m | 5956 | 2026-07-18T14:30:19.417472+00:00 |
| 1519 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-18T14:30:19.426471+00:00 |
| 1520 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-18T14:30:19.434471+00:00 |
| 1521 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_growth_rate_v24.m | .m | 5585 | 2026-07-18T14:30:19.442472+00:00 |
| 1522 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-18T14:30:19.450477+00:00 |
| 1523 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\legacy\tests_v24\verify_four_modules_v24.m | .m | 3005 | 2026-07-18T14:30:19.457477+00:00 |
| 1524 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\material_database.m | .m | 729 | 2026-07-18T14:30:18.113725+00:00 |
| 1525 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\material_database_v25.m | .m | 4177 | 2026-07-18T14:30:18.416903+00:00 |
| 1526 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\orbit_presets.m | .m | 117 | 2026-07-18T14:30:18.128344+00:00 |
| 1527 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\orbit_presets_v25.m | .m | 3722 | 2026-07-18T14:30:18.136259+00:00 |
| 1528 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\performThermalAnalysis_Enhanced.m | .m | 186 | 2026-07-18T14:30:18.072647+00:00 |
| 1529 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\performThermalAnalysis_Enhanced_v25.m | .m | 84357 | 2026-07-18T14:30:18.268483+00:00 |
| 1530 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_boley_sci_v25.m | .m | 9301 | 2026-07-18T14:30:18.210332+00:00 |
| 1531 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_composite_sci_v25.m | .m | 2687 | 2026-07-18T14:30:18.374903+00:00 |
| 1532 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_gravity_sci_v25.m | .m | 2678 | 2026-07-18T14:30:18.345903+00:00 |
| 1533 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_growth_event_sci_v25.m | .m | 2894 | 2026-07-18T14:30:18.388903+00:00 |
| 1534 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_hub_beam_sci_v25.m | .m | 3447 | 2026-07-18T14:30:18.381902+00:00 |
| 1535 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_material_sci_v25.m | .m | 3651 | 2026-07-18T14:30:18.310903+00:00 |
| 1536 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_orbit_sci_v25.m | .m | 3010 | 2026-07-18T14:30:18.338903+00:00 |
| 1537 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_radiation_sci_v25.m | .m | 2268 | 2026-07-18T14:30:18.367903+00:00 |
| 1538 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_sensitivity_sci_v25.m | .m | 1995 | 2026-07-18T14:30:18.360903+00:00 |
| 1539 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\plot_separation_sci_v25.m | .m | 2477 | 2026-07-18T14:30:18.353903+00:00 |
| 1540 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\README_v25.md | .md | 2056 | 2026-07-18T14:30:18.420904+00:00 |
| 1541 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\results_v25\circular_eclipse_audit.csv | .csv | 355 | 2026-07-18T14:30:18.698422+00:00 |
| 1542 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\results_v25\static_baseline_audit.csv | .csv | 576 | 2026-07-18T14:30:18.689423+00:00 |
| 1543 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\results_v25\STATIC_CODE_AUDIT.md | .md | 368 | 2026-07-18T14:30:18.707423+00:00 |
| 1544 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\results_v25\STATIC_NUMERICAL_AUDIT.md | .md | 1445 | 2026-07-18T14:30:18.702422+00:00 |
| 1545 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\run_growth_parameter_sweep_v25.m | .m | 7490 | 2026-07-18T14:30:18.261484+00:00 |
| 1546 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\run_v25.m | .m | 750 | 2026-07-18T14:30:18.402902+00:00 |
| 1547 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\run_v25_analysis_suite.m | .m | 2806 | 2026-07-18T14:30:18.395902+00:00 |
| 1548 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\SHA256SUMS.txt | .txt | 17955 | 2026-07-18T14:30:18.435901+00:00 |
| 1549 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\solve_structural_modes.m | .m | 222 | 2026-07-18T14:30:18.083649+00:00 |
| 1550 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\solve_structural_modes_v25.m | .m | 5156 | 2026-07-18T14:30:18.091648+00:00 |
| 1551 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-18T14:30:18.448905+00:00 |
| 1552 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-18T14:30:18.455904+00:00 |
| 1553 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\common\parse_numeric_vector3.m | .m | 3066 | 2026-07-18T14:30:18.466984+00:00 |
| 1554 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\common\unified_result_structure.m | .m | 6649 | 2026-07-18T14:30:18.473485+00:00 |
| 1555 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-18T14:30:18.483489+00:00 |
| 1556 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-18T14:30:18.491560+00:00 |
| 1557 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-18T14:30:18.498561+00:00 |
| 1558 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-18T14:30:18.515417+00:00 |
| 1559 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-18T14:30:18.523924+00:00 |
| 1560 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-18T14:30:18.530923+00:00 |
| 1561 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-18T14:30:18.537925+00:00 |
| 1562 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-18T14:30:18.544976+00:00 |
| 1563 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-18T14:30:18.551855+00:00 |
| 1564 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-18T14:30:18.559412+00:00 |
| 1565 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-18T14:30:18.565412+00:00 |
| 1566 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\run_escape_parameter_sweep_v24.m | .m | 7478 | 2026-07-18T14:30:18.572411+00:00 |
| 1567 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-18T14:30:18.579412+00:00 |
| 1568 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\gravity\compute_gravity_correction_v24.m | .m | 7271 | 2026-07-18T14:30:18.589422+00:00 |
| 1569 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-18T14:30:18.598423+00:00 |
| 1570 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-18T14:30:18.606421+00:00 |
| 1571 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-18T14:30:18.616422+00:00 |
| 1572 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-18T14:30:18.623421+00:00 |
| 1573 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-18T14:30:18.634423+00:00 |
| 1574 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\style_sci_axes_v25.m | .m | 533 | 2026-07-18T14:30:18.317903+00:00 |
| 1575 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tests_v25\run_all_tests_v25.m | .m | 179 | 2026-07-18T14:30:18.680422+00:00 |
| 1576 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tests_v25\run_static_core_tests_v25.m | .m | 2414 | 2026-07-18T14:30:18.667423+00:00 |
| 1577 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tests_v25\run_transient_validation_v25.m | .m | 782 | 2026-07-18T14:30:18.673421+00:00 |
| 1578 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25.m | .m | 221367 | 2026-07-18T14:30:18.277395+00:00 |
| 1579 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tiv_default_params_v25.m | .m | 958 | 2026-07-18T14:30:18.297904+00:00 |
| 1580 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tiv_model_manifest_v25.m | .m | 721 | 2026-07-18T14:30:18.290903+00:00 |
| 1581 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\tiv_startup_v25.m | .m | 1273 | 2026-07-18T14:30:18.283903+00:00 |
| 1582 | matlab_code\ThermalResponseAnalysisSystem_Project\backup_before_v25_1_repair\TIV_Optimized_v25\write_result_table_v25.m | .m | 608 | 2026-07-18T14:30:18.331902+00:00 |
| 1583 | matlab_code\ThermalResponseAnalysisSystem_Project\performThermalAnalysis_Enhanced.m | .m | 90578 | 2026-07-13T15:15:00.411626+00:00 |
| 1584 | matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix.csv | .csv | 2348 | 2026-07-16T15:17:53.680781+00:00 |
| 1585 | matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-16T15:17:26.035787+00:00 |
| 1586 | matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-16T15:17:26.234534+00:00 |
| 1587 | matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-16T15:17:26.301534+00:00 |
| 1588 | matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_new_esc_cb_v23.txt | .txt | 2941 | 2026-07-16T15:17:26.368534+00:00 |
| 1589 | matlab_code\ThermalResponseAnalysisSystem_Project\results\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-16T15:17:26.206536+00:00 |
| 1590 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\audit_boley_module.md | .md | 3189 | 2026-07-17T06:53:57.468038+00:00 |
| 1591 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\boley_consistency_check.md | .md | 3812 | 2026-07-17T07:02:36.983291+00:00 |
| 1592 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\boley_summary.txt | .txt | 1394 | 2026-07-17T10:05:10.923974+00:00 |
| 1593 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\CHANGELOG_boley.md | .md | 1951 | 2026-07-17T07:03:23.018098+00:00 |
| 1594 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\csv\boley_results.csv | .csv | 1853 | 2026-07-17T10:05:10.917473+00:00 |
| 1595 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\figures\boley_B_vs_risetime.pdf | .pdf | 17423 | 2026-07-18T06:27:20.833438+00:00 |
| 1596 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\figures\boley_DAF_vs_alpha.pdf | .pdf | 10775 | 2026-07-18T06:27:38.822344+00:00 |
| 1597 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\figures\boley_DAF_vs_risetime.pdf | .pdf | 22399 | 2026-07-18T06:27:33.696911+00:00 |
| 1598 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\figures\boley_tau_vs_risetime.pdf | .pdf | 15969 | 2026-07-18T06:27:36.319990+00:00 |
| 1599 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\boley\mat\boley_results.mat | .mat | 6643 | 2026-07-17T10:05:10.921471+00:00 |
| 1600 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\gravity\csv\gravity_results.csv | .csv | 1457 | 2026-07-17T10:41:11.376285+00:00 |
| 1601 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\gravity\gravity_summary.txt | .txt | 757 | 2026-07-17T10:41:11.386307+00:00 |
| 1602 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\gravity\mat\gravity_results.mat | .mat | 2899 | 2026-07-17T10:41:11.384301+00:00 |
| 1603 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\audit_material_module.md | .md | 1317 | 2026-07-17T07:06:13.588026+00:00 |
| 1604 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\CHANGELOG_material.md | .md | 1770 | 2026-07-17T07:11:29.140811+00:00 |
| 1605 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\csv\material_properties.csv | .csv | 619 | 2026-07-17T10:18:20.404741+00:00 |
| 1606 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\figures\material_derived_indicators.pdf | .pdf | 20478 | 2026-07-18T06:27:33.518200+00:00 |
| 1607 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\figures\material_properties_T_dependent.pdf | .pdf | 14029 | 2026-07-18T06:27:29.346994+00:00 |
| 1608 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\mat\material_property_curves.mat | .mat | 5050 | 2026-07-17T10:18:20.411745+00:00 |
| 1609 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\material\material_summary.txt | .txt | 1148 | 2026-07-17T10:18:20.415745+00:00 |
| 1610 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\orbit\csv\orbit_results.csv | .csv | 763 | 2026-07-17T10:33:34.421621+00:00 |
| 1611 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\orbit\mat\orbit_results.mat | .mat | 7045 | 2026-07-17T10:33:34.439674+00:00 |
| 1612 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\orbit\orbit_summary.txt | .txt | 1123 | 2026-07-17T10:33:34.444689+00:00 |
| 1613 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\sensitivity\csv\sensitivity_results.csv | .csv | 1131 | 2026-07-17T11:19:29.680985+00:00 |
| 1614 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\sensitivity\mat\sensitivity_results.mat | .mat | 3100 | 2026-07-17T11:19:29.689579+00:00 |
| 1615 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\sensitivity\sensitivity_summary.txt | .txt | 863 | 2026-07-17T11:19:29.692588+00:00 |
| 1616 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\separation\csv\separation_results.csv | .csv | 512 | 2026-07-17T10:57:42.848825+00:00 |
| 1617 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\separation\mat\separation_results.mat | .mat | 132162 | 2026-07-17T10:57:42.860842+00:00 |
| 1618 | matlab_code\ThermalResponseAnalysisSystem_Project\results\v22_verified\separation\separation_summary.txt | .txt | 853 | 2026-07-17T10:57:42.863842+00:00 |
| 1619 | matlab_code\ThermalResponseAnalysisSystem_Project\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T06:54:31.440338+00:00 |
| 1620 | matlab_code\ThermalResponseAnalysisSystem_Project\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-17T10:05:51.909996+00:00 |
| 1621 | matlab_code\ThermalResponseAnalysisSystem_Project\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T05:58:22.822496+00:00 |
| 1622 | matlab_code\ThermalResponseAnalysisSystem_Project\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T05:58:02.495249+00:00 |
| 1623 | matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T04:32:42.340940+00:00 |
| 1624 | matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 1625 | matlab_code\ThermalResponseAnalysisSystem_Project\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T04:33:59.450503+00:00 |
| 1626 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T05:35:11.010686+00:00 |
| 1627 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-16T15:23:22.202682+00:00 |
| 1628 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-17T14:18:59.457606+00:00 |
| 1629 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-16T15:27:24.702924+00:00 |
| 1630 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-16T15:26:07.578729+00:00 |
| 1631 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-16T15:26:34.654353+00:00 |
| 1632 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-16T15:46:34.426750+00:00 |
| 1633 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-16T15:22:48.508171+00:00 |
| 1634 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-16T15:21:39.374873+00:00 |
| 1635 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\run_escape_parameter_sweep_v24.m | .m | 7478 | 2026-07-17T16:23:19.935390+00:00 |
| 1636 | matlab_code\ThermalResponseAnalysisSystem_Project\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-16T15:33:18.704447+00:00 |
| 1637 | matlab_code\ThermalResponseAnalysisSystem_Project\src\gravity\compute_gravity_correction_v24.m | .m | 7271 | 2026-07-17T10:40:53.712404+00:00 |
| 1638 | matlab_code\ThermalResponseAnalysisSystem_Project\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T04:59:27.852298+00:00 |
| 1639 | matlab_code\ThermalResponseAnalysisSystem_Project\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T04:58:21.741774+00:00 |
| 1640 | matlab_code\ThermalResponseAnalysisSystem_Project\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-17T07:08:54.140479+00:00 |
| 1641 | matlab_code\ThermalResponseAnalysisSystem_Project\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-17T07:11:12.387102+00:00 |
| 1642 | matlab_code\ThermalResponseAnalysisSystem_Project\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-17T10:31:39.055921+00:00 |
| 1643 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_boley_verification_v24.m | .m | 8121 | 2026-07-17T10:04:27.327292+00:00 |
| 1644 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_gravity_verification_v24.m | .m | 3964 | 2026-07-17T10:40:17.948715+00:00 |
| 1645 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_material_verification_v24.m | .m | 9601 | 2026-07-17T10:09:42.608254+00:00 |
| 1646 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_orbit_verification_v24.m | .m | 5030 | 2026-07-17T10:33:08.098889+00:00 |
| 1647 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-17T11:19:07.867361+00:00 |
| 1648 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\run_separation_verification_v24.m | .m | 3938 | 2026-07-17T10:56:57.220648+00:00 |
| 1649 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T04:38:05.336416+00:00 |
| 1650 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-16T15:47:24.622467+00:00 |
| 1651 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-17T16:18:46.437097+00:00 |
| 1652 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-16T15:47:59.831314+00:00 |
| 1653 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T05:00:07.618275+00:00 |
| 1654 | matlab_code\ThermalResponseAnalysisSystem_Project\tests\verify_four_modules_v24.m | .m | 3005 | 2026-07-17T14:22:50.207050+00:00 |
| 1655 | matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22.m | .m | 219459 | 2026-07-18T06:27:04.307121+00:00 |
| 1656 | matlab_code\ThermalResponseAnalysisSystem_Project\thermalresponseanalysissystem_V22.txt | .txt | 217046 | 2026-07-19T03:06:51.844699+00:00 |
| 1657 | matlab_code\ThermalResponseAnalysisSystem_Project\ThermalResponseAnalysisSystem_v22_reviewed.m | .m | 219459 | 2026-07-18T06:26:34.272256+00:00 |
| 1658 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\composite_material_database_v25.m | .m | 10326 | 2026-07-18T14:30:18.218332+00:00 |
| 1659 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_boley_scan_v25.m | .m | 4366 | 2026-07-18T14:30:18.202326+00:00 |
| 1660 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_boley_sensitivity_v25.m | .m | 4124 | 2026-07-18T14:30:18.195326+00:00 |
| 1661 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_composite_clt_v25.m | .m | 4587 | 2026-07-18T14:30:18.232839+00:00 |
| 1662 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_eclipse_circular_v25.m | .m | 995 | 2026-07-18T14:30:18.409903+00:00 |
| 1663 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_escape_analysis_v25.m | .m | 269 | 2026-07-18T14:30:18.254484+00:00 |
| 1664 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_gravity_correction_v25.m | .m | 5819 | 2026-07-18T14:30:18.172326+00:00 |
| 1665 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_growth_event_analysis_v25.m | .m | 18785 | 2026-07-18T14:30:18.247483+00:00 |
| 1666 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_heat_flux_profile.m | .m | 108 | 2026-07-18T14:30:18.151326+00:00 |
| 1667 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_heat_flux_profile_v25.m | .m | 5640 | 2026-07-18T14:30:18.158325+00:00 |
| 1668 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_hub_beam_v25.m | .m | 4851 | 2026-07-18T14:30:18.240484+00:00 |
| 1669 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_linear_stability_v25.m | .m | 2496 | 2026-07-18T14:30:18.429903+00:00 |
| 1670 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_material_analysis_v25.m | .m | 10574 | 2026-07-18T14:30:18.121188+00:00 |
| 1671 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_multi_radiation_v25.m | .m | 3364 | 2026-07-18T14:30:18.165325+00:00 |
| 1672 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_orbit_comparison_v25.m | .m | 6135 | 2026-07-18T14:30:18.144326+00:00 |
| 1673 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_comparison_v25.m | .m | 5109 | 2026-07-18T14:30:18.187325+00:00 |
| 1674 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_metrics.m | .m | 292 | 2026-07-18T14:30:18.180326+00:00 |
| 1675 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\compute_separation_metrics_v25.m | .m | 14188 | 2026-07-18T14:30:18.303903+00:00 |
| 1676 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\CHANGELOG_v25.md | .md | 1822 | 2026-07-18T14:30:18.649423+00:00 |
| 1677 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\DELIVERY_MANIFEST_v25.md | .md | 1093 | 2026-07-18T14:30:18.657423+00:00 |
| 1678 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\MATLAB_VALIDATION_REQUIRED.md | .md | 3834 | 2026-07-18T14:30:18.645423+00:00 |
| 1679 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\OPTIMIZATION_REPORT_v25.md | .md | 11887 | 2026-07-18T14:30:18.640423+00:00 |
| 1680 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\v25_1_pre_repair_audit.md | .md | 6151 | 2026-07-18T15:14:57.704965+00:00 |
| 1681 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\V25_1_REPAIR_SUMMARY.md | .md | 6358 | 2026-07-18T15:35:06.455767+00:00 |
| 1682 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\docs\浼樺寲鏂规涓庣粨鏋淿v25.md | .md | 9161 | 2026-07-18T14:30:18.653423+00:00 |
| 1683 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\evaluate_boley.m | .m | 363 | 2026-07-18T14:30:18.098871+00:00 |
| 1684 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\evaluate_boley_v25.m | .m | 7130 | 2026-07-18T14:30:18.106717+00:00 |
| 1685 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\export_sci_figure_v25.m | .m | 707 | 2026-07-18T14:30:18.324903+00:00 |
| 1686 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\laminate_CLT_v25.m | .m | 5469 | 2026-07-18T14:30:18.225839+00:00 |
| 1687 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\obsolete_callbacks\escape_callback_v24.m | .m | 9565 | 2026-07-18T14:30:19.468560+00:00 |
| 1688 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix.csv | .csv | 2348 | 2026-07-18T14:30:18.804421+00:00 |
| 1689 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_compute_escape_analysis_v23.m | .m | 8450 | 2026-07-18T14:30:18.812422+00:00 |
| 1690 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time.m | .m | 1807 | 2026-07-18T14:30:18.820424+00:00 |
| 1691 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_detect_escape_time_v21.m | .m | 2475 | 2026-07-18T14:30:18.827422+00:00 |
| 1692 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_new_esc_cb_v23.txt | .txt | 2941 | 2026-07-18T14:30:18.834423+00:00 |
| 1693 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\escape_before_fix_ThermalResponseAnalysisSystem_v22.m | .m | 205933 | 2026-07-18T14:30:18.842422+00:00 |
| 1694 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\audit_boley_module.md | .md | 3189 | 2026-07-18T14:30:18.853423+00:00 |
| 1695 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\boley_consistency_check.md | .md | 3812 | 2026-07-18T14:30:18.858423+00:00 |
| 1696 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\boley_summary.txt | .txt | 1394 | 2026-07-18T14:30:18.864427+00:00 |
| 1697 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\CHANGELOG_boley.md | .md | 1951 | 2026-07-18T14:30:18.869428+00:00 |
| 1698 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\csv\boley_results.csv | .csv | 1853 | 2026-07-18T14:30:18.880026+00:00 |
| 1699 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_B_vs_risetime.pdf | .pdf | 17423 | 2026-07-18T14:30:18.889921+00:00 |
| 1700 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_DAF_vs_alpha.pdf | .pdf | 10775 | 2026-07-18T14:30:18.992173+00:00 |
| 1701 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_DAF_vs_risetime.pdf | .pdf | 22399 | 2026-07-18T14:30:19.017382+00:00 |
| 1702 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\figures\boley_tau_vs_risetime.pdf | .pdf | 15969 | 2026-07-18T14:30:19.041896+00:00 |
| 1703 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\boley\mat\boley_results.mat | .mat | 6643 | 2026-07-18T14:30:19.083707+00:00 |
| 1704 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\gravity\csv\gravity_results.csv | .csv | 1457 | 2026-07-18T14:30:19.108522+00:00 |
| 1705 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\gravity\gravity_summary.txt | .txt | 757 | 2026-07-18T14:30:19.097712+00:00 |
| 1706 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\gravity\mat\gravity_results.mat | .mat | 2899 | 2026-07-18T14:30:19.125610+00:00 |
| 1707 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\audit_material_module.md | .md | 1317 | 2026-07-18T14:30:19.136610+00:00 |
| 1708 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\CHANGELOG_material.md | .md | 1770 | 2026-07-18T14:30:19.142611+00:00 |
| 1709 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\csv\material_properties.csv | .csv | 619 | 2026-07-18T14:30:19.158610+00:00 |
| 1710 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\figures\material_derived_indicators.pdf | .pdf | 20478 | 2026-07-18T14:30:19.168611+00:00 |
| 1711 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\figures\material_properties_T_dependent.pdf | .pdf | 14029 | 2026-07-18T14:30:19.198610+00:00 |
| 1712 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\mat\material_property_curves.mat | .mat | 5050 | 2026-07-18T14:30:19.240795+00:00 |
| 1713 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\material\material_summary.txt | .txt | 1148 | 2026-07-18T14:30:19.149610+00:00 |
| 1714 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\orbit\csv\orbit_results.csv | .csv | 763 | 2026-07-18T14:30:19.260947+00:00 |
| 1715 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\orbit\mat\orbit_results.mat | .mat | 7045 | 2026-07-18T14:30:19.277947+00:00 |
| 1716 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\orbit\orbit_summary.txt | .txt | 1123 | 2026-07-18T14:30:19.251310+00:00 |
| 1717 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\sensitivity\csv\sensitivity_results.csv | .csv | 1131 | 2026-07-18T14:30:19.297947+00:00 |
| 1718 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\sensitivity\mat\sensitivity_results.mat | .mat | 3100 | 2026-07-18T14:30:19.313946+00:00 |
| 1719 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\sensitivity\sensitivity_summary.txt | .txt | 863 | 2026-07-18T14:30:19.288947+00:00 |
| 1720 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\separation\csv\separation_results.csv | .csv | 512 | 2026-07-18T14:30:19.335950+00:00 |
| 1721 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\separation\mat\separation_results.mat | .mat | 132162 | 2026-07-18T14:30:19.357413+00:00 |
| 1722 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\results_before_v25\v22_verified\separation\separation_summary.txt | .txt | 853 | 2026-07-18T14:30:19.324947+00:00 |
| 1723 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_effective_boley_analytical_legacy_v21.m | .m | 2076 | 2026-07-18T14:30:18.786423+00:00 |
| 1724 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\compute_heat_flux_profile_legacy_v21.m | .m | 8372 | 2026-07-18T14:30:18.778423+00:00 |
| 1725 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\evaluate_boley_legacy_v21.m | .m | 11810 | 2026-07-18T14:30:18.756423+00:00 |
| 1726 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\material_database_legacy_v21.m | .m | 4602 | 2026-07-18T14:30:18.770422+00:00 |
| 1727 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\orbit_presets_legacy_v21.m | .m | 4183 | 2026-07-18T14:30:18.763423+00:00 |
| 1728 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\performThermalAnalysis_Enhanced_legacy_v22.m | .m | 87865 | 2026-07-18T14:30:18.794423+00:00 |
| 1729 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\solve_structural_modes_legacy_v21.m | .m | 6478 | 2026-07-18T14:30:18.748423+00:00 |
| 1730 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22.m | .m | 219459 | 2026-07-18T14:30:18.732423+00:00 |
| 1731 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\source_snapshots\ThermalResponseAnalysisSystem_v22_reviewed.m | .m | 219459 | 2026-07-18T14:30:18.740422+00:00 |
| 1732 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_boley_verification_v24.m | .m | 8121 | 2026-07-18T14:30:19.369471+00:00 |
| 1733 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_gravity_verification_v24.m | .m | 3964 | 2026-07-18T14:30:19.377470+00:00 |
| 1734 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_material_verification_v24.m | .m | 9601 | 2026-07-18T14:30:19.385471+00:00 |
| 1735 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_orbit_verification_v24.m | .m | 5030 | 2026-07-18T14:30:19.393471+00:00 |
| 1736 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_sensitivity_verification_v24.m | .m | 3797 | 2026-07-18T14:30:19.402470+00:00 |
| 1737 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\run_separation_verification_v24.m | .m | 3938 | 2026-07-18T14:30:19.409472+00:00 |
| 1738 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_CLT_core_v24.m | .m | 5956 | 2026-07-18T14:30:19.417472+00:00 |
| 1739 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-18T14:30:19.426471+00:00 |
| 1740 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_escape_sweep_structures_v24.m | .m | 4222 | 2026-07-18T14:30:19.434471+00:00 |
| 1741 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_growth_rate_v24.m | .m | 5585 | 2026-07-18T14:30:19.442472+00:00 |
| 1742 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-18T14:30:19.450477+00:00 |
| 1743 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\legacy\tests_v24\verify_four_modules_v24.m | .m | 3005 | 2026-07-18T14:30:19.457477+00:00 |
| 1744 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\material_database.m | .m | 729 | 2026-07-18T14:30:18.113725+00:00 |
| 1745 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\material_database_v25.m | .m | 4177 | 2026-07-18T14:30:18.416903+00:00 |
| 1746 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\orbit_presets.m | .m | 117 | 2026-07-18T14:30:18.128344+00:00 |
| 1747 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\orbit_presets_v25.m | .m | 3722 | 2026-07-18T14:30:18.136259+00:00 |
| 1748 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\performThermalAnalysis_Enhanced.m | .m | 186 | 2026-07-18T14:30:18.072647+00:00 |
| 1749 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\performThermalAnalysis_Enhanced_v25.m | .m | 86216 | 2026-07-18T15:56:58.968497+00:00 |
| 1750 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_boley_sci_v25.m | .m | 9301 | 2026-07-18T14:30:18.210332+00:00 |
| 1751 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_composite_sci_v25.m | .m | 2687 | 2026-07-18T14:30:18.374903+00:00 |
| 1752 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_gravity_sci_v25.m | .m | 2678 | 2026-07-18T14:30:18.345903+00:00 |
| 1753 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_growth_event_sci_v25.m | .m | 2894 | 2026-07-18T14:30:18.388903+00:00 |
| 1754 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_hub_beam_sci_v25.m | .m | 3447 | 2026-07-18T14:30:18.381902+00:00 |
| 1755 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_material_sci_v25.m | .m | 3651 | 2026-07-18T14:30:18.310903+00:00 |
| 1756 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_orbit_sci_v25.m | .m | 3010 | 2026-07-18T14:30:18.338903+00:00 |
| 1757 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_radiation_sci_v25.m | .m | 2268 | 2026-07-18T14:30:18.367903+00:00 |
| 1758 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_sensitivity_sci_v25.m | .m | 1995 | 2026-07-18T14:30:18.360903+00:00 |
| 1759 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\plot_separation_sci_v25.m | .m | 2477 | 2026-07-18T14:30:18.353903+00:00 |
| 1760 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\README_v25.md | .md | 2056 | 2026-07-18T14:30:18.420904+00:00 |
| 1761 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results\v25_1\boley\figures\boley_B_vs_risetime.pdf | .pdf | 18419 | 2026-07-18T16:04:50.062523+00:00 |
| 1762 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results\v25_1\boley\figures\boley_DAF_vs_alpha.pdf | .pdf | 11186 | 2026-07-18T16:04:59.246104+00:00 |
| 1763 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results\v25_1\boley\figures\boley_DAF_vs_risetime.pdf | .pdf | 22549 | 2026-07-18T16:04:52.697669+00:00 |
| 1764 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results\v25_1\boley\figures\boley_tau_vs_risetime.pdf | .pdf | 17553 | 2026-07-18T16:04:55.433812+00:00 |
| 1765 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results\v25_1\material\material_property_audit_v25.csv | .csv | 1111 | 2026-07-18T16:04:00.807017+00:00 |
| 1766 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results\v25_1\material\material_property_audit_v25.pdf | .pdf | 67746 | 2026-07-18T16:03:58.245127+00:00 |
| 1767 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results_v25\circular_eclipse_audit.csv | .csv | 355 | 2026-07-18T14:30:18.698422+00:00 |
| 1768 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results_v25\static_baseline_audit.csv | .csv | 576 | 2026-07-18T14:30:18.689423+00:00 |
| 1769 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results_v25\STATIC_CODE_AUDIT.md | .md | 368 | 2026-07-18T14:30:18.707423+00:00 |
| 1770 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\results_v25\STATIC_NUMERICAL_AUDIT.md | .md | 1445 | 2026-07-18T14:30:18.702422+00:00 |
| 1771 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_growth_parameter_sweep_v25.m | .m | 7490 | 2026-07-18T14:30:18.261484+00:00 |
| 1772 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_v25.m | .m | 750 | 2026-07-18T14:30:18.402902+00:00 |
| 1773 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_v25_1.m | .m | 1137 | 2026-07-18T15:32:33.873123+00:00 |
| 1774 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\run_v25_analysis_suite.m | .m | 2806 | 2026-07-18T14:30:18.395902+00:00 |
| 1775 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\SHA256SUMS.txt | .txt | 17955 | 2026-07-18T14:30:18.435901+00:00 |
| 1776 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\solve_structural_modes.m | .m | 222 | 2026-07-18T14:30:18.083649+00:00 |
| 1777 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\solve_structural_modes_v25.m | .m | 5156 | 2026-07-18T14:30:18.091648+00:00 |
| 1778 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-18T14:30:18.448905+00:00 |
| 1779 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\compute_effective_boley_analytical_v25_1.m | .m | 5586 | 2026-07-18T15:16:51.415319+00:00 |
| 1780 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\evaluate_daf_model_v25_1.m | .m | 7440 | 2026-07-18T15:18:53.777097+00:00 |
| 1781 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\plot_boley_sci_v24.m | .m | 9281 | 2026-07-18T14:30:18.455904+00:00 |
| 1782 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\boley\render_boley_screening_v22.m | .m | 14375 | 2026-07-19T17:21:48.125124+00:00 |
| 1783 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\compute_theoretical_f1_v25_1.m | .m | 614 | 2026-07-18T15:17:14.354023+00:00 |
| 1784 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\parse_numeric_vector3.m | .m | 3066 | 2026-07-18T14:30:18.466984+00:00 |
| 1785 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\parse_numeric_vector3_v25_1.m | .m | 3622 | 2026-07-18T15:15:32.993514+00:00 |
| 1786 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\unified_result_structure.m | .m | 6649 | 2026-07-18T14:30:18.473485+00:00 |
| 1787 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\common\validate_and_normalize_params_v25_1.m | .m | 6761 | 2026-07-18T15:16:10.176968+00:00 |
| 1788 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-18T14:30:18.483489+00:00 |
| 1789 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-18T14:30:18.491560+00:00 |
| 1790 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-18T14:30:18.498561+00:00 |
| 1791 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-18T14:30:18.515417+00:00 |
| 1792 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\classify_amplitude_regime_v24.m | .m | 8763 | 2026-07-19T14:45:40.849437+00:00 |
| 1793 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\compute_escape_analysis_v24.m | .m | 18089 | 2026-07-18T14:30:18.530923+00:00 |
| 1794 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-18T14:30:18.537925+00:00 |
| 1795 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-18T14:30:18.544976+00:00 |
| 1796 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-18T14:30:18.551855+00:00 |
| 1797 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-18T14:30:18.559412+00:00 |
| 1798 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-18T14:30:18.565412+00:00 |
| 1799 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\run_escape_parameter_sweep_v24.m | .m | 7409 | 2026-07-19T14:45:55.929452+00:00 |
| 1800 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-18T14:30:18.579412+00:00 |
| 1801 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\gravity\compute_gravity_correction_v24.m | .m | 11940 | 2026-07-19T12:37:52.243575+00:00 |
| 1802 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\gui\gui_missing_callbacks_v25_1.m | .m | 20078 | 2026-07-18T15:27:52.762021+00:00 |
| 1803 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-18T14:30:18.598423+00:00 |
| 1804 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-18T14:30:18.606421+00:00 |
| 1805 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-18T14:30:18.616422+00:00 |
| 1806 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-18T14:30:18.623421+00:00 |
| 1807 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\materials\resolve_material_properties_v25_1.m | .m | 3584 | 2026-07-18T15:18:57.508820+00:00 |
| 1808 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\orbit\compute_orbit_comparison_v24.m | .m | 5983 | 2026-07-18T14:30:18.634423+00:00 |
| 1809 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\structural\build_gravity_correction_v25_1.m | .m | 8235 | 2026-07-18T15:23:00.513444+00:00 |
| 1810 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\structural\decompose_displacement_v25_1.m | .m | 6999 | 2026-07-18T15:19:04.017614+00:00 |
| 1811 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\src\thermal\detect_escape_time_v25_1.m | .m | 6563 | 2026-07-18T15:16:22.687840+00:00 |
| 1812 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\style_sci_axes_v25.m | .m | 533 | 2026-07-18T14:30:18.317903+00:00 |
| 1813 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\run_all_tests_v25.m | .m | 179 | 2026-07-18T14:30:18.680422+00:00 |
| 1814 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\run_static_core_tests_v25.m | .m | 2414 | 2026-07-18T15:47:24.532907+00:00 |
| 1815 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\run_transient_validation_v25.m | .m | 782 | 2026-07-18T14:30:18.673421+00:00 |
| 1816 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tests_v25\test_gui_callback_registry_v25_1.m | .m | 3663 | 2026-07-18T15:23:10.092245+00:00 |
| 1817 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25.m | .m | 221367 | 2026-07-18T14:30:18.277395+00:00 |
| 1818 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\ThermalResponseAnalysisSystem_v25_1.m | .m | 221878 | 2026-07-18T15:34:27.841553+00:00 |
| 1819 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_default_params_v25.m | .m | 958 | 2026-07-18T14:30:18.297904+00:00 |
| 1820 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_default_params_v25_1.m | .m | 3657 | 2026-07-18T15:23:06.506363+00:00 |
| 1821 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_model_manifest_v25.m | .m | 721 | 2026-07-18T14:30:18.290903+00:00 |
| 1822 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25.m | .m | 1348 | 2026-07-18T15:32:05.396846+00:00 |
| 1823 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\tiv_startup_v25_1.m | .m | 1348 | 2026-07-18T15:34:18.681992+00:00 |
| 1824 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_Optimized_v25\TIV_Optimized_v25\write_result_table_v25.m | .m | 608 | 2026-07-18T14:30:18.331902+00:00 |
| 1825 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\apply_v26_patch.m | .m | 1682 | 2026-07-19T02:05:35.570268+00:00 |
| 1826 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\docs\CHANGELOG_v26.md | .md | 1628 | 2026-07-19T02:05:35.857030+00:00 |
| 1827 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\docs\MATLAB_VALIDATION_REQUIRED_v26.md | .md | 2615 | 2026-07-19T02:05:35.861028+00:00 |
| 1828 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\docs\MODULE_IMPLEMENTATION_MAP_v26.md | .md | 1271 | 2026-07-19T02:05:35.864029+00:00 |
| 1829 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\docs\STATIC_AUDIT_RESULT_v26.json | .json | 146 | 2026-07-19T02:05:35.873029+00:00 |
| 1830 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\docs\STATIC_AUDIT_v26.md | .md | 789 | 2026-07-19T02:05:35.869027+00:00 |
| 1831 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\MANIFEST_SHA256.txt | .txt | 5238 | 2026-07-19T02:05:35.587619+00:00 |
| 1832 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\README_v26.md | .md | 5065 | 2026-07-19T02:05:35.574269+00:00 |
| 1833 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\composite\Composite_CLT_v26.pdf | .pdf | 37449 | 2026-07-19T02:08:21.248877+00:00 |
| 1834 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\composite\Composite_CLT_v26_data.csv | .csv | 818 | 2026-07-19T02:08:23.541949+00:00 |
| 1835 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\gravity\Gravity_prestress_screening_v26.pdf | .pdf | 34974 | 2026-07-19T02:07:25.865781+00:00 |
| 1836 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\gravity\Gravity_prestress_screening_v26_data.csv | .csv | 1231 | 2026-07-19T02:07:27.073262+00:00 |
| 1837 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\orbit\Orbit_screening_v26.pdf | .pdf | 43334 | 2026-07-19T02:07:17.140598+00:00 |
| 1838 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\orbit\Orbit_screening_v26_data.csv | .csv | 1278 | 2026-07-19T02:07:18.206311+00:00 |
| 1839 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\radiation\Multi_radiation_v26.pdf | .pdf | 111724 | 2026-07-19T02:08:15.922460+00:00 |
| 1840 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\results_v26\radiation\Multi_radiation_v26_data.csv | .csv | 1018 | 2026-07-19T02:08:17.377934+00:00 |
| 1841 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\run_v26.m | .m | 564 | 2026-07-19T02:05:35.564155+00:00 |
| 1842 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_boley_scan_v26.m | .m | 3956 | 2026-07-19T02:05:35.613619+00:00 |
| 1843 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_boley_sensitivity_v26.m | .m | 4018 | 2026-07-19T02:05:35.663619+00:00 |
| 1844 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_composite_clt_v26.m | .m | 7502 | 2026-07-19T02:05:35.682862+00:00 |
| 1845 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_effective_boley_analytical.m | .m | 989 | 2026-07-19T02:05:35.778699+00:00 |
| 1846 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_gravity_correction_v26.m | .m | 5024 | 2026-07-19T02:05:35.650619+00:00 |
| 1847 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_growth_event_v26.m | .m | 7832 | 2026-07-19T02:05:35.669618+00:00 |
| 1848 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_heat_flux_profile.m | .m | 4900 | 2026-07-19T02:05:35.765692+00:00 |
| 1849 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_hub_beam_frequency.m | .m | 1224 | 2026-07-19T02:05:35.784699+00:00 |
| 1850 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_hub_beam_sweep_v26.m | .m | 6591 | 2026-07-19T02:05:35.689868+00:00 |
| 1851 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_material_analysis_v26.m | .m | 3149 | 2026-07-19T02:05:35.637619+00:00 |
| 1852 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_multi_radiation_v26.m | .m | 2751 | 2026-07-19T02:05:35.675619+00:00 |
| 1853 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_orbit_comparison_v26.m | .m | 3024 | 2026-07-19T02:05:35.643619+00:00 |
| 1854 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_performance_benchmark_v26.m | .m | 5528 | 2026-07-19T02:05:35.822445+00:00 |
| 1855 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_separation_comparison_v26.m | .m | 6088 | 2026-07-19T02:05:35.656619+00:00 |
| 1856 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\compute_separation_metrics.m | .m | 2687 | 2026-07-19T02:05:35.797204+00:00 |
| 1857 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\evaluate_boley.m | .m | 1862 | 2026-07-19T02:05:35.816377+00:00 |
| 1858 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\gravity_correction_factor.m | .m | 1253 | 2026-07-19T02:05:35.803205+00:00 |
| 1859 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\material_database.m | .m | 1755 | 2026-07-19T02:05:35.791204+00:00 |
| 1860 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\orbit_geometry_circular_beta0_v26.m | .m | 1124 | 2026-07-19T02:05:35.833747+00:00 |
| 1861 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\orbit_presets.m | .m | 1830 | 2026-07-19T02:05:35.771692+00:00 |
| 1862 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\parse_numeric_vector3_v26.m | .m | 4021 | 2026-07-19T02:05:35.619619+00:00 |
| 1863 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_boley_sci_v26.m | .m | 1789 | 2026-07-19T02:05:35.695867+00:00 |
| 1864 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_composite_sci_v26.m | .m | 2058 | 2026-07-19T02:05:35.744787+00:00 |
| 1865 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_gravity_sci_v26.m | .m | 1267 | 2026-07-19T02:05:35.713379+00:00 |
| 1866 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_growth_event_sci_v26.m | .m | 1908 | 2026-07-19T02:05:35.732787+00:00 |
| 1867 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_hub_beam_sci_v26.m | .m | 1718 | 2026-07-19T02:05:35.751792+00:00 |
| 1868 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_material_sci_v26.m | .m | 1315 | 2026-07-19T02:05:35.701868+00:00 |
| 1869 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_orbit_sci_v26.m | .m | 1299 | 2026-07-19T02:05:35.707379+00:00 |
| 1870 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_performance_sci_v26.m | .m | 1603 | 2026-07-19T02:05:35.827446+00:00 |
| 1871 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_radiation_sci_v26.m | .m | 1662 | 2026-07-19T02:05:35.738787+00:00 |
| 1872 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_sensitivity_sci_v26.m | .m | 1786 | 2026-07-19T02:05:35.726379+00:00 |
| 1873 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\plot_separation_sci_v26.m | .m | 1444 | 2026-07-19T02:05:35.719379+00:00 |
| 1874 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\solve_structural_modes.m | .m | 218 | 2026-07-19T02:05:35.810371+00:00 |
| 1875 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\solve_structural_modes_v26.m | .m | 2201 | 2026-07-19T02:05:35.759793+00:00 |
| 1876 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_apply_sci_style_v26.m | .m | 687 | 2026-07-19T02:05:35.625619+00:00 |
| 1877 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_call_boley_v26.m | .m | 3127 | 2026-07-19T02:05:35.601618+00:00 |
| 1878 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_call_modal_v26.m | .m | 1036 | 2026-07-19T02:05:35.595619+00:00 |
| 1879 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_call_transient_v26.m | .m | 1288 | 2026-07-19T02:05:35.607619+00:00 |
| 1880 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\src_v26\tiv_export_figure_v26.m | .m | 651 | 2026-07-19T02:05:35.632618+00:00 |
| 1881 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\tests_v26\run_code_analyzer_v26.m | .m | 529 | 2026-07-19T02:05:35.850584+00:00 |
| 1882 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\tests_v26\run_v26_smoke_tests.m | .m | 3991 | 2026-07-19T02:05:35.844583+00:00 |
| 1883 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\ThermalResponseAnalysisSystem_v26_reviewed.m | .m | 201820 | 2026-07-19T02:05:35.551154+00:00 |
| 1884 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\tiv_startup_v26.m | .m | 2764 | 2026-07-19T02:05:35.558154+00:00 |
| 1885 | matlab_code\ThermalResponseAnalysisSystem_Project\TIV_v26_reviewed_patch\TIV_v26_reviewed_patch\VERSION.txt | .txt | 182 | 2026-07-19T02:05:35.582044+00:00 |
| 1886 | matlab_code\ThermalResponseAnalysisSystem_v21_verified.m | .m | 266025 | 2026-07-12T09:55:54.336519+00:00 |
| 1887 | matlab_code\ThermalResponseAnalysisSystem_v22.m | .m | 335873 | 2026-07-23T13:23:29.437376+00:00 |
| 1888 | matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_optimization.m | .m | 302290 | 2026-07-19T08:33:13.892589+00:00 |
| 1889 | matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_runtime_fix.m | .m | 307924 | 2026-07-19T15:33:21.918513+00:00 |
| 1890 | matlab_code\ThermalResponseAnalysisSystem_v22_before_boley_unification.m | .m | 308812 | 2026-07-20T07:50:37.927643+00:00 |
| 1891 | matlab_code\ThermalResponseAnalysisSystem_v22_before_composite_optimization.m | .m | 305669 | 2026-07-19T14:57:49.008786+00:00 |
| 1892 | matlab_code\ThermalResponseAnalysisSystem_v22_before_gravity_optimization.m | .m | 304368 | 2026-07-19T11:44:13.940623+00:00 |
| 1893 | matlab_code\ThermalResponseAnalysisSystem_v22_before_growth_event_optimization.m | .m | 304894 | 2026-07-19T14:32:51.821542+00:00 |
| 1894 | matlab_code\ThermalResponseAnalysisSystem_v22_before_hub_beam_optimization.m | .m | 306166 | 2026-07-19T15:17:15.155239+00:00 |
| 1895 | matlab_code\ThermalResponseAnalysisSystem_v22_before_material_optimization.m | .m | 303305 | 2026-07-19T09:30:10.268825+00:00 |
| 1896 | matlab_code\ThermalResponseAnalysisSystem_v22_before_multi_radiation_optimization.m | .m | 305527 | 2026-07-19T14:46:52.971941+00:00 |
| 1897 | matlab_code\ThermalResponseAnalysisSystem_v22_before_sensitivity_optimization.m | .m | 304660 | 2026-07-19T13:49:55.101405+00:00 |
| 1898 | matlab_code\ThermalResponseAnalysisSystem_v22_before_separation_optimization.m | .m | 304666 | 2026-07-19T12:13:30.439734+00:00 |
| 1899 | matlab_code\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 352092 | 2026-07-26T05:39:53.345771+00:00 |
| 1900 | matlab_code\ThermalResponseAnalysisSystem_v22_separation_verified.m | .m | 269149 | 2026-07-12T13:50:54.975134+00:00 |
| 1901 | matlab_code\ThermalResponseAnalysisSystem_v22_verified.m | .m | 213811 | 2026-07-17T07:11:42.287591+00:00 |
| 1902 | matlab_code\ThermalResponseAnalysisSystem_v25.m | .m | 221367 | 2026-07-18T14:30:18.277395+00:00 |
| 1903 | matlab_code\TIV_CoreModel.m | .m | 13222 | 2026-07-25T12:15:54.142461+00:00 |
| 1904 | matlab_code\tiv_innovation_core.m | .m | 21484 | 2026-07-22T11:19:39.538574+00:00 |
| 1905 | matlab_code\TIV_Model.m | .m | 7442 | 2026-06-27T03:47:29.967778+00:00 |
| 1906 | matlab_code\TIV_solve.m | .m | 4761 | 2026-06-27T03:46:12.483652+00:00 |
| 1907 | matlab_code\TIV_v22_optimized_audit\apply_journal_style_v28.m | .m | 3960 | 2026-07-25T15:05:32.192168+00:00 |
| 1908 | matlab_code\TIV_v22_optimized_audit\CHANGELOG_V28_ZH.md | .md | 1019 | 2026-07-26T03:31:45.357741+00:00 |
| 1909 | matlab_code\TIV_v22_optimized_audit\compute_boley_sensitivity_v23.m | .m | 5649 | 2026-07-25T13:05:51.026017+00:00 |
| 1910 | matlab_code\TIV_v22_optimized_audit\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 1911 | matlab_code\TIV_v22_optimized_audit\compute_gravity_correction_v24.m | .m | 6898 | 2026-07-25T13:02:47.803042+00:00 |
| 1912 | matlab_code\TIV_v22_optimized_audit\compute_hub_beam_v24.m | .m | 3997 | 2026-07-25T13:08:54.565905+00:00 |
| 1913 | matlab_code\TIV_v22_optimized_audit\compute_multi_radiation_v23.m | .m | 4578 | 2026-07-25T13:07:21.841611+00:00 |
| 1914 | matlab_code\TIV_v22_optimized_audit\compute_orbit_comparison_v24.m | .m | 4994 | 2026-07-25T13:00:56.952949+00:00 |
| 1915 | matlab_code\TIV_v22_optimized_audit\compute_probabilistic_risk_v22opt.m | .m | 4437 | 2026-07-25T13:11:53.691821+00:00 |
| 1916 | matlab_code\TIV_v22_optimized_audit\compute_separation_comparison_v23.m | .m | 9049 | 2026-07-25T13:04:21.823047+00:00 |
| 1917 | matlab_code\TIV_v22_optimized_audit\compute_spectral_screening_v22opt.m | .m | 2067 | 2026-07-25T13:11:51.493944+00:00 |
| 1918 | matlab_code\TIV_v22_optimized_audit\DETAILED_ANALYSIS_REPORT_ZH.md | .md | 21283 | 2026-07-25T13:36:08.484248+00:00 |
| 1919 | matlab_code\TIV_v22_optimized_audit\export_journal_figure_v28.m | .m | 1474 | 2026-07-25T15:05:33.811594+00:00 |
| 1920 | matlab_code\TIV_v22_optimized_audit\generate_journal_figures_v28.m | .m | 12684 | 2026-07-26T02:38:50.037796+00:00 |
| 1921 | matlab_code\TIV_v22_optimized_audit\inverse_heat_flux_tikhonov_v28.m | .m | 7967 | 2026-07-25T15:01:00.450833+00:00 |
| 1922 | matlab_code\TIV_v22_optimized_audit\LITERATURE_MODEL_CODE_AUDIT_V28_ZH.md | .md | 25999 | 2026-07-26T03:48:20.444762+00:00 |
| 1923 | matlab_code\TIV_v22_optimized_audit\orbit_presets_v25.m | .m | 4766 | 2026-07-25T13:00:10.808933+00:00 |
| 1924 | matlab_code\TIV_v22_optimized_audit\performThermalAnalysis_Enhanced.m | .m | 91983 | 2026-07-26T03:33:12.770279+00:00 |
| 1925 | matlab_code\TIV_v22_optimized_audit\README_ZH.md | .md | 2269 | 2026-07-26T03:31:28.958052+00:00 |
| 1926 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_scan_20260725_212919.csv | .csv | 3178 | 2026-07-25T13:29:20.018481+00:00 |
| 1927 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_scan_20260725_220958.csv | .csv | 3178 | 2026-07-25T14:09:58.288094+00:00 |
| 1928 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_scan_20260725_231137.csv | .csv | 3178 | 2026-07-25T15:11:37.963182+00:00 |
| 1929 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_scan_20260726_100151.csv | .csv | 3178 | 2026-07-26T02:01:52.884605+00:00 |
| 1930 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_scan_20260726_113558.csv | .csv | 3178 | 2026-07-26T03:35:58.432341+00:00 |
| 1931 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_screening_20260725_212920.pdf | .pdf | 54097 | 2026-07-25T13:29:26.174980+00:00 |
| 1932 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_screening_20260725_220958.pdf | .pdf | 54097 | 2026-07-25T14:10:07.732061+00:00 |
| 1933 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_screening_20260725_231138.pdf | .pdf | 54097 | 2026-07-25T15:11:43.020211+00:00 |
| 1934 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_screening_20260726_100154.pdf | .pdf | 54097 | 2026-07-26T02:02:02.525241+00:00 |
| 1935 | matlab_code\TIV_v22_optimized_audit\results\boley_analysis\boley_screening_20260726_113559.pdf | .pdf | 54097 | 2026-07-26T03:36:03.753832+00:00 |
| 1936 | matlab_code\TIV_v22_optimized_audit\results\gui_v28\gui_layout_validation_v28.csv | .csv | 246 | 2026-07-26T03:44:32.424609+00:00 |
| 1937 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\Fig01_screening_environment_v28.pdf | .pdf | 70266 | 2026-07-26T03:45:18.830050+00:00 |
| 1938 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\Fig02_structural_models_v28.pdf | .pdf | 52028 | 2026-07-26T03:45:22.134866+00:00 |
| 1939 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\Fig03_inverse_spectrum_v28.pdf | .pdf | 77326 | 2026-07-26T03:45:24.804789+00:00 |
| 1940 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\Fig04_growth_risk_v28.pdf | .pdf | 59642 | 2026-07-26T03:45:27.718129+00:00 |
| 1941 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\journal_data_v28.mat | .mat | 192344 | 2026-07-26T03:45:29.504953+00:00 |
| 1942 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\journal_figure_manifest_v28.csv | .csv | 2308 | 2026-07-26T03:45:29.543423+00:00 |
| 1943 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\journal_metrics_v28.csv | .csv | 335 | 2026-07-26T03:45:29.467069+00:00 |
| 1944 | matlab_code\TIV_v22_optimized_audit\results\journal_v28\pdf_font_qa_v28.csv | .csv | 296 | 2026-07-26T03:46:38.097683+00:00 |
| 1945 | matlab_code\TIV_v22_optimized_audit\results\material_optimized\Material_property_audit.csv | .csv | 2343 | 2026-07-26T03:36:53.172882+00:00 |
| 1946 | matlab_code\TIV_v22_optimized_audit\results\material_optimized\Material_property_audit.mat | .mat | 11600 | 2026-07-26T03:36:53.240647+00:00 |
| 1947 | matlab_code\TIV_v22_optimized_audit\results\material_optimized\Material_property_audit.pdf | .pdf | 14777 | 2026-07-26T03:36:56.111137+00:00 |
| 1948 | matlab_code\TIV_v22_optimized_audit\results\material_optimized\Material_property_audit_summary.txt | .txt | 2236 | 2026-07-26T03:36:53.244642+00:00 |
| 1949 | matlab_code\TIV_v22_optimized_audit\results\material_optimized\Material_property_screening_summary.csv | .csv | 690 | 2026-07-26T03:36:53.197971+00:00 |
| 1950 | matlab_code\TIV_v22_optimized_audit\run_gui_callback_suite_v28.m | .m | 595 | 2026-07-26T03:34:16.516104+00:00 |
| 1951 | matlab_code\TIV_v22_optimized_audit\run_optimized_v22.m | .m | 811 | 2026-07-25T13:17:12.919237+00:00 |
| 1952 | matlab_code\TIV_v22_optimized_audit\run_static_audit_v28.m | .m | 1286 | 2026-07-26T03:47:29.688156+00:00 |
| 1953 | matlab_code\TIV_v22_optimized_audit\simulate_lumped_temperature_v28.m | .m | 3226 | 2026-07-25T15:00:58.648640+00:00 |
| 1954 | matlab_code\TIV_v22_optimized_audit\smoke_test_callbacks_v22opt.m | .m | 2589 | 2026-07-26T02:43:47.794922+00:00 |
| 1955 | matlab_code\TIV_v22_optimized_audit\solve_prestressed_modal.m | .m | 2557 | 2026-07-25T13:01:40.056714+00:00 |
| 1956 | matlab_code\TIV_v22_optimized_audit\src\escape\compute_escape_analysis_v24.m | .m | 18776 | 2026-07-25T13:09:43.765259+00:00 |
| 1957 | matlab_code\TIV_v22_optimized_audit\static_audit_v28.csv | .csv | 427 | 2026-07-26T03:47:51.851994+00:00 |
| 1958 | matlab_code\TIV_v22_optimized_audit\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 340419 | 2026-07-26T03:43:53.309705+00:00 |
| 1959 | matlab_code\TIV_v22_optimized_audit\tiv_default_params_v28.m | .m | 971 | 2026-07-25T15:06:43.805480+00:00 |
| 1960 | matlab_code\TIV_v22_optimized_audit\validate_optimized_v22.m | .m | 7764 | 2026-07-26T03:33:15.718380+00:00 |
| 1961 | matlab_code\TIV_v22_optimized_audit\validation_full_v28.csv | .csv | 1173 | 2026-07-26T03:33:48.703441+00:00 |
| 1962 | matlab_code\TIV_v22_optimized_audit\validation_gui_callbacks_v28.csv | .csv | 2341 | 2026-07-26T03:39:54.131662+00:00 |
| 1963 | matlab_code\TIV_v22_optimized_audit\verify_gui_layout_v28.m | .m | 3322 | 2026-07-26T03:40:45.853025+00:00 |
| 1964 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_boley_sensitivity_v23.m | .m | 5649 | 2026-07-25T13:05:51.026017+00:00 |
| 1965 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:43.320723+00:00 |
| 1966 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_gravity_correction_v24.m | .m | 6898 | 2026-07-25T13:02:47.803042+00:00 |
| 1967 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_hub_beam_v24.m | .m | 3997 | 2026-07-25T13:08:54.565905+00:00 |
| 1968 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_multi_radiation_v23.m | .m | 4578 | 2026-07-25T13:07:21.841611+00:00 |
| 1969 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_orbit_comparison_v24.m | .m | 4994 | 2026-07-25T13:00:56.952949+00:00 |
| 1970 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_probabilistic_risk_v22opt.m | .m | 4437 | 2026-07-25T13:11:53.691821+00:00 |
| 1971 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_separation_comparison_v23.m | .m | 9049 | 2026-07-25T13:04:21.823047+00:00 |
| 1972 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\compute_spectral_screening_v22opt.m | .m | 2067 | 2026-07-25T13:11:51.493944+00:00 |
| 1973 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\DETAILED_ANALYSIS_REPORT_ZH.md | .md | 21283 | 2026-07-25T13:36:08.484248+00:00 |
| 1974 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\orbit_presets_v25.m | .m | 4766 | 2026-07-25T13:00:10.808933+00:00 |
| 1975 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\README_ZH.md | .md | 1511 | 2026-07-25T13:36:10.670028+00:00 |
| 1976 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\boley_analysis\boley_scan_20260725_212919.csv | .csv | 3178 | 2026-07-25T13:29:20.018481+00:00 |
| 1977 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\boley_analysis\boley_scan_20260725_220958.csv | .csv | 3178 | 2026-07-25T14:09:58.288094+00:00 |
| 1978 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\boley_analysis\boley_screening_20260725_212920.pdf | .pdf | 54097 | 2026-07-25T13:29:26.174980+00:00 |
| 1979 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\boley_analysis\boley_screening_20260725_220958.pdf | .pdf | 54097 | 2026-07-25T14:10:07.732061+00:00 |
| 1980 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\material_optimized\Material_property_audit.csv | .csv | 2343 | 2026-07-25T14:12:46.050539+00:00 |
| 1981 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\material_optimized\Material_property_audit.mat | .mat | 11600 | 2026-07-25T14:12:46.060570+00:00 |
| 1982 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\material_optimized\Material_property_audit.pdf | .pdf | 14777 | 2026-07-25T14:12:47.395297+00:00 |
| 1983 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\material_optimized\Material_property_audit_summary.txt | .txt | 2236 | 2026-07-25T14:12:46.063582+00:00 |
| 1984 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\results\material_optimized\Material_property_screening_summary.csv | .csv | 690 | 2026-07-25T14:12:46.054056+00:00 |
| 1985 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\run_optimized_v22.m | .m | 811 | 2026-07-25T13:17:12.919237+00:00 |
| 1986 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\smoke_test_callbacks_v22opt.m | .m | 2054 | 2026-07-25T13:28:13.601513+00:00 |
| 1987 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\solve_prestressed_modal.m | .m | 2557 | 2026-07-25T13:01:40.056714+00:00 |
| 1988 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\src\escape\compute_escape_analysis_v24.m | .m | 18776 | 2026-07-25T13:09:43.765259+00:00 |
| 1989 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 336568 | 2026-07-25T13:26:08.274315+00:00 |
| 1990 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\validate_optimized_v22.m | .m | 5926 | 2026-07-25T13:30:32.908555+00:00 |
| 1991 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\validation_full.csv | .csv | 908 | 2026-07-25T13:31:14.347632+00:00 |
| 1992 | matlab_code\TIV_v22_optimized_audit_backup_before_v28_20260726\validation_gui_callbacks.csv | .csv | 2566 | 2026-07-25T13:30:10.567426+00:00 |
| 1993 | matlab_code\TIV_v22_optimized_reanalysis_v28\apply_journal_style_v28.m | .m | 3960 | 2026-07-25T15:05:32+00:00 |
| 1994 | matlab_code\TIV_v22_optimized_reanalysis_v28\CHANGELOG_V28_ZH.md | .md | 1019 | 2026-07-26T03:31:44+00:00 |
| 1995 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_boley_sensitivity_v23.m | .m | 5649 | 2026-07-25T13:05:50+00:00 |
| 1996 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T05:23:42+00:00 |
| 1997 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_gravity_correction_v24.m | .m | 6898 | 2026-07-25T13:02:46+00:00 |
| 1998 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_hub_beam_v24.m | .m | 3997 | 2026-07-25T13:08:54+00:00 |
| 1999 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_multi_radiation_v23.m | .m | 4578 | 2026-07-25T13:07:20+00:00 |
| 2000 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_orbit_comparison_v24.m | .m | 4994 | 2026-07-25T13:00:56+00:00 |
| 2001 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_probabilistic_risk_v22opt.m | .m | 4437 | 2026-07-25T13:11:52+00:00 |
| 2002 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_separation_comparison_v23.m | .m | 9049 | 2026-07-25T13:04:20+00:00 |
| 2003 | matlab_code\TIV_v22_optimized_reanalysis_v28\compute_spectral_screening_v22opt.m | .m | 2067 | 2026-07-25T13:11:50+00:00 |
| 2004 | matlab_code\TIV_v22_optimized_reanalysis_v28\DETAILED_ANALYSIS_REPORT_ZH.md | .md | 21283 | 2026-07-25T13:36:08+00:00 |
| 2005 | matlab_code\TIV_v22_optimized_reanalysis_v28\export_journal_figure_v28.m | .m | 1474 | 2026-07-25T15:05:32+00:00 |
| 2006 | matlab_code\TIV_v22_optimized_reanalysis_v28\generate_journal_figures_v28.m | .m | 12684 | 2026-07-26T02:38:50+00:00 |
| 2007 | matlab_code\TIV_v22_optimized_reanalysis_v28\inverse_heat_flux_tikhonov_v28.m | .m | 7967 | 2026-07-25T15:01:00+00:00 |
| 2008 | matlab_code\TIV_v22_optimized_reanalysis_v28\LITERATURE_MODEL_CODE_AUDIT_V28_ZH.md | .md | 25999 | 2026-07-26T03:48:20+00:00 |
| 2009 | matlab_code\TIV_v22_optimized_reanalysis_v28\orbit_presets_v25.m | .m | 4766 | 2026-07-25T13:00:10+00:00 |
| 2010 | matlab_code\TIV_v22_optimized_reanalysis_v28\performThermalAnalysis_Enhanced.m | .m | 91983 | 2026-07-26T03:33:12+00:00 |
| 2011 | matlab_code\TIV_v22_optimized_reanalysis_v28\README_ZH.md | .md | 2269 | 2026-07-26T03:31:28+00:00 |
| 2012 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_scan_20260725_212919.csv | .csv | 3178 | 2026-07-25T13:29:20+00:00 |
| 2013 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_scan_20260725_220958.csv | .csv | 3178 | 2026-07-25T14:09:58+00:00 |
| 2014 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_scan_20260725_231137.csv | .csv | 3178 | 2026-07-25T15:11:36+00:00 |
| 2015 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_scan_20260726_100151.csv | .csv | 3178 | 2026-07-26T02:01:52+00:00 |
| 2016 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_scan_20260726_113558.csv | .csv | 3178 | 2026-07-26T03:35:58+00:00 |
| 2017 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_screening_20260725_212920.pdf | .pdf | 54097 | 2026-07-25T13:29:26+00:00 |
| 2018 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_screening_20260725_220958.pdf | .pdf | 54097 | 2026-07-25T14:10:06+00:00 |
| 2019 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_screening_20260725_231138.pdf | .pdf | 54097 | 2026-07-25T15:11:42+00:00 |
| 2020 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_screening_20260726_100154.pdf | .pdf | 54097 | 2026-07-26T02:02:02+00:00 |
| 2021 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\boley_analysis\boley_screening_20260726_113559.pdf | .pdf | 54097 | 2026-07-26T03:36:02+00:00 |
| 2022 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\gui_v28\gui_layout_validation_v28.csv | .csv | 246 | 2026-07-26T03:44:32+00:00 |
| 2023 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\Fig01_screening_environment_v28.pdf | .pdf | 70266 | 2026-07-26T03:45:18+00:00 |
| 2024 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\Fig02_structural_models_v28.pdf | .pdf | 52028 | 2026-07-26T03:45:22+00:00 |
| 2025 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\Fig03_inverse_spectrum_v28.pdf | .pdf | 77326 | 2026-07-26T03:45:24+00:00 |
| 2026 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\Fig04_growth_risk_v28.pdf | .pdf | 59642 | 2026-07-26T03:45:26+00:00 |
| 2027 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\journal_data_v28.mat | .mat | 192344 | 2026-07-26T03:45:28+00:00 |
| 2028 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\journal_figure_manifest_v28.csv | .csv | 2308 | 2026-07-26T03:45:28+00:00 |
| 2029 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\journal_metrics_v28.csv | .csv | 335 | 2026-07-26T03:45:28+00:00 |
| 2030 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\journal_v28\pdf_font_qa_v28.csv | .csv | 296 | 2026-07-26T03:46:38+00:00 |
| 2031 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\material_optimized\Material_property_audit.csv | .csv | 2343 | 2026-07-26T03:36:52+00:00 |
| 2032 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\material_optimized\Material_property_audit.mat | .mat | 11600 | 2026-07-26T03:36:52+00:00 |
| 2033 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\material_optimized\Material_property_audit.pdf | .pdf | 14777 | 2026-07-26T03:36:56+00:00 |
| 2034 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\material_optimized\Material_property_audit_summary.txt | .txt | 2236 | 2026-07-26T03:36:52+00:00 |
| 2035 | matlab_code\TIV_v22_optimized_reanalysis_v28\results\material_optimized\Material_property_screening_summary.csv | .csv | 690 | 2026-07-26T03:36:52+00:00 |
| 2036 | matlab_code\TIV_v22_optimized_reanalysis_v28\run_gui_callback_suite_v28.m | .m | 595 | 2026-07-26T03:34:16+00:00 |
| 2037 | matlab_code\TIV_v22_optimized_reanalysis_v28\run_optimized_v22.m | .m | 811 | 2026-07-25T13:17:12+00:00 |
| 2038 | matlab_code\TIV_v22_optimized_reanalysis_v28\run_static_audit_v28.m | .m | 1286 | 2026-07-26T03:47:28+00:00 |
| 2039 | matlab_code\TIV_v22_optimized_reanalysis_v28\simulate_lumped_temperature_v28.m | .m | 3226 | 2026-07-25T15:00:58+00:00 |
| 2040 | matlab_code\TIV_v22_optimized_reanalysis_v28\smoke_test_callbacks_v22opt.m | .m | 2589 | 2026-07-26T02:43:46+00:00 |
| 2041 | matlab_code\TIV_v22_optimized_reanalysis_v28\solve_prestressed_modal.m | .m | 2557 | 2026-07-25T13:01:40+00:00 |
| 2042 | matlab_code\TIV_v22_optimized_reanalysis_v28\src\escape\compute_escape_analysis_v24.m | .m | 18776 | 2026-07-25T13:09:42+00:00 |
| 2043 | matlab_code\TIV_v22_optimized_reanalysis_v28\static_audit_v28.csv | .csv | 427 | 2026-07-26T03:47:50+00:00 |
| 2044 | matlab_code\TIV_v22_optimized_reanalysis_v28\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 340419 | 2026-07-26T03:43:52+00:00 |
| 2045 | matlab_code\TIV_v22_optimized_reanalysis_v28\tiv_default_params_v28.m | .m | 971 | 2026-07-25T15:06:42+00:00 |
| 2046 | matlab_code\TIV_v22_optimized_reanalysis_v28\validate_optimized_v22.m | .m | 7764 | 2026-07-26T03:33:14+00:00 |
| 2047 | matlab_code\TIV_v22_optimized_reanalysis_v28\validation_full_v28.csv | .csv | 1173 | 2026-07-26T03:33:48+00:00 |
| 2048 | matlab_code\TIV_v22_optimized_reanalysis_v28\validation_gui_callbacks_v28.csv | .csv | 2341 | 2026-07-26T03:39:54+00:00 |
| 2049 | matlab_code\TIV_v22_optimized_reanalysis_v28\verify_gui_layout_v28.m | .m | 3322 | 2026-07-26T03:40:44+00:00 |
| 2050 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\audit_dependencies_v22opt.m | .m | 4986 | 2026-07-26T04:04:08.464358+00:00 |
| 2051 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_boley_sensitivity_v23.m | .m | 5658 | 2026-07-26T04:04:08.498358+00:00 |
| 2052 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_composite_clt_v24.m | .m | 9746 | 2026-07-26T04:04:08.541041+00:00 |
| 2053 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_gravity_correction_v24.m | .m | 7442 | 2026-07-26T04:04:08.556633+00:00 |
| 2054 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_hub_beam_v24.m | .m | 4642 | 2026-07-26T04:04:08.434093+00:00 |
| 2055 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_multi_radiation_v23.m | .m | 4832 | 2026-07-26T04:04:08.564633+00:00 |
| 2056 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_orbit_comparison_v24.m | .m | 5246 | 2026-07-26T04:04:08.646281+00:00 |
| 2057 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_probabilistic_risk_v22opt.m | .m | 4783 | 2026-07-26T04:04:08.480358+00:00 |
| 2058 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_separation_comparison_v23.m | .m | 10147 | 2026-07-26T04:04:08.572221+00:00 |
| 2059 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\compute_spectral_screening_v22opt.m | .m | 3271 | 2026-07-26T04:04:08.447352+00:00 |
| 2060 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\DETAILED_ANALYSIS_REPORT_ZH.md | .md | 21283 | 2026-07-26T04:04:08.613545+00:00 |
| 2061 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\EXTERNAL_DEPENDENCY_MANIFEST.csv | .csv | 1541 | 2026-07-26T04:04:08.548596+00:00 |
| 2062 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\FILE_INTEGRITY_MANIFEST.csv | .csv | 4214 | 2026-07-26T04:04:08.587537+00:00 |
| 2063 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\INDEPENDENT_FORMULA_CHECKS.csv | .csv | 623 | 2026-07-26T04:04:08.638393+00:00 |
| 2064 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\INDEPENDENT_FORMULA_CHECKS.json | .json | 658 | 2026-07-26T04:04:08.532876+00:00 |
| 2065 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\MODEL_EVIDENCE_MANIFEST.csv | .csv | 3274 | 2026-07-26T04:04:08.607536+00:00 |
| 2066 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\orbit_presets_v25.m | .m | 4766 | 2026-07-26T04:04:08.456358+00:00 |
| 2067 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\PATCH_CHANGELOG_ZH.md | .md | 1391 | 2026-07-26T04:04:08.650907+00:00 |
| 2068 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\README_ZH.md | .md | 1511 | 2026-07-26T04:04:08.471359+00:00 |
| 2069 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\boley_analysis\boley_scan_20260725_212919.csv | .csv | 3178 | 2026-07-26T04:04:08.672018+00:00 |
| 2070 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\boley_analysis\boley_screening_20260725_212920.pdf | .pdf | 54097 | 2026-07-26T04:04:08.678014+00:00 |
| 2071 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\material_optimized\Material_property_audit.csv | .csv | 2343 | 2026-07-26T04:04:08.724741+00:00 |
| 2072 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\material_optimized\Material_property_audit.mat | .mat | 11600 | 2026-07-26T04:04:08.686839+00:00 |
| 2073 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\material_optimized\Material_property_audit.pdf | .pdf | 14777 | 2026-07-26T04:04:08.718028+00:00 |
| 2074 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\material_optimized\Material_property_audit_summary.txt | .txt | 2236 | 2026-07-26T04:04:08.713025+00:00 |
| 2075 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\results\material_optimized\Material_property_screening_summary.csv | .csv | 690 | 2026-07-26T04:04:08.706663+00:00 |
| 2076 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\REVIEWED_CODE_AUDIT_AND_OPTIMIZATION_REPORT_ZH.md | .md | 26794 | 2026-07-26T04:04:08.617537+00:00 |
| 2077 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\run_optimized_v22.m | .m | 972 | 2026-07-26T04:04:08.600536+00:00 |
| 2078 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\RUN_REVIEWED_VERSION_ZH.md | .md | 1494 | 2026-07-26T04:04:08.592537+00:00 |
| 2079 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\smoke_test_callbacks_v22opt.m | .m | 2682 | 2026-07-26T04:04:08.631884+00:00 |
| 2080 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\solve_prestressed_modal.m | .m | 3152 | 2026-07-26T04:04:08.526876+00:00 |
| 2081 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\src\escape\compute_escape_analysis_v24.m | .m | 19844 | 2026-07-26T04:04:08.754596+00:00 |
| 2082 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\STATIC_AUDIT_STATUS_ZH.md | .md | 1610 | 2026-07-26T04:04:08.487358+00:00 |
| 2083 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\ThermalResponseAnalysisSystem_v22_optimized.m | .m | 337557 | 2026-07-26T04:05:37.483891+00:00 |
| 2084 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\validate_optimized_v22.m | .m | 9041 | 2026-07-26T04:04:08.580533+00:00 |
| 2085 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\validation_full.csv | .csv | 908 | 2026-07-26T04:04:08.624880+00:00 |
| 2086 | matlab_code\TIV_v22_reviewed_20260726\TIV_v22_reviewed_20260726\validation_gui_callbacks.csv | .csv | 2566 | 2026-07-26T04:04:08.518629+00:00 |
| 2087 | matlab_code\unresolved_issues.md | .md | 3935 | 2026-07-11T10:52:43.765784+00:00 |
| 2088 | matlab_code\untitled.m | .m | 3649 | 2026-06-08T07:28:39.361212+00:00 |
| 2089 | matlab_code\v20_function_judgement_report\report_gen_log.txt | .txt | 716 | 2026-07-08T05:53:57.476435+00:00 |
| 2090 | matlab_code\v20_function_judgement_report\ThermalResponseAnalysisSystem_v20_11个功能作用与图片正确性判断报告.md | .md | 38684 | 2026-07-08T05:58:43.404766+00:00 |
| 2091 | matlab_code\v20_gui_report_results\build_final_gui_report.m | .m | 21365 | 2026-07-06T09:05:10.367652+00:00 |
| 2092 | matlab_code\v20_gui_report_results\build_gui_report.m | .m | 8000 | 2026-07-06T08:59:14.093350+00:00 |
| 2093 | matlab_code\v20_gui_report_results\run_log.txt | .txt | 2372 | 2026-07-06T08:51:55.437457+00:00 |
| 2094 | matlab_code\v20_gui_report_results\ThermalResponseAnalysisSystem_v20_GUI功能运行结果总结报告.docx | .docx | 26311 | 2026-07-06T08:59:49+00:00 |
| 2095 | matlab_code\v20_gui_report_results\ThermalResponseAnalysisSystem_v20_GUI功能运行结果总结报告_最终版.docx | .docx | 36531 | 2026-07-06T09:05:47+00:00 |
| 2096 | matlab_code\v20_gui_strict_results\data\Fig01_Boley_Parameter_Analysis_a1_x___eff__RSS_.csv | .csv | 105 | 2026-07-08T05:37:34.422351+00:00 |
| 2097 | matlab_code\v20_gui_strict_results\data\Fig01_Boley_Parameter_Analysis_a1_x___th__25_3s_classical_.csv | .csv | 105 | 2026-07-08T05:37:34.451353+00:00 |
| 2098 | matlab_code\v20_gui_strict_results\data\Fig01_Boley_Parameter_Analysis_a2_DAF__classical_.csv | .csv | 105 | 2026-07-08T05:37:36.846160+00:00 |
| 2099 | matlab_code\v20_gui_strict_results\data\Fig01_Boley_Parameter_Analysis_a2_DAF__effective_.csv | .csv | 105 | 2026-07-08T05:37:36.829151+00:00 |
| 2100 | matlab_code\v20_gui_strict_results\data\Fig01_Boley_Parameter_Analysis_data.mat | .mat | 891 | 2026-07-08T05:37:39.087234+00:00 |
| 2101 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a1_Al_6061.csv | .csv | 310 | 2026-07-08T05:37:43.560786+00:00 |
| 2102 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a1_Be_Cu.csv | .csv | 185 | 2026-07-08T05:37:43.562785+00:00 |
| 2103 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a1_CFRP.csv | .csv | 155 | 2026-07-08T05:37:43.554785+00:00 |
| 2104 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a1_x304SS.csv | .csv | 341 | 2026-07-08T05:37:43.564787+00:00 |
| 2105 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a2_Al_6061.csv | .csv | 233 | 2026-07-08T05:37:45.659353+00:00 |
| 2106 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a2_Be_Cu.csv | .csv | 170 | 2026-07-08T05:37:45.661352+00:00 |
| 2107 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a2_CFRP.csv | .csv | 125 | 2026-07-08T05:37:45.655352+00:00 |
| 2108 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a2_x304SS.csv | .csv | 159 | 2026-07-08T05:37:45.664353+00:00 |
| 2109 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a3_Al_6061.csv | .csv | 235 | 2026-07-08T05:37:47.782947+00:00 |
| 2110 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a3_Be_Cu.csv | .csv | 125 | 2026-07-08T05:37:47.785948+00:00 |
| 2111 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a3_CFRP.csv | .csv | 125 | 2026-07-08T05:37:47.778943+00:00 |
| 2112 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_a3_x304SS.csv | .csv | 159 | 2026-07-08T05:37:47.789947+00:00 |
| 2113 | matlab_code\v20_gui_strict_results\data\Fig02_Material_Property_Analysis_data.mat | .mat | 1149 | 2026-07-08T05:37:47.792949+00:00 |
| 2114 | matlab_code\v20_gui_strict_results\data\Fig03_Orbit_Comparison_Analysis_data.mat | .mat | 483 | 2026-07-08T05:37:55.980423+00:00 |
| 2115 | matlab_code\v20_gui_strict_results\data\Fig04_Gravity_Correction_Analysis_data.mat | .mat | 495 | 2026-07-08T05:38:03.766812+00:00 |
| 2116 | matlab_code\v20_gui_strict_results\data\Fig05_Separation_Metric_Comparison_data.mat | .mat | 527 | 2026-07-08T05:38:14.309471+00:00 |
| 2117 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_1.csv | .csv | 25 | 2026-07-08T05:38:20.088814+00:00 |
| 2118 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_10.csv | .csv | 25 | 2026-07-08T05:38:20.109841+00:00 |
| 2119 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_11.csv | .csv | 25 | 2026-07-08T05:38:20.111841+00:00 |
| 2120 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_12.csv | .csv | 45 | 2026-07-08T05:38:20.113843+00:00 |
| 2121 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_13.csv | .csv | 25 | 2026-07-08T05:38:20.115841+00:00 |
| 2122 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_14.csv | .csv | 25 | 2026-07-08T05:38:20.117844+00:00 |
| 2123 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_15.csv | .csv | 25 | 2026-07-08T05:38:20.119843+00:00 |
| 2124 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_16.csv | .csv | 45 | 2026-07-08T05:38:20.121845+00:00 |
| 2125 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_17.csv | .csv | 25 | 2026-07-08T05:38:20.123841+00:00 |
| 2126 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_18.csv | .csv | 25 | 2026-07-08T05:38:20.126842+00:00 |
| 2127 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_19.csv | .csv | 25 | 2026-07-08T05:38:20.127846+00:00 |
| 2128 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_2.csv | .csv | 25 | 2026-07-08T05:38:20.092815+00:00 |
| 2129 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_20.csv | .csv | 45 | 2026-07-08T05:38:20.130847+00:00 |
| 2130 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_21.csv | .csv | 24 | 2026-07-08T05:38:20.131848+00:00 |
| 2131 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_22.csv | .csv | 25 | 2026-07-08T05:38:20.133848+00:00 |
| 2132 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_23.csv | .csv | 25 | 2026-07-08T05:38:20.136847+00:00 |
| 2133 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_24.csv | .csv | 44 | 2026-07-08T05:38:20.138847+00:00 |
| 2134 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_25.csv | .csv | 25 | 2026-07-08T05:38:20.140848+00:00 |
| 2135 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_26.csv | .csv | 23 | 2026-07-08T05:38:20.143916+00:00 |
| 2136 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_27.csv | .csv | 25 | 2026-07-08T05:38:20.145916+00:00 |
| 2137 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_28.csv | .csv | 43 | 2026-07-08T05:38:20.147917+00:00 |
| 2138 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_29.csv | .csv | 25 | 2026-07-08T05:38:20.149915+00:00 |
| 2139 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_3.csv | .csv | 25 | 2026-07-08T05:38:20.094814+00:00 |
| 2140 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_30.csv | .csv | 25 | 2026-07-08T05:38:20.151915+00:00 |
| 2141 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_31.csv | .csv | 25 | 2026-07-08T05:38:20.153918+00:00 |
| 2142 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_32.csv | .csv | 45 | 2026-07-08T05:38:20.155916+00:00 |
| 2143 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_4.csv | .csv | 45 | 2026-07-08T05:38:20.097814+00:00 |
| 2144 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_5.csv | .csv | 25 | 2026-07-08T05:38:20.099814+00:00 |
| 2145 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_6.csv | .csv | 25 | 2026-07-08T05:38:20.102815+00:00 |
| 2146 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_7.csv | .csv | 25 | 2026-07-08T05:38:20.103822+00:00 |
| 2147 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_8.csv | .csv | 45 | 2026-07-08T05:38:20.105837+00:00 |
| 2148 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a2_line_9.csv | .csv | 25 | 2026-07-08T05:38:20.107841+00:00 |
| 2149 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_1.csv | .csv | 25 | 2026-07-08T05:38:22.002580+00:00 |
| 2150 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_10.csv | .csv | 25 | 2026-07-08T05:38:22.024270+00:00 |
| 2151 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_11.csv | .csv | 25 | 2026-07-08T05:38:22.026270+00:00 |
| 2152 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_12.csv | .csv | 45 | 2026-07-08T05:38:22.028270+00:00 |
| 2153 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_13.csv | .csv | 25 | 2026-07-08T05:38:22.030270+00:00 |
| 2154 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_14.csv | .csv | 25 | 2026-07-08T05:38:22.031272+00:00 |
| 2155 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_15.csv | .csv | 25 | 2026-07-08T05:38:22.033269+00:00 |
| 2156 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_16.csv | .csv | 45 | 2026-07-08T05:38:22.036270+00:00 |
| 2157 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_17.csv | .csv | 25 | 2026-07-08T05:38:22.038270+00:00 |
| 2158 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_18.csv | .csv | 25 | 2026-07-08T05:38:22.041269+00:00 |
| 2159 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_19.csv | .csv | 25 | 2026-07-08T05:38:22.043269+00:00 |
| 2160 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_2.csv | .csv | 25 | 2026-07-08T05:38:22.005580+00:00 |
| 2161 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_20.csv | .csv | 45 | 2026-07-08T05:38:22.045269+00:00 |
| 2162 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_21.csv | .csv | 25 | 2026-07-08T05:38:22.046271+00:00 |
| 2163 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_22.csv | .csv | 25 | 2026-07-08T05:38:22.048272+00:00 |
| 2164 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_23.csv | .csv | 25 | 2026-07-08T05:38:22.051274+00:00 |
| 2165 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_24.csv | .csv | 45 | 2026-07-08T05:38:22.053273+00:00 |
| 2166 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_25.csv | .csv | 25 | 2026-07-08T05:38:22.055273+00:00 |
| 2167 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_26.csv | .csv | 24 | 2026-07-08T05:38:22.056273+00:00 |
| 2168 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_27.csv | .csv | 25 | 2026-07-08T05:38:22.058274+00:00 |
| 2169 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_28.csv | .csv | 44 | 2026-07-08T05:38:22.060274+00:00 |
| 2170 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_29.csv | .csv | 24 | 2026-07-08T05:38:22.062273+00:00 |
| 2171 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_3.csv | .csv | 25 | 2026-07-08T05:38:22.008577+00:00 |
| 2172 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_30.csv | .csv | 25 | 2026-07-08T05:38:22.064273+00:00 |
| 2173 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_31.csv | .csv | 25 | 2026-07-08T05:38:22.066273+00:00 |
| 2174 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_32.csv | .csv | 44 | 2026-07-08T05:38:22.068274+00:00 |
| 2175 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_4.csv | .csv | 45 | 2026-07-08T05:38:22.011576+00:00 |
| 2176 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_5.csv | .csv | 25 | 2026-07-08T05:38:22.013576+00:00 |
| 2177 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_6.csv | .csv | 25 | 2026-07-08T05:38:22.016576+00:00 |
| 2178 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_7.csv | .csv | 25 | 2026-07-08T05:38:22.018744+00:00 |
| 2179 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_8.csv | .csv | 45 | 2026-07-08T05:38:22.020756+00:00 |
| 2180 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_a3_line_9.csv | .csv | 25 | 2026-07-08T05:38:22.022266+00:00 |
| 2181 | matlab_code\v20_gui_strict_results\data\Fig06_Parameter_Sensitivity_Analysis_data.mat | .mat | 1797 | 2026-07-08T05:38:22.070270+00:00 |
| 2182 | matlab_code\v20_gui_strict_results\data\Fig07_Computational_Performance_Analysis_a1_line_1.csv | .csv | 30 | 2026-07-08T05:38:27.317503+00:00 |
| 2183 | matlab_code\v20_gui_strict_results\data\Fig07_Computational_Performance_Analysis_a2_x__.csv | .csv | 289306 | 2026-07-08T05:38:29.752338+00:00 |
| 2184 | matlab_code\v20_gui_strict_results\data\Fig07_Computational_Performance_Analysis_a2_x_dT_dt_.csv | .csv | 333088 | 2026-07-08T05:38:29.741823+00:00 |
| 2185 | matlab_code\v20_gui_strict_results\data\Fig07_Computational_Performance_Analysis_a3_data1.csv | .csv | 134650 | 2026-07-08T05:38:31.975279+00:00 |
| 2186 | matlab_code\v20_gui_strict_results\data\Fig07_Computational_Performance_Analysis_data.mat | .mat | 170678 | 2026-07-08T05:38:31.990279+00:00 |
| 2187 | matlab_code\v20_gui_strict_results\data\Fig08_Escape_Time_Analysis_a1_t__esc_VsDamping.csv | .csv | 38 | 2026-07-08T05:38:39.477590+00:00 |
| 2188 | matlab_code\v20_gui_strict_results\data\Fig08_Escape_Time_Analysis_a1_t__esc_VsFlux.csv | .csv | 34 | 2026-07-08T05:38:39.479590+00:00 |
| 2189 | matlab_code\v20_gui_strict_results\data\Fig08_Escape_Time_Analysis_a2_line_1.csv | .csv | 147234 | 2026-07-08T05:38:41.601477+00:00 |
| 2190 | matlab_code\v20_gui_strict_results\data\Fig08_Escape_Time_Analysis_a3_line_1.csv | .csv | 147224 | 2026-07-08T05:38:43.497144+00:00 |
| 2191 | matlab_code\v20_gui_strict_results\data\Fig08_Escape_Time_Analysis_data.mat | .mat | 118909 | 2026-07-08T05:38:43.501144+00:00 |
| 2192 | matlab_code\v20_gui_strict_results\data\Fig09_Multi_Radiation_Source_Analysis_a1_x___.csv | .csv | 966 | 2026-07-08T05:38:47.644516+00:00 |
| 2193 | matlab_code\v20_gui_strict_results\data\Fig09_Multi_Radiation_Source_Analysis_a1_x_____LEO_.csv | .csv | 1097 | 2026-07-08T05:38:47.642517+00:00 |
| 2194 | matlab_code\v20_gui_strict_results\data\Fig09_Multi_Radiation_Source_Analysis_data.mat | .mat | 767 | 2026-07-08T05:38:51.732120+00:00 |
| 2195 | matlab_code\v20_gui_strict_results\data\Fig10_Composite_Material_Analysis_data.mat | .mat | 522 | 2026-07-08T05:38:58.841792+00:00 |
| 2196 | matlab_code\v20_gui_strict_results\data\Fig11_Hub_Beam_Coupling_Analysis_a2_line_1.csv | .csv | 123 | 2026-07-08T05:39:04.240541+00:00 |
| 2197 | matlab_code\v20_gui_strict_results\data\Fig11_Hub_Beam_Coupling_Analysis_a3_line_1.csv | .csv | 155 | 2026-07-08T05:39:05.935244+00:00 |
| 2198 | matlab_code\v20_gui_strict_results\data\Fig11_Hub_Beam_Coupling_Analysis_data.mat | .mat | 783 | 2026-07-08T05:39:05.937245+00:00 |
| 2199 | matlab_code\v20_gui_strict_results\debug_output2.txt | .txt | 9658 | 2026-07-08T05:23:58.608164+00:00 |
| 2200 | matlab_code\v20_gui_strict_results\debug_output3_captured.txt | .txt | 5064 | 2026-07-08T05:24:04.118291+00:00 |
| 2201 | matlab_code\v20_gui_strict_results\final_results.mat | .mat | 3435 | 2026-07-08T05:39:05.943244+00:00 |
| 2202 | matlab_code\v20_gui_strict_results\final_run_output.txt | .txt | 11594 | 2026-07-08T05:27:29.856178+00:00 |
| 2203 | matlab_code\v20_gui_strict_results\final_run_output_v2.txt | .txt | 11576 | 2026-07-08T05:39:11.564785+00:00 |
| 2204 | matlab_code\v20_gui_strict_results\GUI_Reproduction_Report.md | .md | 8299 | 2026-07-08T05:40:05.734633+00:00 |
| 2205 | matlab_code\v20_gui_strict_results\hub_fix_test.txt | .txt | 1050 | 2026-07-08T05:36:37.901121+00:00 |
| 2206 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_01_Boley_Parameter_Analysis.txt | .txt | 1017 | 2026-07-08T05:37:26.796601+00:00 |
| 2207 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_01_Boley_Parameter_Analysis_after.txt | .txt | 1290 | 2026-07-06T13:42:46.307868+00:00 |
| 2208 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_01_Boley_Parameter_Analysis_before.txt | .txt | 1291 | 2026-07-06T13:42:41.234240+00:00 |
| 2209 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_02_Material_Property_Analysis.txt | .txt | 1019 | 2026-07-08T05:37:39.137235+00:00 |
| 2210 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_02_Material_Property_Analysis_after.txt | .txt | 1292 | 2026-07-06T13:42:48.708506+00:00 |
| 2211 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_02_Material_Property_Analysis_before.txt | .txt | 1293 | 2026-07-06T13:42:46.354397+00:00 |
| 2212 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_03_Orbit_Comparison_Analysis.txt | .txt | 1018 | 2026-07-08T05:37:47.885030+00:00 |
| 2213 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_03_Orbit_Comparison_Analysis_after.txt | .txt | 1291 | 2026-07-06T13:42:50.863503+00:00 |
| 2214 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_03_Orbit_Comparison_Analysis_before.txt | .txt | 1292 | 2026-07-06T13:42:48.747509+00:00 |
| 2215 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_04_Gravity_Correction_Analysis.txt | .txt | 1020 | 2026-07-08T05:37:56.037424+00:00 |
| 2216 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_04_Gravity_Correction_Analysis_after.txt | .txt | 1293 | 2026-07-06T13:42:52.857192+00:00 |
| 2217 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_04_Gravity_Correction_Analysis_before.txt | .txt | 1294 | 2026-07-06T13:42:50.885503+00:00 |
| 2218 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_05_Separation_Metric_Comparison.txt | .txt | 1021 | 2026-07-08T05:38:03.844980+00:00 |
| 2219 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_05_Separation_Metric_Comparison_after.txt | .txt | 1294 | 2026-07-06T13:42:58.113891+00:00 |
| 2220 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_05_Separation_Metric_Comparison_before.txt | .txt | 1295 | 2026-07-06T13:42:52.893628+00:00 |
| 2221 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_06_Parameter_Sensitivity_Analysis.txt | .txt | 1023 | 2026-07-08T05:38:14.351437+00:00 |
| 2222 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_06_Parameter_Sensitivity_Analysis_after.txt | .txt | 1296 | 2026-07-06T13:43:00.070690+00:00 |
| 2223 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_06_Parameter_Sensitivity_Analysis_before.txt | .txt | 1297 | 2026-07-06T13:42:58.139740+00:00 |
| 2224 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_07_Computational_Performance_Analysis.txt | .txt | 1027 | 2026-07-08T05:38:22.122981+00:00 |
| 2225 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_07_Computational_Performance_Analysis_after.txt | .txt | 1300 | 2026-07-06T13:43:02.844440+00:00 |
| 2226 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_07_Computational_Performance_Analysis_before.txt | .txt | 1301 | 2026-07-06T13:43:00.096690+00:00 |
| 2227 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_08_Escape_Time_Analysis.txt | .txt | 1013 | 2026-07-08T05:38:32.037669+00:00 |
| 2228 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_08_Escape_Time_Analysis_after.txt | .txt | 1286 | 2026-07-06T13:43:07.749830+00:00 |
| 2229 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_08_Escape_Time_Analysis_before.txt | .txt | 1287 | 2026-07-06T13:43:02.871445+00:00 |
| 2230 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_09_Multi_Radiation_Source_Analysis.txt | .txt | 1024 | 2026-07-08T05:38:43.567146+00:00 |
| 2231 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_09_Multi_Radiation_Source_Analysis_after.txt | .txt | 1297 | 2026-07-06T13:43:09.682823+00:00 |
| 2232 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_09_Multi_Radiation_Source_Analysis_before.txt | .txt | 1298 | 2026-07-06T13:43:07.774825+00:00 |
| 2233 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_10_Composite_Material_Analysis.txt | .txt | 1020 | 2026-07-08T05:38:51.782114+00:00 |
| 2234 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_10_Composite_Material_Analysis_after.txt | .txt | 1293 | 2026-07-06T13:43:11.530347+00:00 |
| 2235 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_10_Composite_Material_Analysis_before.txt | .txt | 1294 | 2026-07-06T13:43:09.713823+00:00 |
| 2236 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_11_Hub_Beam_Coupling_Analysis.txt | .txt | 1019 | 2026-07-08T05:38:58.887792+00:00 |
| 2237 | matlab_code\v20_gui_strict_results\parameter_snapshots\snap_11_Hub_Beam_Coupling_Analysis_before.txt | .txt | 1293 | 2026-07-06T13:43:11.556379+00:00 |
| 2238 | matlab_code\v20_gui_strict_results\report_gen_final.txt | .txt | 4650 | 2026-07-08T05:33:31.564156+00:00 |
| 2239 | matlab_code\v20_gui_strict_results\report_gen_final_v2.txt | .txt | 4650 | 2026-07-08T05:40:09.140522+00:00 |
| 2240 | matlab_code\v20_gui_strict_results\report_gen_output.txt | .txt | 604 | 2026-07-08T05:28:42.754263+00:00 |
| 2241 | matlab_code\v20_gui_strict_results\report_gen_output2.txt | .txt | 635 | 2026-07-08T05:29:24.131800+00:00 |
| 2242 | matlab_code\v20_gui_strict_results\report_gen_output3.txt | .txt | 565 | 2026-07-08T05:31:13.420866+00:00 |
| 2243 | matlab_code\v20_gui_strict_results\run_log.txt | .txt | 16173 | 2026-07-06T13:40:34.834293+00:00 |
| 2244 | matlab_code\v20_gui_strict_results\run_log_fixed.txt | .txt | 9380 | 2026-07-06T13:43:11.657383+00:00 |
| 2245 | matlab_code\v20_gui_strict_results\run_summary.mat | .mat | 2166 | 2026-07-06T13:40:34.830290+00:00 |
| 2246 | matlab_code\v20_selected_results\build_final_docx.m | .m | 9088 | 2026-07-06T08:19:07.515536+00:00 |
| 2247 | matlab_code\v20_selected_results\run_log.txt | .txt | 4111 | 2026-07-06T06:08:35.139514+00:00 |
| 2248 | matlab_code\v20_selected_results\V20指定功能结果详细总结报告.docx | .docx | 397054 | 2026-07-06T06:34:02.452990+00:00 |
| 2249 | matlab_code\v20_selected_results\V20指定功能结果详细总结报告.md | .md | 23224 | 2026-07-06T06:25:32.116037+00:00 |
| 2250 | matlab_code\v20_selected_results\V20指定功能结果详细总结报告_终稿.docx | .docx | 382382 | 2026-07-06T08:32:13+00:00 |
| 2251 | matlab_code\v20_selected_results\V20指定功能结果详细总结报告_终稿.md | .md | 30452 | 2026-07-06T06:53:30.980113+00:00 |
| 2252 | matlab_code\v20_selected_results\V20指定功能结果详细总结报告_论文化版.md | .md | 27999 | 2026-07-06T06:32:08.343410+00:00 |
| 2253 | matlab_code\v20_selected_results\结果可信度评价表.md | .md | 7719 | 2026-07-06T06:20:52.310356+00:00 |
| 2254 | matlab_code\v20_theory_review\ThermalResponseAnalysisSystem_v20_指定功能理论分析与代码勘察报告.md | .md | 25208 | 2026-07-06T08:44:02.983160+00:00 |
| 2255 | matlab_code\v22_final_test_log.txt | .txt | 1354 | 2026-07-13T05:45:31.702425+00:00 |
| 2256 | matlab_code\v22_verified_delivery\audit\function_inventory.csv | .csv | 3821 | 2026-07-17T06:06:08.171462+00:00 |
| 2257 | matlab_code\v22_verified_delivery\audit\theory_equation_map.md | .md | 5784 | 2026-07-17T06:06:08.173962+00:00 |
| 2258 | matlab_code\v22_verified_delivery\docs\CHANGELOG_v22_verified.md | .md | 5580 | 2026-07-17T06:06:08.209703+00:00 |
| 2259 | matlab_code\v22_verified_delivery\docs\Composite_Active_Function_Audit_v24.md | .md | 2825 | 2026-07-17T06:06:08.213206+00:00 |
| 2260 | matlab_code\v22_verified_delivery\docs\Composite_CLT_Validation_v24.md | .md | 4908 | 2026-07-17T06:06:08.215784+00:00 |
| 2261 | matlab_code\v22_verified_delivery\docs\escape_literature_to_code_matrix.md | .md | 15111 | 2026-07-17T06:06:08.230734+00:00 |
| 2262 | matlab_code\v22_verified_delivery\docs\escape_module_audit.md | .md | 12028 | 2026-07-17T06:06:08.241233+00:00 |
| 2263 | matlab_code\v22_verified_delivery\docs\escape_path_conflict_report.txt | .txt | 10749 | 2026-07-17T06:06:08.253759+00:00 |
| 2264 | matlab_code\v22_verified_delivery\docs\escape_refactor_summary_v24.md | .md | 7134 | 2026-07-17T06:06:08.263760+00:00 |
| 2265 | matlab_code\v22_verified_delivery\docs\HubBeam_Active_Function_Audit_v24.md | .md | 2927 | 2026-07-17T06:06:08.219210+00:00 |
| 2266 | matlab_code\v22_verified_delivery\docs\HubBeam_Model_Derivation_v24.md | .md | 5054 | 2026-07-17T06:06:08.222224+00:00 |
| 2267 | matlab_code\v22_verified_delivery\docs\separation_module_audit.md | .md | 3536 | 2026-07-17T06:06:08.266260+00:00 |
| 2268 | matlab_code\v22_verified_delivery\docs\UNRESOLVED_ISSUES.md | .md | 3971 | 2026-07-17T06:06:08.225733+00:00 |
| 2269 | matlab_code\v22_verified_delivery\docs\VALIDATION_REPORT_v22_verified.md | .md | 7668 | 2026-07-17T06:06:08.228233+00:00 |
| 2270 | matlab_code\v22_verified_delivery\results\v22_verified\boley\audit_boley_module.md | .md | 3189 | 2026-07-17T07:03:30.729844+00:00 |
| 2271 | matlab_code\v22_verified_delivery\results\v22_verified\boley\boley_consistency_check.md | .md | 3812 | 2026-07-17T07:03:30.728344+00:00 |
| 2272 | matlab_code\v22_verified_delivery\results\v22_verified\boley\CHANGELOG_boley.md | .md | 1951 | 2026-07-17T07:03:30.728843+00:00 |
| 2273 | matlab_code\v22_verified_delivery\results\v22_verified\material\audit_material_module.md | .md | 1317 | 2026-07-17T07:11:42.373686+00:00 |
| 2274 | matlab_code\v22_verified_delivery\results\v22_verified\material\CHANGELOG_material.md | .md | 1770 | 2026-07-17T07:11:42.374685+00:00 |
| 2275 | matlab_code\v22_verified_delivery\src\boley\compute_boley_scan_v24.m | .m | 7108 | 2026-07-17T07:03:30.696769+00:00 |
| 2276 | matlab_code\v22_verified_delivery\src\boley\plot_boley_sci_v24.m | .m | 9304 | 2026-07-17T07:03:30.698279+00:00 |
| 2277 | matlab_code\v22_verified_delivery\src\common\parse_numeric_vector3.m | .m | 1865 | 2026-07-17T06:06:08.062199+00:00 |
| 2278 | matlab_code\v22_verified_delivery\src\common\unified_result_structure.m | .m | 6649 | 2026-07-17T06:06:08.062199+00:00 |
| 2279 | matlab_code\v22_verified_delivery\src\composite\composite_material_database_v24.m | .m | 10261 | 2026-07-17T06:06:08.064722+00:00 |
| 2280 | matlab_code\v22_verified_delivery\src\composite\compute_composite_clt_v24.m | .m | 9467 | 2026-07-17T06:06:08.067222+00:00 |
| 2281 | matlab_code\v22_verified_delivery\src\composite\laminate_CLT_v24.m | .m | 13177 | 2026-07-17T06:06:08.065721+00:00 |
| 2282 | matlab_code\v22_verified_delivery\src\escape\build_escape_result_table_v24.m | .m | 8808 | 2026-07-17T06:06:08.086763+00:00 |
| 2283 | matlab_code\v22_verified_delivery\src\escape\classify_amplitude_regime_v24.m | .m | 8265 | 2026-07-17T06:06:08.078233+00:00 |
| 2284 | matlab_code\v22_verified_delivery\src\escape\compute_escape_analysis_v24.m | .m | 17007 | 2026-07-17T06:06:08.073722+00:00 |
| 2285 | matlab_code\v22_verified_delivery\src\escape\compute_linear_stability_v24.m | .m | 9773 | 2026-07-17T06:06:08.081249+00:00 |
| 2286 | matlab_code\v22_verified_delivery\src\escape\detect_change_point_v24.m | .m | 8863 | 2026-07-17T06:06:08.071222+00:00 |
| 2287 | matlab_code\v22_verified_delivery\src\escape\detect_engineering_event_v24.m | .m | 6184 | 2026-07-17T06:06:08.080243+00:00 |
| 2288 | matlab_code\v22_verified_delivery\src\escape\escape_callback_v24.m | .m | 9565 | 2026-07-17T06:06:08.075223+00:00 |
| 2289 | matlab_code\v22_verified_delivery\src\escape\estimate_growth_rate_robust_v24.m | .m | 10962 | 2026-07-17T06:06:08.076221+00:00 |
| 2290 | matlab_code\v22_verified_delivery\src\escape\extract_cycle_amplitude_v24.m | .m | 6277 | 2026-07-17T06:06:08.069722+00:00 |
| 2291 | matlab_code\v22_verified_delivery\src\escape\run_escape_parameter_sweep_v24.m | .m | 8398 | 2026-07-17T06:06:08.082253+00:00 |
| 2292 | matlab_code\v22_verified_delivery\src\escape\validate_escape_numerics_v24.m | .m | 9104 | 2026-07-17T06:06:08.072222+00:00 |
| 2293 | matlab_code\v22_verified_delivery\src\hub\compute_hub_beam_v24.m | .m | 12838 | 2026-07-17T06:06:08.090263+00:00 |
| 2294 | matlab_code\v22_verified_delivery\src\hub\jiang2025_hub_sada_dataset.m | .m | 5178 | 2026-07-17T06:06:08.089264+00:00 |
| 2295 | matlab_code\v22_verified_delivery\src\material\compute_material_analysis_v24.m | .m | 11134 | 2026-07-17T07:11:42.338151+00:00 |
| 2296 | matlab_code\v22_verified_delivery\src\material\plot_material_sci_v24.m | .m | 11103 | 2026-07-17T07:11:42.342149+00:00 |
| 2297 | matlab_code\v22_verified_delivery\tests\test_CLT_core_v24.m | .m | 5956 | 2026-07-17T06:06:08.127298+00:00 |
| 2298 | matlab_code\v22_verified_delivery\tests\test_cycle_amplitude_v24.m | .m | 2387 | 2026-07-17T06:06:08.129798+00:00 |
| 2299 | matlab_code\v22_verified_delivery\tests\test_growth_rate_v24.m | .m | 5585 | 2026-07-17T06:06:08.133298+00:00 |
| 2300 | matlab_code\v22_verified_delivery\tests\test_hub_beam_core_v24.m | .m | 4720 | 2026-07-17T06:06:08.136798+00:00 |
| 2301 | matlab_code\v22_verified_delivery\ThermalResponseAnalysisSystem_v22_verified.m | .m | 213811 | 2026-07-17T07:11:42.313118+00:00 |
| 2302 | matlab_code\v22_verified_delivery\validation_cases\case_template.m | .m | 3000 | 2026-07-17T06:06:08.301284+00:00 |
| 2303 | matlab_code\validate_and_complete_params_v21.m | .m | 5033 | 2026-07-12T04:48:01.610916+00:00 |
| 2304 | matlab_code\validate_and_normalize_params_v22.m | .m | 4138 | 2026-07-13T03:59:20.858519+00:00 |
| 2305 | matlab_code\validate_tiv_innovations.m | .m | 2990 | 2026-07-22T11:19:50.632192+00:00 |
| 2306 | matlab_code\validation_cases\case_template.m | .m | 3000 | 2026-07-17T05:58:53.608173+00:00 |
| 2307 | matlab_code\validation_console_log.txt | .txt | 2192 | 2026-07-12T05:48:30.622016+00:00 |
| 2308 | matlab_code\VALIDATION_REPORT_v21.md | .md | 4091 | 2026-07-12T05:49:16.074812+00:00 |
| 2309 | matlab_code\VALIDATION_REPORT_v22.md | .md | 4945 | 2026-07-13T05:54:44.026373+00:00 |
| 2310 | matlab_code\validation_results_v20\00_environment\env_check.m | .m | 2266 | 2026-07-10T03:25:32.631029+00:00 |
| 2311 | matlab_code\validation_results_v20\00_environment\matlab_validation_log.txt | .txt | 6935 | 2026-07-10T03:26:38.562310+00:00 |
| 2312 | matlab_code\validation_results_v20\00_environment\validation_log_v2.txt | .txt | 1613 | 2026-07-10T03:46:11.699327+00:00 |
| 2313 | matlab_code\validation_results_v20\01_gui_overview\GUI_info.txt | .txt | 84 | 2026-07-10T03:48:36.810898+00:00 |
| 2314 | matlab_code\validation_results_v20\02_boley_analysis\Boley_analysis.pdf | .pdf | 36136 | 2026-07-10T03:45:32.963135+00:00 |
| 2315 | matlab_code\validation_results_v20\03_material_analysis\Material_analysis.pdf | .pdf | 45152 | 2026-07-10T03:45:36.626267+00:00 |
| 2316 | matlab_code\validation_results_v20\04_orbit_comparison\Orbit_comparison.pdf | .pdf | 44221 | 2026-07-10T03:45:40.924918+00:00 |
| 2317 | matlab_code\validation_results_v20\05_gravity_correction\Gravity_correction.pdf | .pdf | 36499 | 2026-07-10T03:45:43.963195+00:00 |
| 2318 | matlab_code\validation_results_v20\06_separation_metrics\Separation_metrics.pdf | .pdf | 354917 | 2026-07-10T03:45:46.421246+00:00 |
| 2319 | matlab_code\validation_results_v20\07_sensitivity_analysis\Sensitivity_analysis.pdf | .pdf | 42919 | 2026-07-10T03:45:49.952358+00:00 |
| 2320 | matlab_code\validation_results_v20\08_performance_analysis\Performance.pdf | .pdf | 86790 | 2026-07-10T03:45:54.101909+00:00 |
| 2321 | matlab_code\validation_results_v20\09_escape_time\Escape_time.pdf | .pdf | 547492 | 2026-07-10T03:45:56.697654+00:00 |
| 2322 | matlab_code\validation_results_v20\10_multi_radiation\Multi_radiation.pdf | .pdf | 41977 | 2026-07-10T03:46:01.007116+00:00 |
| 2323 | matlab_code\validation_results_v20\11_composite_material\Composite.pdf | .pdf | 45866 | 2026-07-10T03:46:04.498716+00:00 |
| 2324 | matlab_code\validation_results_v20\12_hub_beam_coupling\Hub_beam.pdf | .pdf | 86140 | 2026-07-10T03:46:08.818845+00:00 |
| 2325 | matlab_code\validation_results_v20\14_data\baseline_parameters.csv | .csv | 851 | 2026-07-10T03:52:28.530088+00:00 |
| 2326 | matlab_code\validation_results_v20\15_final_report\ThermalResponseAnalysisSystem_v20_完整验证报告.docx | .docx | 46109 | 2026-07-10T08:44:45.703528+00:00 |
| 2327 | matlab_code\validation_results_v20\15_final_report\ThermalResponseAnalysisSystem_v20_完整验证报告.md | .md | 22938 | 2026-07-14T09:32:52.294634+00:00 |
| 2328 | matlab_code\validation_results_v20\15_final_report\ThermalResponseAnalysisSystem_v20_结果索引.csv | .csv | 1933 | 2026-07-10T03:51:41.610319+00:00 |
| 2329 | matlab_code\validation_results_v20\comprehensive_test.m | .m | 48033 | 2026-07-10T03:38:41.112401+00:00 |
| 2330 | matlab_code\validation_results_v20\comprehensive_test_v2.m | .m | 28993 | 2026-07-10T03:44:54.017683+00:00 |
| 2331 | matlab_code\validation_results_v20\generate_docx_report.m | .m | 8657 | 2026-07-10T08:12:59.660424+00:00 |
| 2332 | matlab_code\validation_results_v20\gui_launch_test.m | .m | 2862 | 2026-07-10T03:48:07.387908+00:00 |
| 2333 | matlab_code\verify_all_innovations.m | .m | 8056 | 2026-07-23T14:39:04.791597+00:00 |
| 2334 | matlab_code\verify_blank_v28.m | .m | 1643 | 2026-07-20T13:39:19.864546+00:00 |
| 2335 | matlab_code\verify_boley_final.m | .m | 1730 | 2026-07-20T09:26:11.880985+00:00 |
| 2336 | matlab_code\verify_boley_runtime.m | .m | 1910 | 2026-07-19T17:16:06.267476+00:00 |
| 2337 | matlab_code\verify_boley_v22.m | .m | 12731 | 2026-07-19T08:59:46.680999+00:00 |
| 2338 | matlab_code\verify_boley_v25.m | .m | 2957 | 2026-07-19T16:59:15.562321+00:00 |
| 2339 | matlab_code\verify_escape_time_detailed.m | .m | 8979 | 2026-07-04T16:03:17.149724+00:00 |
| 2340 | matlab_code\verify_figd.m | .m | 1289 | 2026-07-19T17:23:15.350798+00:00 |
| 2341 | matlab_code\verify_growth_v24.m | .m | 1869 | 2026-07-19T14:49:59.888121+00:00 |
| 2342 | matlab_code\verify_gui_v22.m | .m | 17051 | 2026-07-19T08:43:11.621773+00:00 |
| 2343 | matlab_code\verify_hub_v24.m | .m | 2150 | 2026-07-19T15:35:37.031973+00:00 |
| 2344 | matlab_code\verify_p0.m | .m | 2412 | 2026-07-19T08:19:13.952928+00:00 |
| 2345 | matlab_code\verify_sens_v24.m | .m | 1791 | 2026-07-19T14:29:16.461528+00:00 |
| 2346 | matlab_code\verify_sep_v24.m | .m | 2143 | 2026-07-19T13:50:31.231102+00:00 |
| 2347 | matlab_code\verify_table_v25.m | .m | 1333 | 2026-07-19T22:07:21.288059+00:00 |
| 2348 | matlab_code\verify_v21_load.m | .m | 2056 | 2026-07-11T04:37:48.886043+00:00 |
| 2349 | matlab_code\verify_v21_wiring.m | .m | 3784 | 2026-07-11T15:39:33.595740+00:00 |
| 2350 | matlab_code\wire_v21_functions.m | .m | 6374 | 2026-07-11T15:33:14.445797+00:00 |
| 2351 | matlab_code\新建 文本文档.txt | .txt | 0 | 2026-07-19T04:19:50.032945+00:00 |
| 2352 | results\1D\1D_literature_comparison.md | .md | 1554 | 2026-07-01T03:43:48.743722+00:00 |
| 2353 | results\1D\1D_supplementary_comparison.md | .md | 1834 | 2026-07-01T05:37:37.535092+00:00 |
| 2354 | results\2D_debug\iter_001\debug_data.csv | .csv | 168373 | 2026-06-27T09:32:32.146506+00:00 |
| 2355 | results\2D_debug\iter_001\summary_report.txt | .txt | 2168 | 2026-06-27T09:32:32.157516+00:00 |
| 2356 | results\2D_debug\iter_002\debug_data.csv | .csv | 298197 | 2026-06-27T09:36:02.851541+00:00 |
| 2357 | results\2D_debug\iter_002\summary_report.txt | .txt | 1869 | 2026-06-27T09:36:02.865096+00:00 |
| 2358 | results\2D_debug\iter_003\debug_data.csv | .csv | 298197 | 2026-06-27T09:37:03.492372+00:00 |
| 2359 | results\2D_debug\iter_003\summary_report.txt | .txt | 1869 | 2026-06-27T09:37:03.511175+00:00 |
| 2360 | results\2D_debug\iter_004\debug_data.csv | .csv | 298197 | 2026-06-27T09:41:57.814631+00:00 |
| 2361 | results\2D_debug\iter_004\summary_report.txt | .txt | 1869 | 2026-06-27T09:41:57.831638+00:00 |
| 2362 | results\2D_debug\iter_005\debug_data.csv | .csv | 297151 | 2026-06-27T09:43:58.883774+00:00 |
| 2363 | results\2D_debug\iter_005\summary_report.txt | .txt | 1870 | 2026-06-27T09:43:58.897406+00:00 |
| 2364 | results\2D_debug\iter_006\debug_data.csv | .csv | 297151 | 2026-06-27T09:44:33.978995+00:00 |
| 2365 | results\2D_debug\iter_006\summary_report.txt | .txt | 1870 | 2026-06-27T09:44:33.993512+00:00 |
| 2366 | results\2D_debug\iter_007\debug_data.csv | .csv | 800971 | 2026-06-27T09:58:20.950299+00:00 |
| 2367 | results\2D_debug\iter_007\summary_report.txt | .txt | 1864 | 2026-06-27T09:58:20.962060+00:00 |
| 2368 | results\2D_debug\iter_008\debug_data.csv | .csv | 800971 | 2026-06-27T09:59:30.547022+00:00 |
| 2369 | results\2D_debug\iter_008\summary_report.txt | .txt | 1864 | 2026-06-27T09:59:30.558022+00:00 |
| 2370 | results\2D_debug\iter_009\debug_data.csv | .csv | 800971 | 2026-06-27T10:00:03.943537+00:00 |
| 2371 | results\2D_debug\iter_009\summary_report.txt | .txt | 1864 | 2026-06-27T10:00:03.957304+00:00 |
| 2372 | results\2D_debug\iter_01\summary_report.txt | .txt | 1502 | 2026-06-27T09:28:52.117198+00:00 |
| 2373 | results\2D_debug\iter_010\debug_data.csv | .csv | 800971 | 2026-06-27T10:38:30.919385+00:00 |
| 2374 | results\2D_debug\iter_010\summary_report.txt | .txt | 1864 | 2026-06-27T10:38:30.933908+00:00 |
| 2375 | results\2D_debug\iter_011\debug_data.csv | .csv | 800971 | 2026-06-27T15:01:46.068377+00:00 |
| 2376 | results\2D_debug\iter_011\summary_report.txt | .txt | 1867 | 2026-06-27T15:01:46.082969+00:00 |
| 2377 | results\2D_debug\iter_012\debug_data.csv | .csv | 800971 | 2026-06-27T15:01:54.411182+00:00 |
| 2378 | results\2D_debug\iter_012\summary_report.txt | .txt | 1867 | 2026-06-27T15:01:54.416199+00:00 |
| 2379 | results\2D_debug\iter_013\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:02.223695+00:00 |
| 2380 | results\2D_debug\iter_013\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:02.231209+00:00 |
| 2381 | results\2D_debug\iter_014\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:10.117658+00:00 |
| 2382 | results\2D_debug\iter_014\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:10.124668+00:00 |
| 2383 | results\2D_debug\iter_015\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:18.638004+00:00 |
| 2384 | results\2D_debug\iter_015\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:18.657317+00:00 |
| 2385 | results\2D_debug\iter_016\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:27.394727+00:00 |
| 2386 | results\2D_debug\iter_016\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:27.399237+00:00 |
| 2387 | results\2D_debug\iter_017\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:36.416689+00:00 |
| 2388 | results\2D_debug\iter_017\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:36.421384+00:00 |
| 2389 | results\2D_debug\iter_018\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:45.807964+00:00 |
| 2390 | results\2D_debug\iter_018\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:45.812465+00:00 |
| 2391 | results\2D_debug\iter_019\debug_data.csv | .csv | 800971 | 2026-06-27T15:02:54.901352+00:00 |
| 2392 | results\2D_debug\iter_019\summary_report.txt | .txt | 1867 | 2026-06-27T15:02:54.906363+00:00 |
| 2393 | results\2D_debug\iter_020\debug_data.csv | .csv | 800971 | 2026-06-27T15:03:03.844017+00:00 |
| 2394 | results\2D_debug\iter_020\summary_report.txt | .txt | 1867 | 2026-06-27T15:03:03.847381+00:00 |
| 2395 | results\2D_GUI_display_validation\iter_001\07_data_preview.csv | .csv | 165095 | 2026-06-28T04:24:32.884127+00:00 |
| 2396 | results\2D_GUI_display_validation\iter_001\08_validation_report.txt | .txt | 1364 | 2026-06-28T04:24:32.901142+00:00 |
| 2397 | results\2D_GUI_display_validation\iter_002\07_data_preview.csv | .csv | 165095 | 2026-06-28T04:26:45.211071+00:00 |
| 2398 | results\2D_GUI_display_validation\iter_002\08_validation_report.txt | .txt | 1364 | 2026-06-28T04:26:45.222572+00:00 |
| 2399 | results\2D_GUI_display_validation\iter_003\07_data_preview.csv | .csv | 165095 | 2026-06-28T05:02:27.827289+00:00 |
| 2400 | results\2D_GUI_display_validation\iter_003\08_validation_report.txt | .txt | 1364 | 2026-06-28T05:02:27.841795+00:00 |
| 2401 | results\2D_GUI_display_validation\iter_004\07_data_preview.csv | .csv | 165095 | 2026-06-28T05:17:36.449913+00:00 |
| 2402 | results\2D_GUI_display_validation\iter_004\08_validation_report.txt | .txt | 1364 | 2026-06-28T05:17:36.465703+00:00 |
| 2403 | results\2D_GUI_display_validation\iter_005\07_data_preview.csv | .csv | 165095 | 2026-06-28T05:33:13.419132+00:00 |
| 2404 | results\2D_GUI_display_validation\iter_005\08_validation_report.txt | .txt | 1364 | 2026-06-28T05:33:13.431642+00:00 |
| 2405 | results\2D_GUI_feature_gallery\iter_001\00_run_log.txt | .txt | 68 | 2026-06-27T16:30:33.177229+00:00 |
| 2406 | results\2D_GUI_feature_gallery\iter_002\00_run_log.txt | .txt | 68 | 2026-06-27T16:33:36.292799+00:00 |
| 2407 | results\2D_GUI_feature_gallery\iter_003\00_run_log.txt | .txt | 68 | 2026-06-27T16:36:30.815011+00:00 |
| 2408 | results\2D_GUI_feature_gallery\iter_003\13_data_table_preview.csv | .csv | 123652 | 2026-06-27T16:36:50.341716+00:00 |
| 2409 | results\2D_GUI_feature_gallery\iter_003\14_validation_report.txt | .txt | 1867 | 2026-06-27T16:36:50.348716+00:00 |
| 2410 | results\2D_GUI_feature_gallery\iter_004\00_run_log.txt | .txt | 68 | 2026-06-27T16:45:42.884189+00:00 |
| 2411 | results\2D_GUI_feature_gallery\iter_004\13_data_table_preview.csv | .csv | 123652 | 2026-06-27T16:46:10.143212+00:00 |
| 2412 | results\2D_GUI_feature_gallery\iter_004\14_validation_report.txt | .txt | 1867 | 2026-06-27T16:46:10.159240+00:00 |
| 2413 | results\2D_gui_案例分析对比\literature_comparison_report.md | .md | 1793 | 2026-06-28T10:21:46.989118+00:00 |
| 2414 | results\2D_gui_案例分析对比\案例分析结果对比.md | .md | 4148 | 2026-06-28T10:21:46.994118+00:00 |
| 2415 | results\2D_plate\summary.csv | .csv | 271 | 2026-06-27T06:12:17.754740+00:00 |
| 2416 | results\2D_plate\summary_report.txt | .txt | 273 | 2026-07-03T08:21:44.159849+00:00 |
| 2417 | results\2D_plate\time_series.csv | .csv | 91976 | 2026-07-03T08:21:44.157848+00:00 |
| 2418 | results\2D_plate_test\summary_report.txt | .txt | 274 | 2026-06-27T14:01:06.285525+00:00 |
| 2419 | results\2D_plate_test\time_series.csv | .csv | 90687 | 2026-06-27T14:01:06.281515+00:00 |
| 2420 | results\auto_case_001\iter_001\exported_data.txt | .txt | 579013 | 2026-07-01T07:35:21.132414+00:00 |
| 2421 | results\auto_case_001\iter_001\input_parameters.json | .json | 548 | 2026-07-01T07:35:18.705428+00:00 |
| 2422 | results\auto_case_001\iter_001\validation_report.txt | .txt | 912 | 2026-07-01T07:35:25.234031+00:00 |
| 2423 | results\auto_case_002\iter_001\exported_data.txt | .txt | 355673 | 2026-07-01T07:35:47.332871+00:00 |
| 2424 | results\auto_case_002\iter_001\input_parameters.json | .json | 539 | 2026-07-01T07:35:45.694675+00:00 |
| 2425 | results\auto_case_002\iter_001\validation_report.txt | .txt | 968 | 2026-07-01T07:35:51.061661+00:00 |
| 2426 | results\auto_case_003\iter_001\exported_data.txt | .txt | 1290301 | 2026-07-01T07:35:53.404819+00:00 |
| 2427 | results\auto_case_003\iter_001\input_parameters.json | .json | 537 | 2026-07-01T07:35:51.212393+00:00 |
| 2428 | results\auto_case_003\iter_001\validation_report.txt | .txt | 1175 | 2026-07-01T07:35:57.956149+00:00 |
| 2429 | results\Claude对比分析\audit_tables\Table1_报告对比表.csv | .csv | 1115 | 2026-07-05T10:40:20.186266+00:00 |
| 2430 | results\Claude对比分析\audit_tables\Table2_参数核查表.csv | .csv | 1291 | 2026-07-05T10:40:20.222477+00:00 |
| 2431 | results\Claude对比分析\audit_tables\Table3_指标分层表.csv | .csv | 1083 | 2026-07-05T10:40:20.255480+00:00 |
| 2432 | results\Claude对比分析\audit_tables\Table4_eta核查表.csv | .csv | 512 | 2026-07-05T10:40:20.274075+00:00 |
| 2433 | results\Claude对比分析\audit_tables\Table5_图表来源表.csv | .csv | 1717 | 2026-07-05T10:40:20.329075+00:00 |
| 2434 | results\Claude对比分析\audit_tables\Table6_地面在轨修正系数.csv | .csv | 386 | 2026-07-05T10:40:20.337075+00:00 |
| 2435 | results\Claude对比分析\audit_tables\Table7_文献支撑矩阵.csv | .csv | 1012 | 2026-07-05T10:40:20.341075+00:00 |
| 2436 | results\Claude对比分析\audit_tables\Table8_待回查问题.csv | .csv | 839 | 2026-07-05T10:40:20.344074+00:00 |
| 2437 | results\Claude对比分析\check_output\corrected_scripts\audit_all_figures.m | .m | 19348 | 2026-07-06T02:06:05.525990+00:00 |
| 2438 | results\Claude对比分析\check_output\docs\实验数据图片正确性检查与修正总结报告.docx | .docx | 21775 | 2026-07-06T02:06:32.017305+00:00 |
| 2439 | results\Claude对比分析\check_output\docs\最终自检报告.md | .md | 628 | 2026-07-06T02:06:32.194005+00:00 |
| 2440 | results\Claude对比分析\check_output\tables\修正记录表.xlsx | .xlsx | 4774 | 2026-07-06T02:06:26.650843+00:00 |
| 2441 | results\Claude对比分析\check_output\tables\图源说明表.xlsx | .xlsx | 9411 | 2026-07-06T02:06:26.628844+00:00 |
| 2442 | results\Claude对比分析\check_output\tables\图片正确性检查表.xlsx | .xlsx | 13120 | 2026-07-06T02:06:26.592254+00:00 |
| 2443 | results\Claude对比分析\check_output\tables\待人工复核清单.xlsx | .xlsx | 3508 | 2026-07-06T02:06:32.183063+00:00 |
| 2444 | results\Claude对比分析\check_output\tables\文件索引表.xlsx | .xlsx | 23261 | 2026-07-06T02:06:26.436333+00:00 |
| 2445 | results\Claude对比分析\check_tables\Table1_报告对比表.csv | .csv | 1115 | 2026-07-05T13:54:59.212409+00:00 |
| 2446 | results\Claude对比分析\check_tables\Table2_参数核查表.csv | .csv | 1291 | 2026-07-05T13:54:59.218410+00:00 |
| 2447 | results\Claude对比分析\check_tables\Table3_指标分层表.csv | .csv | 1083 | 2026-07-05T13:54:59.224410+00:00 |
| 2448 | results\Claude对比分析\check_tables\Table4_eta核查表.csv | .csv | 512 | 2026-07-05T13:54:59.234409+00:00 |
| 2449 | results\Claude对比分析\check_tables\Table5_图表来源表.csv | .csv | 1717 | 2026-07-05T13:54:59.241409+00:00 |
| 2450 | results\Claude对比分析\check_tables\Table6_地面在轨修正系数.csv | .csv | 386 | 2026-07-05T13:54:59.249409+00:00 |
| 2451 | results\Claude对比分析\check_tables\Table7_文献支撑矩阵.csv | .csv | 1012 | 2026-07-05T13:54:59.256409+00:00 |
| 2452 | results\Claude对比分析\check_tables\Table8_待回查问题.csv | .csv | 839 | 2026-07-05T13:54:59.263409+00:00 |
| 2453 | results\Claude对比分析\convert_html_to_docx.m | .m | 1258 | 2026-07-06T06:10:01.354758+00:00 |
| 2454 | results\Claude对比分析\create_audit_tables.m | .m | 10322 | 2026-07-05T10:39:23.984308+00:00 |
| 2455 | results\Claude对比分析\data_csv\Fig_A_Model1.csv | .csv | 189887 | 2026-07-05T13:54:58.681261+00:00 |
| 2456 | results\Claude对比分析\data_csv\Fig_A_Model2.csv | .csv | 197906 | 2026-07-05T13:54:58.695631+00:00 |
| 2457 | results\Claude对比分析\data_csv\Fig_A_Model3.csv | .csv | 207945 | 2026-07-05T13:54:58.735632+00:00 |
| 2458 | results\Claude对比分析\data_csv\Fig_A_Model4.csv | .csv | 207157 | 2026-07-05T13:54:58.780631+00:00 |
| 2459 | results\Claude对比分析\data_csv\Fig_C1_data.csv | .csv | 8789 | 2026-07-05T13:54:58.794631+00:00 |
| 2460 | results\Claude对比分析\data_csv\Fig_C2_data.csv | .csv | 6083 | 2026-07-05T13:54:58.807631+00:00 |
| 2461 | results\Claude对比分析\data_csv\Fig_C3_data.csv | .csv | 5645 | 2026-07-05T13:54:58.818631+00:00 |
| 2462 | results\Claude对比分析\data_csv\Fig_E2_data.csv | .csv | 260 | 2026-07-05T13:54:58.829631+00:00 |
| 2463 | results\Claude对比分析\data_csv\Fig_F_OrbitRadiation.csv | .csv | 219120 | 2026-07-05T13:54:58.841631+00:00 |
| 2464 | results\Claude对比分析\data_csv\Fig_G_MonteCarlo.csv | .csv | 11546 | 2026-07-05T13:54:58.852631+00:00 |
| 2465 | results\Claude对比分析\data_csv\Table_D1_GroundOrbit.csv | .csv | 400 | 2026-07-05T13:54:58.863631+00:00 |
| 2466 | results\Claude对比分析\docs\v21_图表增强版_NEW.docx | .docx | 1393321 | 2026-07-05T16:17:54.552249+00:00 |
| 2467 | results\Claude对比分析\docs\v21_完整验证报告_期刊图表版.docx | .docx | 1770703 | 2026-07-05T13:54:57.258584+00:00 |
| 2468 | results\Claude对比分析\docs\v21_最终综合验证报告.docx | .docx | 1870410 | 2026-07-05T14:45:45.628212+00:00 |
| 2469 | results\Claude对比分析\docs\v21_最终综合验证报告_图表增强版.docx | .docx | 1587770 | 2026-07-05T16:03:33.546561+00:00 |
| 2470 | results\Claude对比分析\docs\v21_研究型验证报告_深度整改版.docx | .docx | 835636 | 2026-07-05T13:54:57.297587+00:00 |
| 2471 | results\Claude对比分析\docs\v21_验证结果汇总表.docx | .docx | 19977 | 2026-07-05T13:54:57.376326+00:00 |
| 2472 | results\Claude对比分析\docs\修改说明.md | .md | 3072 | 2026-07-05T13:54:59.444362+00:00 |
| 2473 | results\Claude对比分析\docs\图表清单.md | .md | 2634 | 2026-07-05T13:54:59.395364+00:00 |
| 2474 | results\Claude对比分析\docs\自检报告.md | .md | 2065 | 2026-07-05T13:54:59.346682+00:00 |
| 2475 | results\Claude对比分析\enhanced_verification_part1_4.m | .m | 15998 | 2026-07-05T07:47:21.718116+00:00 |
| 2476 | results\Claude对比分析\enhanced_verification_part5_7.m | .m | 14290 | 2026-07-05T07:45:36.704720+00:00 |
| 2477 | results\Claude对比分析\extract_pdf_figures.m | .m | 8347 | 2026-07-06T06:07:43.832493+00:00 |
| 2478 | results\Claude对比分析\figure_data\Fig_D1_TimeDomain_constant.csv | .csv | 240958 | 2026-07-05T08:04:20.504269+00:00 |
| 2479 | results\Claude对比分析\figure_data\Fig_D1_TimeDomain_exponential.csv | .csv | 258310 | 2026-07-05T08:04:49.695041+00:00 |
| 2480 | results\Claude对比分析\figure_data\Fig_D1_TimeDomain_linear.csv | .csv | 249072 | 2026-07-05T08:04:30.749611+00:00 |
| 2481 | results\Claude对比分析\figure_data\Fig_D1_TimeDomain_sinusoidal.csv | .csv | 259083 | 2026-07-05T08:04:40.525719+00:00 |
| 2482 | results\Claude对比分析\figure_data\Fig_D2_SeparationWorkflow.csv | .csv | 116645 | 2026-07-05T08:05:01.112596+00:00 |
| 2483 | results\Claude对比分析\figure_data\Fig_D3a_RiskMap_tauR_f1.csv | .csv | 6225 | 2026-07-05T08:05:05.271072+00:00 |
| 2484 | results\Claude对比分析\figure_data\Fig_D3b_MaterialMap_ak_Dt.csv | .csv | 5454 | 2026-07-05T08:05:08.235732+00:00 |
| 2485 | results\Claude对比分析\figure_data\Fig_D4_GroundOrbit.csv | .csv | 544 | 2026-07-05T08:05:19.241323+00:00 |
| 2486 | results\Claude对比分析\figure_data\Fig_D5_FlutterStability.csv | .csv | 939 | 2026-07-05T08:05:36.787537+00:00 |
| 2487 | results\Claude对比分析\figure_data\Fig_D6_OrbitalRadiation.csv | .csv | 219120 | 2026-07-05T08:05:43.963841+00:00 |
| 2488 | results\Claude对比分析\figure_data\Fig_D7_MonteCarlo.csv | .csv | 11546 | 2026-07-05T08:05:49.519618+00:00 |
| 2489 | results\Claude对比分析\figure_data_csv\Fig_A_Model1.csv | .csv | 189887 | 2026-07-05T15:36:52.993927+00:00 |
| 2490 | results\Claude对比分析\figure_data_csv\Fig_A_Model2.csv | .csv | 197906 | 2026-07-05T15:36:53.040925+00:00 |
| 2491 | results\Claude对比分析\figure_data_csv\Fig_A_Model3.csv | .csv | 207945 | 2026-07-05T15:36:53.073925+00:00 |
| 2492 | results\Claude对比分析\figure_data_csv\Fig_A_Model4.csv | .csv | 207157 | 2026-07-05T15:36:53.094925+00:00 |
| 2493 | results\Claude对比分析\figure_data_csv\Fig_B1_data.csv | .csv | 116645 | 2026-07-05T15:36:58.615763+00:00 |
| 2494 | results\Claude对比分析\figure_data_csv\Fig_C1_data.csv | .csv | 8789 | 2026-07-05T15:37:08.049192+00:00 |
| 2495 | results\Claude对比分析\figure_data_csv\Fig_C2_data.csv | .csv | 6083 | 2026-07-05T15:37:10.828959+00:00 |
| 2496 | results\Claude对比分析\figure_data_csv\Fig_C3_data.csv | .csv | 5645 | 2026-07-05T15:37:13.456767+00:00 |
| 2497 | results\Claude对比分析\figure_data_csv\Fig_D_data.csv | .csv | 393 | 2026-07-05T15:37:27.024765+00:00 |
| 2498 | results\Claude对比分析\figure_data_csv\Fig_E2_data.csv | .csv | 260 | 2026-07-05T15:37:38.700472+00:00 |
| 2499 | results\Claude对比分析\figure_data_csv\Fig_F_data.csv | .csv | 219120 | 2026-07-05T15:37:51.684397+00:00 |
| 2500 | results\Claude对比分析\figure_data_csv\Fig_G_MC.csv | .csv | 11546 | 2026-07-05T15:38:00.402948+00:00 |
| 2501 | results\Claude对比分析\figure_scripts\final_regenerate_with_margins.m | .m | 12708 | 2026-07-05T16:08:19.385927+00:00 |
| 2502 | results\Claude对比分析\figure_scripts\fix_margins.m | .m | 12384 | 2026-07-05T15:54:07.298158+00:00 |
| 2503 | results\Claude对比分析\figure_scripts\fix_margins_v2.m | .m | 8644 | 2026-07-05T15:58:32.965850+00:00 |
| 2504 | results\Claude对比分析\figure_scripts\master_redraw_all_figures.m | .m | 24868 | 2026-07-05T15:36:01.046264+00:00 |
| 2505 | results\Claude对比分析\figures_pdf\Fig_A1_HeatFlux.pdf | .pdf | 121392 | 2026-07-05T13:54:58.278330+00:00 |
| 2506 | results\Claude对比分析\figures_pdf\Fig_A2_DeltaT.pdf | .pdf | 160348 | 2026-07-05T13:54:58.320343+00:00 |
| 2507 | results\Claude对比分析\figures_pdf\Fig_A3_TotalDisplacement.pdf | .pdf | 164799 | 2026-07-05T13:54:58.334852+00:00 |
| 2508 | results\Claude对比分析\figures_pdf\Fig_A4_DynamicDisplacement.pdf | .pdf | 161213 | 2026-07-05T13:54:58.349014+00:00 |
| 2509 | results\Claude对比分析\figures_pdf\Fig_A5_FFT.pdf | .pdf | 40841 | 2026-07-05T13:54:58.361013+00:00 |
| 2510 | results\Claude对比分析\figures_pdf\Fig_B1_Decomposition.pdf | .pdf | 88990 | 2026-07-05T13:54:58.372708+00:00 |
| 2511 | results\Claude对比分析\figures_pdf\Fig_B2_Eta.pdf | .pdf | 70815 | 2026-07-05T13:54:58.384712+00:00 |
| 2512 | results\Claude对比分析\figures_pdf\Fig_B3_Energy.pdf | .pdf | 28797 | 2026-07-05T13:54:58.396711+00:00 |
| 2513 | results\Claude对比分析\figures_pdf\Fig_C1_RiskMap_tauR_f1.pdf | .pdf | 33692 | 2026-07-05T13:54:58.409712+00:00 |
| 2514 | results\Claude对比分析\figures_pdf\Fig_C2_MaterialMap.pdf | .pdf | 39223 | 2026-07-05T13:54:58.422712+00:00 |
| 2515 | results\Claude对比分析\figures_pdf\Fig_C3_DecayMap.pdf | .pdf | 35070 | 2026-07-05T13:54:58.433711+00:00 |
| 2516 | results\Claude对比分析\figures_pdf\Fig_D1_Frequency.pdf | .pdf | 30690 | 2026-07-05T13:54:58.445711+00:00 |
| 2517 | results\Claude对比分析\figures_pdf\Fig_D2_GroundVsOrbit.pdf | .pdf | 169787 | 2026-07-05T13:54:58.458711+00:00 |
| 2518 | results\Claude对比分析\figures_pdf\Fig_D3_GravityCorrection.pdf | .pdf | 29995 | 2026-07-05T13:54:58.472711+00:00 |
| 2519 | results\Claude对比分析\figures_pdf\Fig_D4_ExtrapolationFlow.pdf | .pdf | 35076 | 2026-07-05T13:54:58.484711+00:00 |
| 2520 | results\Claude对比分析\figures_pdf\Fig_E1_VibrationTypes.pdf | .pdf | 113587 | 2026-07-05T13:54:58.497711+00:00 |
| 2521 | results\Claude对比分析\figures_pdf\Fig_E2_GrowthRate.pdf | .pdf | 31522 | 2026-07-05T13:54:58.509712+00:00 |
| 2522 | results\Claude对比分析\figures_pdf\Fig_E3_CriticalAngle.pdf | .pdf | 30828 | 2026-07-05T13:54:58.522711+00:00 |
| 2523 | results\Claude对比分析\figures_pdf\Fig_E4_CriterionTable.pdf | .pdf | 55284 | 2026-07-05T13:54:58.534644+00:00 |
| 2524 | results\Claude对比分析\figures_pdf\Fig_F1_LEO_Radiation.pdf | .pdf | 145262 | 2026-07-05T13:54:58.547643+00:00 |
| 2525 | results\Claude对比分析\figures_pdf\Fig_F2_Penumbra.pdf | .pdf | 40902 | 2026-07-05T13:54:58.559644+00:00 |
| 2526 | results\Claude对比分析\figures_pdf\Fig_F3_OrbitComparison.pdf | .pdf | 109953 | 2026-07-05T13:54:58.570644+00:00 |
| 2527 | results\Claude对比分析\figures_pdf\Fig_F4_IR_Impact.pdf | .pdf | 39295 | 2026-07-05T13:54:58.582644+00:00 |
| 2528 | results\Claude对比分析\figures_pdf\Fig_G1_Histogram.pdf | .pdf | 24156 | 2026-07-05T13:54:58.595644+00:00 |
| 2529 | results\Claude对比分析\figures_pdf\Fig_G2_BoxPlot.pdf | .pdf | 22337 | 2026-07-05T13:54:58.609644+00:00 |
| 2530 | results\Claude对比分析\figures_pdf\Fig_G3_Sensitivity.pdf | .pdf | 28465 | 2026-07-05T13:54:58.624644+00:00 |
| 2531 | results\Claude对比分析\figures_pdf\Fig_G4_UncertaintyFlow.pdf | .pdf | 36096 | 2026-07-05T13:54:58.638644+00:00 |
| 2532 | results\Claude对比分析\figures_redrawn_pdf\Fig_A1_HeatFlux.pdf | .pdf | 78178 | 2026-07-05T16:08:51.403655+00:00 |
| 2533 | results\Claude对比分析\figures_redrawn_pdf\Fig_A2_DeltaT.pdf | .pdf | 121500 | 2026-07-05T16:08:58.026814+00:00 |
| 2534 | results\Claude对比分析\figures_redrawn_pdf\Fig_A3_TotalDisp.pdf | .pdf | 126497 | 2026-07-05T16:09:04.325897+00:00 |
| 2535 | results\Claude对比分析\figures_redrawn_pdf\Fig_A4_DynamicDisp.pdf | .pdf | 121418 | 2026-07-05T16:09:10.738836+00:00 |
| 2536 | results\Claude对比分析\figures_redrawn_pdf\Fig_A5_FFT.pdf | .pdf | 5792 | 2026-07-05T16:09:16.733506+00:00 |
| 2537 | results\Claude对比分析\figures_redrawn_pdf\Fig_B1_Decomposition.pdf | .pdf | 68165 | 2026-07-05T16:09:23.908085+00:00 |
| 2538 | results\Claude对比分析\figures_redrawn_pdf\Fig_B2_Eta.pdf | .pdf | 37963 | 2026-07-05T16:09:27.651277+00:00 |
| 2539 | results\Claude对比分析\figures_redrawn_pdf\Fig_B3_Energy.pdf | .pdf | 2383 | 2026-07-05T16:09:31.190467+00:00 |
| 2540 | results\Claude对比分析\figures_redrawn_pdf\Fig_C1_RiskMap.pdf | .pdf | 33648 | 2026-07-05T15:37:07.949904+00:00 |
| 2541 | results\Claude对比分析\figures_redrawn_pdf\Fig_C2_MaterialMap.pdf | .pdf | 39198 | 2026-07-05T15:37:10.755238+00:00 |
| 2542 | results\Claude对比分析\figures_redrawn_pdf\Fig_C3_DecayMap.pdf | .pdf | 35001 | 2026-07-05T15:37:13.384765+00:00 |
| 2543 | results\Claude对比分析\figures_redrawn_pdf\Fig_D1_Frequency.pdf | .pdf | 2123 | 2026-07-05T16:09:37.020285+00:00 |
| 2544 | results\Claude对比分析\figures_redrawn_pdf\Fig_D2_GroundVsOrbit.pdf | .pdf | 165507 | 2026-07-05T15:37:22.729151+00:00 |
| 2545 | results\Claude对比分析\figures_redrawn_pdf\Fig_D3_GravityCorrection.pdf | .pdf | 26807 | 2026-07-05T15:37:24.789284+00:00 |
| 2546 | results\Claude对比分析\figures_redrawn_pdf\Fig_D4_Flow.pdf | .pdf | 35093 | 2026-07-05T15:37:26.897766+00:00 |
| 2547 | results\Claude对比分析\figures_redrawn_pdf\Fig_E1_VibrationTypes.pdf | .pdf | 113587 | 2026-07-05T15:37:31.426376+00:00 |
| 2548 | results\Claude对比分析\figures_redrawn_pdf\Fig_E2_GrowthRate.pdf | .pdf | 31522 | 2026-07-05T15:37:38.592074+00:00 |
| 2549 | results\Claude对比分析\figures_redrawn_pdf\Fig_E3_CriticalAngle.pdf | .pdf | 30828 | 2026-07-05T15:37:42.156856+00:00 |
| 2550 | results\Claude对比分析\figures_redrawn_pdf\Fig_E4_CriterionTable.pdf | .pdf | 52102 | 2026-07-05T15:37:43.946178+00:00 |
| 2551 | results\Claude对比分析\figures_redrawn_pdf\Fig_F1_LEO_Radiation.pdf | .pdf | 145263 | 2026-07-05T15:37:47.347944+00:00 |
| 2552 | results\Claude对比分析\figures_redrawn_pdf\Fig_F2_Penumbra.pdf | .pdf | 45138 | 2026-07-05T15:37:50.236767+00:00 |
| 2553 | results\Claude对比分析\figures_redrawn_pdf\Fig_F3_IR_Impact.pdf | .pdf | 39276 | 2026-07-05T15:37:51.569394+00:00 |
| 2554 | results\Claude对比分析\figures_redrawn_pdf\Fig_G1_Histogram.pdf | .pdf | 24156 | 2026-07-05T15:37:54.139779+00:00 |
| 2555 | results\Claude对比分析\figures_redrawn_pdf\Fig_G2_BoxPlot.pdf | .pdf | 22337 | 2026-07-05T15:37:56.678999+00:00 |
| 2556 | results\Claude对比分析\figures_redrawn_pdf\Fig_G3_Sensitivity.pdf | .pdf | 28465 | 2026-07-05T15:37:58.217787+00:00 |
| 2557 | results\Claude对比分析\figures_redrawn_pdf\Fig_G4_UncertaintyFlow.pdf | .pdf | 36139 | 2026-07-05T15:38:00.302730+00:00 |
| 2558 | results\Claude对比分析\final_all_figures.m | .m | 28283 | 2026-07-05T08:34:33.354033+00:00 |
| 2559 | results\Claude对比分析\final_csv\Fig_A_Model1.csv | .csv | 189887 | 2026-07-05T08:35:28.346026+00:00 |
| 2560 | results\Claude对比分析\final_csv\Fig_A_Model2.csv | .csv | 197906 | 2026-07-05T08:35:28.392753+00:00 |
| 2561 | results\Claude对比分析\final_csv\Fig_A_Model3.csv | .csv | 207945 | 2026-07-05T08:35:28.428933+00:00 |
| 2562 | results\Claude对比分析\final_csv\Fig_A_Model4.csv | .csv | 207157 | 2026-07-05T08:35:28.458091+00:00 |
| 2563 | results\Claude对比分析\final_csv\Fig_C1_data.csv | .csv | 8814 | 2026-07-05T08:35:43.773286+00:00 |
| 2564 | results\Claude对比分析\final_csv\Fig_C2_data.csv | .csv | 6083 | 2026-07-05T08:35:46.367586+00:00 |
| 2565 | results\Claude对比分析\final_csv\Fig_C3_data.csv | .csv | 5645 | 2026-07-05T08:35:49.080186+00:00 |
| 2566 | results\Claude对比分析\final_csv\Fig_E2_data.csv | .csv | 260 | 2026-07-05T08:36:14.659575+00:00 |
| 2567 | results\Claude对比分析\final_csv\Fig_F_OrbitRadiation.csv | .csv | 219120 | 2026-07-05T08:36:30.791141+00:00 |
| 2568 | results\Claude对比分析\final_csv\Fig_G_MonteCarlo.csv | .csv | 17212 | 2026-07-05T08:36:37.801034+00:00 |
| 2569 | results\Claude对比分析\final_csv\Table_D1_GroundOrbit.csv | .csv | 555 | 2026-07-05T08:36:02.806389+00:00 |
| 2570 | results\Claude对比分析\generate_comprehensive_report.m | .m | 45145 | 2026-07-06T02:36:26.333237+00:00 |
| 2571 | results\Claude对比分析\generate_final_docx_report.m | .m | 28383 | 2026-07-05T09:24:30.684544+00:00 |
| 2572 | results\Claude对比分析\generate_final_report.m | .m | 35796 | 2026-07-05T08:20:05.173720+00:00 |
| 2573 | results\Claude对比分析\generate_final_report_docx.m | .m | 28367 | 2026-07-06T02:38:30.036851+00:00 |
| 2574 | results\Claude对比分析\journal_figures\Fig_D1_TimeDomain_constant.pdf | .pdf | 214654 | 2026-07-05T08:04:19.989511+00:00 |
| 2575 | results\Claude对比分析\journal_figures\Fig_D1_TimeDomain_exponential.pdf | .pdf | 218774 | 2026-07-05T08:04:49.500932+00:00 |
| 2576 | results\Claude对比分析\journal_figures\Fig_D1_TimeDomain_linear.pdf | .pdf | 218940 | 2026-07-05T08:04:30.555905+00:00 |
| 2577 | results\Claude对比分析\journal_figures\Fig_D1_TimeDomain_sinusoidal.pdf | .pdf | 218277 | 2026-07-05T08:04:40.347458+00:00 |
| 2578 | results\Claude对比分析\journal_figures\Fig_D2_SeparationWorkflow.pdf | .pdf | 124255 | 2026-07-05T08:05:00.787404+00:00 |
| 2579 | results\Claude对比分析\journal_figures\Fig_D3a_RiskMap_tauR_f1.pdf | .pdf | 11613 | 2026-07-05T08:05:05.182273+00:00 |
| 2580 | results\Claude对比分析\journal_figures\Fig_D3b_MaterialMap_ak_Dt.pdf | .pdf | 11891 | 2026-07-05T08:05:08.179957+00:00 |
| 2581 | results\Claude对比分析\journal_figures\Fig_D4_GroundOrbit.pdf | .pdf | 6794 | 2026-07-05T08:05:19.130793+00:00 |
| 2582 | results\Claude对比分析\journal_figures\Fig_D5_FlutterStability.pdf | .pdf | 11669 | 2026-07-05T08:05:36.727782+00:00 |
| 2583 | results\Claude对比分析\journal_figures\Fig_D6_OrbitalRadiation.pdf | .pdf | 77870 | 2026-07-05T08:05:43.631255+00:00 |
| 2584 | results\Claude对比分析\journal_figures\Fig_D7_MonteCarlo.pdf | .pdf | 12496 | 2026-07-05T08:05:49.395246+00:00 |
| 2585 | results\Claude对比分析\journal_figures_final.m | .m | 28376 | 2026-07-05T08:40:19.687689+00:00 |
| 2586 | results\Claude对比分析\journal_final_csv\Fig_A_Model1.csv | .csv | 189887 | 2026-07-05T08:41:19.441917+00:00 |
| 2587 | results\Claude对比分析\journal_final_csv\Fig_A_Model2.csv | .csv | 197906 | 2026-07-05T08:41:19.505716+00:00 |
| 2588 | results\Claude对比分析\journal_final_csv\Fig_A_Model3.csv | .csv | 207945 | 2026-07-05T08:41:19.550965+00:00 |
| 2589 | results\Claude对比分析\journal_final_csv\Fig_A_Model4.csv | .csv | 207157 | 2026-07-05T08:41:19.582094+00:00 |
| 2590 | results\Claude对比分析\journal_final_csv\Fig_C1_data.csv | .csv | 8789 | 2026-07-05T08:41:37.370479+00:00 |
| 2591 | results\Claude对比分析\journal_final_csv\Fig_C2_data.csv | .csv | 6083 | 2026-07-05T08:41:41.048832+00:00 |
| 2592 | results\Claude对比分析\journal_final_csv\Fig_C3_data.csv | .csv | 5645 | 2026-07-05T08:41:44.683787+00:00 |
| 2593 | results\Claude对比分析\journal_final_csv\Fig_E2_data.csv | .csv | 260 | 2026-07-05T08:42:17.535901+00:00 |
| 2594 | results\Claude对比分析\journal_final_csv\Fig_F_OrbitRadiation.csv | .csv | 219120 | 2026-07-05T08:42:39.205682+00:00 |
| 2595 | results\Claude对比分析\journal_final_csv\Fig_G_MonteCarlo.csv | .csv | 11546 | 2026-07-05T08:42:49.698519+00:00 |
| 2596 | results\Claude对比分析\journal_final_csv\Table_D1_GroundOrbit.csv | .csv | 400 | 2026-07-05T08:42:02.505615+00:00 |
| 2597 | results\Claude对比分析\journal_final_figures\Fig_A1_HeatFlux.pdf | .pdf | 121392 | 2026-07-05T08:41:02.165427+00:00 |
| 2598 | results\Claude对比分析\journal_final_figures\Fig_A2_DeltaT.pdf | .pdf | 160348 | 2026-07-05T08:41:06.805251+00:00 |
| 2599 | results\Claude对比分析\journal_final_figures\Fig_A3_TotalDisplacement.pdf | .pdf | 164799 | 2026-07-05T08:41:11.153800+00:00 |
| 2600 | results\Claude对比分析\journal_final_figures\Fig_A4_DynamicDisplacement.pdf | .pdf | 161213 | 2026-07-05T08:41:15.217665+00:00 |
| 2601 | results\Claude对比分析\journal_final_figures\Fig_A5_FFT.pdf | .pdf | 40841 | 2026-07-05T08:41:18.989314+00:00 |
| 2602 | results\Claude对比分析\journal_final_figures\Fig_B1_Decomposition.pdf | .pdf | 88990 | 2026-07-05T08:41:26.025771+00:00 |
| 2603 | results\Claude对比分析\journal_final_figures\Fig_B2_Eta.pdf | .pdf | 70815 | 2026-07-05T08:41:29.665268+00:00 |
| 2604 | results\Claude对比分析\journal_final_figures\Fig_B3_Energy.pdf | .pdf | 28797 | 2026-07-05T08:41:32.677837+00:00 |
| 2605 | results\Claude对比分析\journal_final_figures\Fig_C1_RiskMap_tauR_f1.pdf | .pdf | 33692 | 2026-07-05T08:41:37.245975+00:00 |
| 2606 | results\Claude对比分析\journal_final_figures\Fig_C2_MaterialMap.pdf | .pdf | 39223 | 2026-07-05T08:41:40.876977+00:00 |
| 2607 | results\Claude对比分析\journal_final_figures\Fig_C3_DecayMap.pdf | .pdf | 35070 | 2026-07-05T08:41:44.499826+00:00 |
| 2608 | results\Claude对比分析\journal_final_figures\Fig_D1_Frequency.pdf | .pdf | 30690 | 2026-07-05T08:41:50.462560+00:00 |
| 2609 | results\Claude对比分析\journal_final_figures\Fig_D2_GroundVsOrbit.pdf | .pdf | 169787 | 2026-07-05T08:41:56.891198+00:00 |
| 2610 | results\Claude对比分析\journal_final_figures\Fig_D3_GravityCorrection.pdf | .pdf | 29995 | 2026-07-05T08:41:59.564701+00:00 |
| 2611 | results\Claude对比分析\journal_final_figures\Fig_D4_ExtrapolationFlow.pdf | .pdf | 35076 | 2026-07-05T08:42:02.357335+00:00 |
| 2612 | results\Claude对比分析\journal_final_figures\Fig_E1_VibrationTypes.pdf | .pdf | 113587 | 2026-07-05T08:42:07.605818+00:00 |
| 2613 | results\Claude对比分析\journal_final_figures\Fig_E2_GrowthRate.pdf | .pdf | 31522 | 2026-07-05T08:42:17.369888+00:00 |
| 2614 | results\Claude对比分析\journal_final_figures\Fig_E3_CriticalAngle.pdf | .pdf | 30828 | 2026-07-05T08:42:22.147741+00:00 |
| 2615 | results\Claude对比分析\journal_final_figures\Fig_E4_CriterionTable.pdf | .pdf | 55284 | 2026-07-05T08:42:24.439394+00:00 |
| 2616 | results\Claude对比分析\journal_final_figures\Fig_F1_LEO_Radiation.pdf | .pdf | 145262 | 2026-07-05T08:42:28.791735+00:00 |
| 2617 | results\Claude对比分析\journal_final_figures\Fig_F2_Penumbra.pdf | .pdf | 40902 | 2026-07-05T08:42:32.717812+00:00 |
| 2618 | results\Claude对比分析\journal_final_figures\Fig_F3_OrbitComparison.pdf | .pdf | 109953 | 2026-07-05T08:42:37.252777+00:00 |
| 2619 | results\Claude对比分析\journal_final_figures\Fig_F4_IR_Impact.pdf | .pdf | 39295 | 2026-07-05T08:42:39.045759+00:00 |
| 2620 | results\Claude对比分析\journal_final_figures\Fig_G1_Histogram.pdf | .pdf | 24156 | 2026-07-05T08:42:41.978758+00:00 |
| 2621 | results\Claude对比分析\journal_final_figures\Fig_G2_BoxPlot.pdf | .pdf | 22337 | 2026-07-05T08:42:45.077542+00:00 |
| 2622 | results\Claude对比分析\journal_final_figures\Fig_G3_Sensitivity.pdf | .pdf | 28465 | 2026-07-05T08:42:47.043617+00:00 |
| 2623 | results\Claude对比分析\journal_final_figures\Fig_G4_UncertaintyFlow.pdf | .pdf | 36096 | 2026-07-05T08:42:49.587950+00:00 |
| 2624 | results\Claude对比分析\master_journal_figures.m | .m | 25538 | 2026-07-05T08:03:38.932141+00:00 |
| 2625 | results\Claude对比分析\run_all_verification_v21.m | .m | 24904 | 2026-07-04T16:48:35.110658+00:00 |
| 2626 | results\Claude对比分析\run_all_verification_v21_complete.m | .m | 57546 | 2026-07-06T02:12:32.329700+00:00 |
| 2627 | results\Claude对比分析\scripts\build_docx_simple.m | .m | 5130 | 2026-07-05T16:16:17.047228+00:00 |
| 2628 | results\Claude对比分析\scripts\create_audit_tables.m | .m | 10322 | 2026-07-05T13:54:59.110148+00:00 |
| 2629 | results\Claude对比分析\scripts\final_all_figures.m | .m | 28283 | 2026-07-05T13:54:58.935147+00:00 |
| 2630 | results\Claude对比分析\scripts\generate_consolidated_final_report.m | .m | 19558 | 2026-07-05T14:44:42.383407+00:00 |
| 2631 | results\Claude对比分析\scripts\generate_final_docx_report.m | .m | 28383 | 2026-07-05T13:54:59.048147+00:00 |
| 2632 | results\Claude对比分析\scripts\journal_figures_final.m | .m | 28376 | 2026-07-05T13:54:58.895631+00:00 |
| 2633 | results\Claude对比分析\scripts\master_journal_figures.m | .m | 25538 | 2026-07-05T13:54:59.003147+00:00 |
| 2634 | results\Claude对比分析\scripts\rebuild_docx.m | .m | 11460 | 2026-07-05T16:03:04.988283+00:00 |
| 2635 | results\Claude对比分析\tables\Literature_Figure_Comparison_v2.csv | .csv | 3638 | 2026-07-06T01:59:27.180794+00:00 |
| 2636 | results\Claude对比分析\v21_全面验证报告_完整版.docx | .docx | 102934 | 2026-07-06T05:15:33.603080+00:00 |
| 2637 | results\Claude对比分析\v21_全面验证报告_完整版_v2.docx | .docx | 98551 | 2026-07-06T03:19:22.920502+00:00 |
| 2638 | results\Claude对比分析\v21_全面验证报告_核实版_v4.docx | .docx | 106590 | 2026-07-06T06:10:26.981669+00:00 |
| 2639 | results\Claude对比分析\v21_功能验证详细分析报告.docx | .docx | 625176 | 2026-07-04T16:53:54.442214+00:00 |
| 2640 | results\Claude对比分析\v21_功能验证详细分析报告_整改版.md | .md | 18629 | 2026-07-06T01:58:54.176121+00:00 |
| 2641 | results\Claude对比分析\v21_完整验证报告_期刊图表版.docx | .docx | 1770703 | 2026-07-05T09:25:26.315222+00:00 |
| 2642 | results\Claude对比分析\v21_研究型验证报告_深度整改版.docx | .docx | 835636 | 2026-07-05T08:20:30.281774+00:00 |
| 2643 | results\Claude对比分析\v21_验证结果汇总表.docx | .docx | 19977 | 2026-07-04T16:49:10.007811+00:00 |
| 2644 | results\Claude对比分析\~$1_全面验证报告_完整版_v2.docx | .docx | 162 | 2026-07-06T03:20:31.937267+00:00 |
| 2645 | results\Claude对比分析\修改说明.md | .md | 3072 | 2026-07-05T08:09:16.772183+00:00 |
| 2646 | results\Claude对比分析\图表清单.md | .md | 2634 | 2026-07-05T08:08:45.021357+00:00 |
| 2647 | results\Claude对比分析\自检报告.md | .md | 2065 | 2026-07-05T13:44:08.467574+00:00 |
| 2648 | results\literature_case_001\iter_001\error_analysis.txt | .txt | 47 | 2026-07-01T07:22:09.597150+00:00 |
| 2649 | results\literature_case_001\iter_001\exported_data.txt | .txt | 578974 | 2026-07-01T07:22:09.594152+00:00 |
| 2650 | results\literature_case_001\iter_001\input_parameters.json | .json | 2418 | 2026-07-01T07:22:02.231358+00:00 |
| 2651 | results\literature_case_001\iter_001\matlab_run_log.txt | .txt | 102 | 2026-07-01T07:22:04.348767+00:00 |
| 2652 | results\literature_case_001\iter_001\validation_report.txt | .txt | 277 | 2026-07-01T07:22:09.596152+00:00 |
| 2653 | results\literature_case_002\iter_001\error_analysis.txt | .txt | 110 | 2026-07-01T07:22:12.897384+00:00 |
| 2654 | results\literature_case_002\iter_001\exported_data.txt | .txt | 355412 | 2026-07-01T07:22:12.895384+00:00 |
| 2655 | results\literature_case_002\iter_001\input_parameters.json | .json | 2707 | 2026-07-01T07:22:09.753614+00:00 |
| 2656 | results\literature_case_002\iter_001\matlab_run_log.txt | .txt | 99 | 2026-07-01T07:22:10.873069+00:00 |
| 2657 | results\literature_case_002\iter_001\validation_report.txt | .txt | 276 | 2026-07-01T07:22:12.896384+00:00 |
| 2658 | results\literature_case_002\iter_002\error_analysis.txt | .txt | 111 | 2026-07-01T07:22:17.113113+00:00 |
| 2659 | results\literature_case_002\iter_002\exported_data.txt | .txt | 720372 | 2026-07-01T07:22:17.110112+00:00 |
| 2660 | results\literature_case_002\iter_002\input_parameters.json | .json | 2707 | 2026-07-01T07:22:12.899384+00:00 |
| 2661 | results\literature_case_002\iter_002\matlab_run_log.txt | .txt | 100 | 2026-07-01T07:22:14.849162+00:00 |
| 2662 | results\literature_case_002\iter_002\validation_report.txt | .txt | 278 | 2026-07-01T07:22:17.112126+00:00 |
| 2663 | results\literature_case_002\iter_003\error_analysis.txt | .txt | 110 | 2026-07-01T07:22:25.238778+00:00 |
| 2664 | results\literature_case_002\iter_003\exported_data.txt | .txt | 1461944 | 2026-07-01T07:22:25.235783+00:00 |
| 2665 | results\literature_case_002\iter_003\input_parameters.json | .json | 2707 | 2026-07-01T07:22:17.114114+00:00 |
| 2666 | results\literature_case_002\iter_003\matlab_run_log.txt | .txt | 99 | 2026-07-01T07:22:20.957660+00:00 |
| 2667 | results\literature_case_002\iter_003\validation_report.txt | .txt | 276 | 2026-07-01T07:22:25.237778+00:00 |
| 2668 | results\literature_case_002\iter_004\input_parameters.json | .json | 2707 | 2026-07-01T07:22:25.240786+00:00 |
| 2669 | results\literature_case_002\iter_004\matlab_run_log.txt | .txt | 99 | 2026-07-01T07:22:33.114593+00:00 |
| 2670 | results\literature_case_003\iter_001\error_analysis.txt | .txt | 139 | 2026-07-01T07:23:23.285525+00:00 |
| 2671 | results\literature_case_003\iter_001\exported_data.txt | .txt | 1290344 | 2026-07-01T07:23:23.279524+00:00 |
| 2672 | results\literature_case_003\iter_001\input_parameters.json | .json | 2532 | 2026-07-01T07:23:14.638835+00:00 |
| 2673 | results\literature_case_003\iter_001\matlab_run_log.txt | .txt | 98 | 2026-07-01T07:23:17.304393+00:00 |
| 2674 | results\literature_case_003\iter_001\validation_report.txt | .txt | 278 | 2026-07-01T07:23:23.283531+00:00 |
| 2675 | results\literature_reproduction_summary.md | .md | 3387 | 2026-07-01T07:23:50.578899+00:00 |
| 2676 | results\reports\2D_physical_credibility_audit_report.md | .md | 12411 | 2026-07-09T05:57:57.572939+00:00 |
| 2677 | results\reports\final_2D_code_optimization_report.md | .md | 6742 | 2026-07-09T05:37:31.111395+00:00 |
| 2678 | results\reports\final_apps_TIV_2D_GUI_optimization_report.md | .md | 3473 | 2026-07-09T08:47:36.180373+00:00 |
| 2679 | results\reports\final_next_stage_TIV_2D_analysis_report.md | .md | 4615 | 2026-07-09T08:38:54.623384+00:00 |
| 2680 | results\reports\final_other_2D_code_to_TIV_2D_GUI_optimization_report.md | .md | 4110 | 2026-07-09T09:00:00.779765+00:00 |
| 2681 | results\reports\final_TIV_2D_GUI_run_debug_literature_report.md | .md | 2780 | 2026-07-09T07:31:44.350555+00:00 |
| 2682 | results\reports\reorganization_validation_report.md | .md | 2218 | 2026-07-09T04:56:11.596363+00:00 |
| 2683 | results\对比分析结果\literature_comparison_report.md | .md | 1793 | 2026-06-27T15:13:47.608585+00:00 |
| 2684 | results\对比分析结果\案例分析结果对比.md | .md | 4148 | 2026-06-27T15:31:24.821101+00:00 |
| 2685 | run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-08T15:13:58.692949+00:00 |
| 2686 | run_2D_plate_improved_demo.m | .m | 16350 | 2026-07-08T09:45:50.314378+00:00 |
| 2687 | run_2D_TIV_optimized.m | .m | 11772 | 2026-07-08T15:42:28.157991+00:00 |
| 2688 | run_2D_TIV_optimized_demo.m | .m | 14194 | 2026-07-08T09:55:14.856849+00:00 |
| 2689 | run_validation.m | .m | 16612 | 2026-06-27T03:26:59.224636+00:00 |
| 2690 | run_validation_v2.m | .m | 5190 | 2026-06-27T03:06:35.725861+00:00 |
| 2691 | src\common\compute_effective_boley_analytical.m | .m | 4338 | 2026-07-09T04:54:11.755002+00:00 |
| 2692 | src\common\compute_heat_flux_profile.m | .m | 8372 | 2026-07-09T04:54:11.506192+00:00 |
| 2693 | src\common\compute_theoretical_f1.m | .m | 1916 | 2026-07-09T04:54:11.636193+00:00 |
| 2694 | src\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-09T04:54:11.466192+00:00 |
| 2695 | src\common\daf_f_spectral.m | .m | 2742 | 2026-07-09T04:54:11.442617+00:00 |
| 2696 | src\common\export_results.m | .m | 1597 | 2026-06-27T06:10:43.390948+00:00 |
| 2697 | src\common\fft_analysis.m | .m | 3199 | 2026-06-27T06:07:28.738698+00:00 |
| 2698 | src\common\gravity_correction_factor.m | .m | 3754 | 2026-07-09T04:54:11.707205+00:00 |
| 2699 | src\common\material_database.m | .m | 4602 | 2026-07-09T04:54:11.573193+00:00 |
| 2700 | src\common\newmark_solver.m | .m | 1994 | 2026-06-27T06:07:09.528276+00:00 |
| 2701 | src\common\orbit_presets.m | .m | 3761 | 2026-07-09T04:54:11.597192+00:00 |
| 2702 | src\common\plot_settings.m | .m | 1156 | 2026-06-27T06:07:38.314900+00:00 |
| 2703 | src\common\thermal_load_model.m | .m | 5987 | 2026-06-27T06:06:50.000553+00:00 |
| 2704 | src\model_1D\compute_1D_response.m | .m | 81170 | 2026-06-27T06:06:50.077008+00:00 |
| 2705 | src\model_1D\compute_theoretical_f1.m | .m | 1916 | 2026-06-27T06:06:50.193533+00:00 |
| 2706 | src\model_1D\element_factory.m | .m | 5960 | 2026-06-27T06:06:50.145759+00:00 |
| 2707 | src\model_1D\model_to_params.m | .m | 1622 | 2026-06-27T06:06:50.168320+00:00 |
| 2708 | src\model_1D\run_1D_TIV.m | .m | 1237 | 2026-06-27T06:07:52.399384+00:00 |
| 2709 | src\model_1D\TIV_Model.m | .m | 7442 | 2026-06-27T06:06:50.100679+00:00 |
| 2710 | src\model_1D\TIV_solve.m | .m | 4761 | 2026-06-27T06:06:50.123877+00:00 |
| 2711 | src\model_2D\assemble_plate_stiffness_mass.m | .m | 9388 | 2026-07-09T04:54:10.835087+00:00 |
| 2712 | src\model_2D\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-09T08:06:40.821374+00:00 |
| 2713 | src\model_2D\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-09T04:54:10.754066+00:00 |
| 2714 | src\model_2D\compute_2D_temperature.m | .m | 1564 | 2026-06-27T14:54:35.864298+00:00 |
| 2715 | src\model_2D\compute_2D_thermal_load.m | .m | 3162 | 2026-06-27T14:52:39.588826+00:00 |
| 2716 | src\model_2D\computeDAFAlpha2D.m | .m | 9559 | 2026-07-09T04:54:10.635780+00:00 |
| 2717 | src\model_2D\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-09T04:54:10.678771+00:00 |
| 2718 | src\model_2D\computeThermalStress2D.m | .m | 3459 | 2026-07-09T07:19:23.578049+00:00 |
| 2719 | src\model_2D\create_2D_plate_model.m | .m | 8314 | 2026-06-27T14:52:07.009871+00:00 |
| 2720 | src\model_2D\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-09T07:19:23.628080+00:00 |
| 2721 | src\model_2D\heatFluxModel.m | .m | 4777 | 2026-07-09T04:54:10.585711+00:00 |
| 2722 | src\model_2D\heatFluxModel2D.m | .m | 5203 | 2026-07-09T04:54:10.610720+00:00 |
| 2723 | src\model_2D\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-09T08:07:27.401133+00:00 |
| 2724 | src\model_2D\plate_analysis_modules.m | .m | 7466 | 2026-07-09T04:54:10.804087+00:00 |
| 2725 | src\model_2D\plate_export.m | .m | 9466 | 2026-07-09T04:54:10.779581+00:00 |
| 2726 | src\model_2D\plate_params.m | .m | 8197 | 2026-07-09T04:54:10.517711+00:00 |
| 2727 | src\model_2D\plate_solver_2D_robust.m | .m | 13948 | 2026-07-09T04:54:10.464730+00:00 |
| 2728 | src\model_2D\plate_static_demo.m | .m | 13553 | 2026-07-09T04:54:10.861088+00:00 |
| 2729 | src\model_2D\plot_2D_results.m | .m | 8098 | 2026-07-09T04:54:11.272120+00:00 |
| 2730 | src\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-09T04:54:11.126086+00:00 |
| 2731 | src\model_2D\solve_2D_plate_response.m | .m | 11506 | 2026-06-27T14:53:58.711492+00:00 |
| 2732 | src\model_2D\solve_2D_TIV_response.m | .m | 6861 | 2026-06-27T15:01:01.984016+00:00 |
| 2733 | src\plotting\plot_journal_style.m | .m | 713 | 2026-06-27T16:41:01.684019+00:00 |
| 2734 | src\utils\projectPaths.m | .m | 1196 | 2026-07-09T04:54:44.665766+00:00 |
| 2735 | test_heatFluxModel.m | .m | 1276 | 2026-07-08T13:53:27.252664+00:00 |
| 2736 | test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-09T03:23:03.817695+00:00 |
| 2737 | tests\compare_1D_cases.m | .m | 11946 | 2026-07-01T03:43:11.039600+00:00 |
| 2738 | tests\compare_2D_with_literature.m | .m | 13877 | 2026-06-27T15:07:05.026237+00:00 |
| 2739 | tests\compare_all_2D_cases.m | .m | 18173 | 2026-06-28T08:15:56.366872+00:00 |
| 2740 | tests\diagnose_2D_backend.m | .m | 12972 | 2026-06-27T09:28:23.980647+00:00 |
| 2741 | tests\final_literature_comparison.m | .m | 18900 | 2026-06-27T15:30:27.231815+00:00 |
| 2742 | tests\run_2D_GUI_display_validation.m | .m | 13852 | 2026-06-28T05:16:41.191650+00:00 |
| 2743 | tests\run_2D_GUI_feature_gallery.m | .m | 26886 | 2026-06-27T16:34:58.059414+00:00 |
| 2744 | tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-09T04:54:12.213705+00:00 |
| 2745 | tests\run_case_with_auto_validation.m | .m | 12543 | 2026-07-01T07:35:00.357645+00:00 |
| 2746 | tests\run_debug_2D_plate.m | .m | 21731 | 2026-06-27T09:58:58.864118+00:00 |
| 2747 | tests\run_literature_case.m | .m | 11896 | 2026-07-01T07:07:47.466667+00:00 |
| 2748 | tests\run_validation_1D.m | .m | 1559 | 2026-06-27T06:08:47.762318+00:00 |
| 2749 | tests\run_validation_2D_backend.m | .m | 3480 | 2026-06-27T06:40:37.499234+00:00 |
| 2750 | tests\run_validation_2D_plate.m | .m | 7440 | 2026-06-27T08:04:12.206905+00:00 |
| 2751 | tests\supplement_1D_cases.m | .m | 17454 | 2026-07-01T05:29:48.901053+00:00 |
| 2752 | tests\test_heatFluxModel.m | .m | 1276 | 2026-07-09T04:54:12.139705+00:00 |
| 2753 | tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-09T04:54:12.097704+00:00 |
| 2754 | tests\validate_result_physics.m | .m | 17344 | 2026-07-01T07:32:48.339494+00:00 |
| 2755 | TIV_1D_Code_Review_Report.md | .md | 11455 | 2026-07-01T05:27:21.071021+00:00 |
| 2756 | TIV_2D_Backend_Diagnosis.md | .md | 6218 | 2026-06-27T07:43:16.272953+00:00 |
| 2757 | TIV_2D_Code_Analysis_Plan.md | .md | 6782 | 2026-06-27T14:30:13.817889+00:00 |
| 2758 | TIV_2D_GUI_Analysis_v2.md | .md | 15427 | 2026-06-27T09:17:48.331970+00:00 |
| 2759 | TIV_2D_GUI_Audit_Report.md | .md | 9075 | 2026-06-27T16:27:48.696145+00:00 |
| 2760 | TIV_2D_GUI_Design.md | .md | 19946 | 2026-06-27T06:32:56.722216+00:00 |
| 2761 | TIV_2D_GUI_Display_Fix_Plan.md | .md | 3247 | 2026-06-28T04:15:11.980177+00:00 |
| 2762 | TIV_2D_GUI_Reconstruction_Plan.md | .md | 19093 | 2026-06-27T07:04:20.236315+00:00 |
| 2763 | TIV_2D_Plate_Design.md | .md | 15908 | 2026-06-27T03:57:54.120901+00:00 |
| 2764 | TIV_2D_Plate_Module_Design.md | .md | 26009 | 2026-06-27T04:25:19.268198+00:00 |
| 2765 | TIV_3D_Truss_Frame_Design.md | .md | 19123 | 2026-06-27T04:19:37.060093+00:00 |
| 2766 | TIV_Extension_Plan.md | .md | 8638 | 2026-06-27T03:48:51.766914+00:00 |
| 2767 | TIV_Project\apps\ThermalResponseAnalysisSystem_v25.m | .m | 209407 | 2026-07-22T09:51:09.732401+00:00 |
| 2768 | TIV_Project\apps\TIV_2D_GUI.m | .m | 39421 | 2026-07-26T04:21:42.308055+00:00 |
| 2769 | TIV_Project\apps\TIV_2D_GUI_original.m | .m | 31044 | 2026-07-23T12:48:25.604123+00:00 |
| 2770 | TIV_Project\backup_before_2D_physical_fix\apps\ThermalResponseAnalysisSystem_v25.m | .m | 209407 | 2026-07-24T15:22:25.171677+00:00 |
| 2771 | TIV_Project\backup_before_2D_physical_fix\apps\TIV_2D_GUI.m | .m | 32249 | 2026-07-24T15:22:25.172675+00:00 |
| 2772 | TIV_Project\backup_before_2D_physical_fix\apps\TIV_2D_GUI_original.m | .m | 31044 | 2026-07-24T15:22:25.173676+00:00 |
| 2773 | TIV_Project\backup_before_2D_physical_fix\src\common\compute_heat_flux_profile.m | .m | 8372 | 2026-07-24T15:22:25.113671+00:00 |
| 2774 | TIV_Project\backup_before_2D_physical_fix\src\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-24T15:22:25.103670+00:00 |
| 2775 | TIV_Project\backup_before_2D_physical_fix\src\common\daf_f_spectral.m | .m | 2742 | 2026-07-24T15:22:25.108672+00:00 |
| 2776 | TIV_Project\backup_before_2D_physical_fix\src\common\export_results.m | .m | 1597 | 2026-07-24T15:22:25.102670+00:00 |
| 2777 | TIV_Project\backup_before_2D_physical_fix\src\common\fft_analysis.m | .m | 3199 | 2026-07-24T15:22:25.107671+00:00 |
| 2778 | TIV_Project\backup_before_2D_physical_fix\src\common\get_plot_colors.m | .m | 293 | 2026-07-24T15:22:25.114671+00:00 |
| 2779 | TIV_Project\backup_before_2D_physical_fix\src\common\get_plot_linestyles.m | .m | 135 | 2026-07-24T15:22:25.105672+00:00 |
| 2780 | TIV_Project\backup_before_2D_physical_fix\src\common\gravity_correction_factor.m | .m | 3754 | 2026-07-24T15:22:25.099670+00:00 |
| 2781 | TIV_Project\backup_before_2D_physical_fix\src\common\heat_flux_value.m | .m | 1099 | 2026-07-24T15:22:25.101670+00:00 |
| 2782 | TIV_Project\backup_before_2D_physical_fix\src\common\journal_plot_style.m | .m | 1215 | 2026-07-24T15:22:25.100669+00:00 |
| 2783 | TIV_Project\backup_before_2D_physical_fix\src\common\material_database.m | .m | 4602 | 2026-07-24T15:22:25.101670+00:00 |
| 2784 | TIV_Project\backup_before_2D_physical_fix\src\common\newmark_full.m | .m | 529 | 2026-07-24T15:22:25.106671+00:00 |
| 2785 | TIV_Project\backup_before_2D_physical_fix\src\common\newmark_solver.m | .m | 422 | 2026-07-24T15:22:25.110672+00:00 |
| 2786 | TIV_Project\backup_before_2D_physical_fix\src\common\newmark_step.m | .m | 725 | 2026-07-24T15:22:25.114671+00:00 |
| 2787 | TIV_Project\backup_before_2D_physical_fix\src\common\orbit_presets.m | .m | 4183 | 2026-07-24T15:22:25.111670+00:00 |
| 2788 | TIV_Project\backup_before_2D_physical_fix\src\common\parse_numeric_vector3.m | .m | 2467 | 2026-07-24T15:22:25.105672+00:00 |
| 2789 | TIV_Project\backup_before_2D_physical_fix\src\common\save_figure.m | .m | 372 | 2026-07-24T15:22:25.104671+00:00 |
| 2790 | TIV_Project\backup_before_2D_physical_fix\src\common\set_journal_style.m | .m | 424 | 2026-07-24T15:22:25.104671+00:00 |
| 2791 | TIV_Project\backup_before_2D_physical_fix\src\common\stable_linear_solve.m | .m | 752 | 2026-07-24T15:22:25.106671+00:00 |
| 2792 | TIV_Project\backup_before_2D_physical_fix\src\common\stable_solve.m | .m | 192 | 2026-07-24T15:22:25.108672+00:00 |
| 2793 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\assemble_thermal_load_global.m | .m | 820 | 2026-07-24T15:22:25.119671+00:00 |
| 2794 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-24T15:22:25.120671+00:00 |
| 2795 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-24T15:22:25.118672+00:00 |
| 2796 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\compute_2d_boley_metrics.m | .m | 4011 | 2026-07-24T15:22:25.122672+00:00 |
| 2797 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\compute_2d_daf_zones.m | .m | 252 | 2026-07-24T15:22:25.125671+00:00 |
| 2798 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\compute_modal_coupling_matrix.m | .m | 599 | 2026-07-24T15:22:25.116671+00:00 |
| 2799 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\compute_thermal_structural_modes.m | .m | 2795 | 2026-07-24T15:22:25.121671+00:00 |
| 2800 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\computeDAFAlpha2D.m | .m | 9559 | 2026-07-24T15:22:25.122672+00:00 |
| 2801 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-24T15:22:25.124672+00:00 |
| 2802 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\computeThermalStress2D.m | .m | 3208 | 2026-07-24T15:22:25.117671+00:00 |
| 2803 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\consistent_gravity_load_element.m | .m | 787 | 2026-07-24T15:22:25.123672+00:00 |
| 2804 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\consistent_thermal_load_element.m | .m | 1393 | 2026-07-24T15:22:25.117671+00:00 |
| 2805 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\coupling\map_temperature_to_thermal_load.m | .m | 277 | 2026-07-24T15:22:25.125671+00:00 |
| 2806 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\geometry\build_rectangular_plate_mesh.m | .m | 3144 | 2026-07-24T15:22:25.129671+00:00 |
| 2807 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\geometry\build_shallow_shell_mesh.m | .m | 441 | 2026-07-24T15:22:25.128672+00:00 |
| 2808 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\geometry\define_plate_boundary.m | .m | 5566 | 2026-07-24T15:22:25.128672+00:00 |
| 2809 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\laminate\compute_laminate_abd.m | .m | 4756 | 2026-07-24T15:22:25.151672+00:00 |
| 2810 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\laminate\compute_laminate_shear_matrix.m | .m | 1949 | 2026-07-24T15:22:25.148671+00:00 |
| 2811 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\laminate\compute_thermal_resultants.m | .m | 1651 | 2026-07-24T15:22:25.149671+00:00 |
| 2812 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\laminate\transform_lamina_properties.m | .m | 3149 | 2026-07-24T15:22:25.150671+00:00 |
| 2813 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\nonlinear\check_consistent_tangent.m | .m | 2052 | 2026-07-24T15:22:25.131674+00:00 |
| 2814 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\nonlinear\element_mindlin_vk_q4.m | .m | 7354 | 2026-07-24T15:22:25.132670+00:00 |
| 2815 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-24T15:22:25.143671+00:00 |
| 2816 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate\apply_plate_bc.m | .m | 1336 | 2026-07-24T15:22:25.140671+00:00 |
| 2817 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate\assemble_plate_system.m | .m | 3134 | 2026-07-24T15:22:25.139671+00:00 |
| 2818 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate\element_mass_plate_q4.m | .m | 331 | 2026-07-24T15:22:25.141671+00:00 |
| 2819 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate\element_mindlin_q4.m | .m | 8053 | 2026-07-24T15:22:25.140671+00:00 |
| 2820 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate\solve_plate_modes.m | .m | 3059 | 2026-07-24T15:22:25.142672+00:00 |
| 2821 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate_params.m | .m | 8197 | 2026-07-24T15:22:25.130671+00:00 |
| 2822 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plate_solver_2D_robust.m | .m | 13948 | 2026-07-24T15:22:25.147672+00:00 |
| 2823 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\plot_2D_results.m | .m | 9217 | 2026-07-24T15:22:25.127673+00:00 |
| 2824 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-24T15:22:25.126671+00:00 |
| 2825 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\run_tiv_2d_case.m | .m | 14107 | 2026-07-24T15:22:25.148671+00:00 |
| 2826 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\shell\assemble_shell_system.m | .m | 443 | 2026-07-24T15:22:25.145671+00:00 |
| 2827 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\shell\compute_curvature_terms.m | .m | 407 | 2026-07-24T15:22:25.144672+00:00 |
| 2828 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\shell\element_shallow_shell_q4.m | .m | 497 | 2026-07-24T15:22:25.146672+00:00 |
| 2829 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\solve_plate_transient.m | .m | 8419 | 2026-07-24T15:22:25.138670+00:00 |
| 2830 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\compute_thermal_geometric_stiffness.m | .m | 4859 | 2026-07-24T15:22:25.137674+00:00 |
| 2831 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-24T15:22:25.133671+00:00 |
| 2832 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\solve_nonlinear_transient_plate.m | .m | 5926 | 2026-07-24T15:22:25.136671+00:00 |
| 2833 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\solve_postbuckling_equilibrium.m | .m | 6739 | 2026-07-24T15:22:25.134670+00:00 |
| 2834 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\solve_prebuckling_state.m | .m | 2954 | 2026-07-24T15:22:25.135671+00:00 |
| 2835 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\solve_prestressed_modes.m | .m | 1178 | 2026-07-24T15:22:25.134670+00:00 |
| 2836 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\solve_thermal_buckling.m | .m | 249 | 2026-07-24T15:22:25.138670+00:00 |
| 2837 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\stability\solve_thermal_buckling_eigen.m | .m | 2313 | 2026-07-24T15:22:25.136671+00:00 |
| 2838 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\apply_radiation_boundary.m | .m | 1696 | 2026-07-24T15:22:25.152671+00:00 |
| 2839 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\assemble_thermal_2d.m | .m | 5947 | 2026-07-24T15:22:25.156671+00:00 |
| 2840 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\build_surface_heat_flux.m | .m | 248 | 2026-07-24T15:22:25.159671+00:00 |
| 2841 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\compute_2D_thermal_load.m | .m | 3170 | 2026-07-24T15:22:25.155671+00:00 |
| 2842 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\element_heat_q4.m | .m | 5492 | 2026-07-24T15:22:25.156671+00:00 |
| 2843 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\heatFluxModel.m | .m | 4777 | 2026-07-24T15:22:25.154672+00:00 |
| 2844 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\heatFluxModel2D.m | .m | 5203 | 2026-07-24T15:22:25.157672+00:00 |
| 2845 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\recover_through_thickness_temperature.m | .m | 1776 | 2026-07-24T15:22:25.152671+00:00 |
| 2846 | TIV_Project\backup_before_2D_physical_fix\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 7252 | 2026-07-24T15:22:25.153672+00:00 |
| 2847 | TIV_Project\backup_before_2D_physical_fix\src\plotting\plot_buckling_path.m | .m | 298 | 2026-07-24T15:22:25.164677+00:00 |
| 2848 | TIV_Project\backup_before_2D_physical_fix\src\plotting\plot_deflection_surface.m | .m | 1867 | 2026-07-24T15:22:25.161672+00:00 |
| 2849 | TIV_Project\backup_before_2D_physical_fix\src\plotting\plot_frequency_temperature.m | .m | 346 | 2026-07-24T15:22:25.162676+00:00 |
| 2850 | TIV_Project\backup_before_2D_physical_fix\src\plotting\plot_modal_energy_map.m | .m | 400 | 2026-07-24T15:22:25.163676+00:00 |
| 2851 | TIV_Project\backup_before_2D_physical_fix\src\plotting\plot_modal_shapes_2d.m | .m | 339 | 2026-07-24T15:22:25.160671+00:00 |
| 2852 | TIV_Project\backup_before_2D_physical_fix\src\plotting\plot_temperature_contour.m | .m | 2825 | 2026-07-24T15:22:25.161672+00:00 |
| 2853 | TIV_Project\backup_before_2D_physical_fix\src\utils\audit_units.m | .m | 3174 | 2026-07-24T15:22:25.166676+00:00 |
| 2854 | TIV_Project\backup_before_2D_physical_fix\src\utils\build_case_def_2d.m | .m | 1407 | 2026-07-24T15:22:25.165677+00:00 |
| 2855 | TIV_Project\backup_before_2D_physical_fix\src\utils\export_results_2d.m | .m | 2657 | 2026-07-24T15:22:25.168676+00:00 |
| 2856 | TIV_Project\backup_before_2D_physical_fix\src\utils\showAll_v6.m | .m | 6875 | 2026-07-24T15:22:25.167677+00:00 |
| 2857 | TIV_Project\backup_before_2D_physical_fix\src\utils\validate_case_2d.m | .m | 5773 | 2026-07-24T15:22:25.168676+00:00 |
| 2858 | TIV_Project\backup_before_2D_physical_fix\tests\compare_2D_with_literature.m | .m | 13877 | 2026-07-24T15:22:25.181628+00:00 |
| 2859 | TIV_Project\backup_before_2D_physical_fix\tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-24T15:22:25.177817+00:00 |
| 2860 | TIV_Project\backup_before_2D_physical_fix\tests\run_validation_2D_backend.m | .m | 3480 | 2026-07-24T15:22:25.175677+00:00 |
| 2861 | TIV_Project\backup_before_2D_physical_fix\tests\run_validation_2D_plate.m | .m | 7440 | 2026-07-24T15:22:25.181124+00:00 |
| 2862 | TIV_Project\backup_before_2D_physical_fix\tests\test_heat_transient_through_thickness.m | .m | 3668 | 2026-07-24T15:22:25.186917+00:00 |
| 2863 | TIV_Project\backup_before_2D_physical_fix\tests\test_heatFluxModel.m | .m | 1276 | 2026-07-24T15:22:25.178817+00:00 |
| 2864 | TIV_Project\backup_before_2D_physical_fix\tests\test_mindlin_modes_ssss.m | .m | 4409 | 2026-07-24T15:22:25.184410+00:00 |
| 2865 | TIV_Project\backup_before_2D_physical_fix\tests\test_mindlin_static_ssss.m | .m | 5520 | 2026-07-24T15:22:25.184914+00:00 |
| 2866 | TIV_Project\backup_before_2D_physical_fix\tests\test_nl0_linear_foundations.m | .m | 4387 | 2026-07-24T15:22:25.179818+00:00 |
| 2867 | TIV_Project\backup_before_2D_physical_fix\tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-24T15:22:25.182635+00:00 |
| 2868 | TIV_Project\backup_before_2D_physical_fix\tests\test_thermal_buckling_ssss_immovable.m | .m | 3091 | 2026-07-24T15:22:25.174676+00:00 |
| 2869 | TIV_Project\backup_before_2D_physical_fix\tests\test_uniform_free_thermal_expansion.m | .m | 2055 | 2026-07-24T15:22:25.184914+00:00 |
| 2870 | TIV_Project\backup_before_2D_physical_fix\tests\test_vk_linear_limit.m | .m | 2037 | 2026-07-24T15:22:25.176678+00:00 |
| 2871 | TIV_Project\backup_before_2D_physical_fix\tests\validate_result_physics.m | .m | 17344 | 2026-07-24T15:22:25.185917+00:00 |
| 2872 | TIV_Project\backup_before_GUI_v51_refactor\apps\ThermalResponseAnalysisSystem_v25.m | .m | 209407 | 2026-07-25T03:43:28.187285+00:00 |
| 2873 | TIV_Project\backup_before_GUI_v51_refactor\apps\TIV_2D_GUI.m | .m | 33612 | 2026-07-25T03:43:28.188284+00:00 |
| 2874 | TIV_Project\backup_before_GUI_v51_refactor\apps\TIV_2D_GUI_original.m | .m | 31044 | 2026-07-25T03:43:28.197285+00:00 |
| 2875 | TIV_Project\backup_before_GUI_v51_refactor\src\common\compute_heat_flux_profile.m | .m | 8372 | 2026-07-25T03:43:28.044281+00:00 |
| 2876 | TIV_Project\backup_before_GUI_v51_refactor\src\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-25T03:43:28.005282+00:00 |
| 2877 | TIV_Project\backup_before_GUI_v51_refactor\src\common\daf_f_spectral.m | .m | 2742 | 2026-07-25T03:43:28.024282+00:00 |
| 2878 | TIV_Project\backup_before_GUI_v51_refactor\src\common\export_results.m | .m | 1597 | 2026-07-25T03:43:27.998282+00:00 |
| 2879 | TIV_Project\backup_before_GUI_v51_refactor\src\common\fft_analysis.m | .m | 3199 | 2026-07-25T03:43:28.017282+00:00 |
| 2880 | TIV_Project\backup_before_GUI_v51_refactor\src\common\get_plot_colors.m | .m | 293 | 2026-07-25T03:43:28.046282+00:00 |
| 2881 | TIV_Project\backup_before_GUI_v51_refactor\src\common\get_plot_linestyles.m | .m | 135 | 2026-07-25T03:43:28.007282+00:00 |
| 2882 | TIV_Project\backup_before_GUI_v51_refactor\src\common\gravity_correction_factor.m | .m | 3754 | 2026-07-25T03:43:27.982774+00:00 |
| 2883 | TIV_Project\backup_before_GUI_v51_refactor\src\common\heat_flux_value.m | .m | 1099 | 2026-07-25T03:43:27.991282+00:00 |
| 2884 | TIV_Project\backup_before_GUI_v51_refactor\src\common\journal_plot_style.m | .m | 1215 | 2026-07-25T03:43:27.983774+00:00 |
| 2885 | TIV_Project\backup_before_GUI_v51_refactor\src\common\material_database.m | .m | 4602 | 2026-07-25T03:43:27.991282+00:00 |
| 2886 | TIV_Project\backup_before_GUI_v51_refactor\src\common\newmark_full.m | .m | 529 | 2026-07-25T03:43:28.010282+00:00 |
| 2887 | TIV_Project\backup_before_GUI_v51_refactor\src\common\newmark_solver.m | .m | 422 | 2026-07-25T03:43:28.026282+00:00 |
| 2888 | TIV_Project\backup_before_GUI_v51_refactor\src\common\newmark_step.m | .m | 725 | 2026-07-25T03:43:28.045282+00:00 |
| 2889 | TIV_Project\backup_before_GUI_v51_refactor\src\common\orbit_presets.m | .m | 4183 | 2026-07-25T03:43:28.037282+00:00 |
| 2890 | TIV_Project\backup_before_GUI_v51_refactor\src\common\parse_numeric_vector3.m | .m | 2467 | 2026-07-25T03:43:28.008282+00:00 |
| 2891 | TIV_Project\backup_before_GUI_v51_refactor\src\common\save_figure.m | .m | 372 | 2026-07-25T03:43:28.006282+00:00 |
| 2892 | TIV_Project\backup_before_GUI_v51_refactor\src\common\set_journal_style.m | .m | 424 | 2026-07-25T03:43:28.006282+00:00 |
| 2893 | TIV_Project\backup_before_GUI_v51_refactor\src\common\stable_linear_solve.m | .m | 752 | 2026-07-25T03:43:28.009282+00:00 |
| 2894 | TIV_Project\backup_before_GUI_v51_refactor\src\common\stable_solve.m | .m | 192 | 2026-07-25T03:43:28.025282+00:00 |
| 2895 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\assemble_thermal_load_global.m | .m | 820 | 2026-07-25T03:43:28.056282+00:00 |
| 2896 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-25T03:43:28.064281+00:00 |
| 2897 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-25T03:43:28.055282+00:00 |
| 2898 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\compute_2d_boley_metrics.m | .m | 4011 | 2026-07-25T03:43:28.074282+00:00 |
| 2899 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\compute_2d_daf_zones.m | .m | 252 | 2026-07-25T03:43:28.082282+00:00 |
| 2900 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\compute_modal_coupling_matrix.m | .m | 599 | 2026-07-25T03:43:28.048283+00:00 |
| 2901 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\compute_thermal_structural_modes.m | .m | 2795 | 2026-07-25T03:43:28.065282+00:00 |
| 2902 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\computeDAFAlpha2D.m | .m | 9559 | 2026-07-25T03:43:28.072282+00:00 |
| 2903 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-25T03:43:28.081282+00:00 |
| 2904 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\computeThermalStress2D.m | .m | 3208 | 2026-07-25T03:43:28.048283+00:00 |
| 2905 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\consistent_gravity_load_element.m | .m | 787 | 2026-07-25T03:43:28.074282+00:00 |
| 2906 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\consistent_thermal_load_element.m | .m | 2069 | 2026-07-25T03:43:28.057282+00:00 |
| 2907 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\coupling\map_temperature_to_thermal_load.m | .m | 277 | 2026-07-25T03:43:28.083282+00:00 |
| 2908 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\geometry\build_rectangular_plate_mesh.m | .m | 3144 | 2026-07-25T03:43:28.094282+00:00 |
| 2909 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\geometry\build_shallow_shell_mesh.m | .m | 441 | 2026-07-25T03:43:28.092282+00:00 |
| 2910 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\geometry\define_plate_boundary.m | .m | 5566 | 2026-07-25T03:43:28.093282+00:00 |
| 2911 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\laminate\compute_laminate_abd.m | .m | 4756 | 2026-07-25T03:43:28.142283+00:00 |
| 2912 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\laminate\compute_laminate_shear_matrix.m | .m | 1949 | 2026-07-25T03:43:28.139284+00:00 |
| 2913 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\laminate\compute_thermal_resultants.m | .m | 1651 | 2026-07-25T03:43:28.140283+00:00 |
| 2914 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\laminate\transform_lamina_properties.m | .m | 3149 | 2026-07-25T03:43:28.141285+00:00 |
| 2915 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\nonlinear\check_consistent_tangent.m | .m | 2052 | 2026-07-25T03:43:28.102285+00:00 |
| 2916 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\nonlinear\element_mindlin_vk_q4.m | .m | 7354 | 2026-07-25T03:43:28.103283+00:00 |
| 2917 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-25T03:43:28.128286+00:00 |
| 2918 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate\apply_plate_bc.m | .m | 1336 | 2026-07-25T03:43:28.120285+00:00 |
| 2919 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate\assemble_plate_system.m | .m | 3134 | 2026-07-25T03:43:28.118285+00:00 |
| 2920 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate\element_mass_plate_q4.m | .m | 331 | 2026-07-25T03:43:28.120285+00:00 |
| 2921 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate\element_mindlin_q4.m | .m | 8053 | 2026-07-25T03:43:28.119285+00:00 |
| 2922 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate\solve_plate_modes.m | .m | 3059 | 2026-07-25T03:43:28.121285+00:00 |
| 2923 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate_params.m | .m | 8197 | 2026-07-25T03:43:28.101285+00:00 |
| 2924 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plate_solver_2D_robust.m | .m | 13948 | 2026-07-25T03:43:28.137283+00:00 |
| 2925 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\plot_2D_results.m | .m | 9217 | 2026-07-25T03:43:28.091282+00:00 |
| 2926 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-25T03:43:28.090282+00:00 |
| 2927 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\run_tiv_2d_case.m | .m | 14107 | 2026-07-25T03:43:28.138284+00:00 |
| 2928 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\shell\assemble_shell_system.m | .m | 443 | 2026-07-25T03:43:28.130283+00:00 |
| 2929 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\shell\compute_curvature_terms.m | .m | 407 | 2026-07-25T03:43:28.129286+00:00 |
| 2930 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\shell\element_shallow_shell_q4.m | .m | 497 | 2026-07-25T03:43:28.131283+00:00 |
| 2931 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\solve_plate_transient.m | .m | 8419 | 2026-07-25T03:43:28.117283+00:00 |
| 2932 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\compute_thermal_geometric_stiffness.m | .m | 4859 | 2026-07-25T03:43:28.115284+00:00 |
| 2933 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-25T03:43:28.110285+00:00 |
| 2934 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\solve_nonlinear_transient_plate.m | .m | 5926 | 2026-07-25T03:43:28.114286+00:00 |
| 2935 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\solve_postbuckling_equilibrium.m | .m | 6739 | 2026-07-25T03:43:28.112285+00:00 |
| 2936 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\solve_prebuckling_state.m | .m | 2954 | 2026-07-25T03:43:28.113285+00:00 |
| 2937 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\solve_prestressed_modes.m | .m | 1178 | 2026-07-25T03:43:28.111285+00:00 |
| 2938 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\solve_thermal_buckling.m | .m | 249 | 2026-07-25T03:43:28.116286+00:00 |
| 2939 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\stability\solve_thermal_buckling_eigen.m | .m | 2313 | 2026-07-25T03:43:28.114286+00:00 |
| 2940 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\apply_radiation_boundary.m | .m | 1696 | 2026-07-25T03:43:28.143286+00:00 |
| 2941 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\assemble_surface_radiation_q4.m | .m | 2565 | 2026-07-25T03:43:28.147285+00:00 |
| 2942 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\assemble_thermal_2d.m | .m | 5947 | 2026-07-25T03:43:28.156285+00:00 |
| 2943 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\build_surface_heat_flux.m | .m | 248 | 2026-07-25T03:43:28.164283+00:00 |
| 2944 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\compute_2D_thermal_load.m | .m | 3170 | 2026-07-25T03:43:28.154285+00:00 |
| 2945 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\element_heat_q4.m | .m | 5492 | 2026-07-25T03:43:28.155285+00:00 |
| 2946 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\heatFluxModel.m | .m | 4777 | 2026-07-25T03:43:28.153283+00:00 |
| 2947 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\heatFluxModel2D.m | .m | 5203 | 2026-07-25T03:43:28.163283+00:00 |
| 2948 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\recover_through_thickness_temperature.m | .m | 1776 | 2026-07-25T03:43:28.145284+00:00 |
| 2949 | TIV_Project\backup_before_GUI_v51_refactor\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 7351 | 2026-07-25T03:43:28.146284+00:00 |
| 2950 | TIV_Project\backup_before_GUI_v51_refactor\src\plotting\plot_buckling_path.m | .m | 298 | 2026-07-25T03:43:28.170284+00:00 |
| 2951 | TIV_Project\backup_before_GUI_v51_refactor\src\plotting\plot_deflection_surface.m | .m | 1867 | 2026-07-25T03:43:28.167284+00:00 |
| 2952 | TIV_Project\backup_before_GUI_v51_refactor\src\plotting\plot_frequency_temperature.m | .m | 346 | 2026-07-25T03:43:28.168284+00:00 |
| 2953 | TIV_Project\backup_before_GUI_v51_refactor\src\plotting\plot_modal_energy_map.m | .m | 400 | 2026-07-25T03:43:28.168284+00:00 |
| 2954 | TIV_Project\backup_before_GUI_v51_refactor\src\plotting\plot_modal_shapes_2d.m | .m | 339 | 2026-07-25T03:43:28.165282+00:00 |
| 2955 | TIV_Project\backup_before_GUI_v51_refactor\src\plotting\plot_temperature_contour.m | .m | 2825 | 2026-07-25T03:43:28.166284+00:00 |
| 2956 | TIV_Project\backup_before_GUI_v51_refactor\src\utils\audit_units.m | .m | 3174 | 2026-07-25T03:43:28.172284+00:00 |
| 2957 | TIV_Project\backup_before_GUI_v51_refactor\src\utils\build_case_def_2d.m | .m | 1407 | 2026-07-25T03:43:28.171285+00:00 |
| 2958 | TIV_Project\backup_before_GUI_v51_refactor\src\utils\export_results_2d.m | .m | 2657 | 2026-07-25T03:43:28.175284+00:00 |
| 2959 | TIV_Project\backup_before_GUI_v51_refactor\src\utils\select_observation_nodes_2d.m | .m | 2381 | 2026-07-25T03:43:28.172284+00:00 |
| 2960 | TIV_Project\backup_before_GUI_v51_refactor\src\utils\showAll_v6.m | .m | 6875 | 2026-07-25T03:43:28.173283+00:00 |
| 2961 | TIV_Project\backup_before_GUI_v51_refactor\src\utils\validate_case_2d.m | .m | 5773 | 2026-07-25T03:43:28.174284+00:00 |
| 2962 | TIV_Project\backup_before_GUI_v51_refactor\tests\compare_2D_with_literature.m | .m | 13877 | 2026-07-25T03:43:28.228282+00:00 |
| 2963 | TIV_Project\backup_before_GUI_v51_refactor\tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-25T03:43:28.210284+00:00 |
| 2964 | TIV_Project\backup_before_GUI_v51_refactor\tests\run_validation_2D_backend.m | .m | 3480 | 2026-07-25T03:43:28.201284+00:00 |
| 2965 | TIV_Project\backup_before_GUI_v51_refactor\tests\run_validation_2D_plate.m | .m | 7440 | 2026-07-25T03:43:28.221285+00:00 |
| 2966 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_heat_transient_through_thickness.m | .m | 3668 | 2026-07-25T03:43:28.245282+00:00 |
| 2967 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_heatFluxModel.m | .m | 1276 | 2026-07-25T03:43:28.219284+00:00 |
| 2968 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_mindlin_modes_ssss.m | .m | 4409 | 2026-07-25T03:43:28.236283+00:00 |
| 2969 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_mindlin_static_ssss.m | .m | 5520 | 2026-07-25T03:43:28.238285+00:00 |
| 2970 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_nl0_linear_foundations.m | .m | 4387 | 2026-07-25T03:43:28.220284+00:00 |
| 2971 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-25T03:43:28.235283+00:00 |
| 2972 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_thermal_buckling_ssss_immovable.m | .m | 3091 | 2026-07-25T03:43:28.199286+00:00 |
| 2973 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_uniform_free_thermal_expansion.m | .m | 2055 | 2026-07-25T03:43:28.237285+00:00 |
| 2974 | TIV_Project\backup_before_GUI_v51_refactor\tests\test_vk_linear_limit.m | .m | 2037 | 2026-07-25T03:43:28.202284+00:00 |
| 2975 | TIV_Project\backup_before_GUI_v51_refactor\tests\validate_result_physics.m | .m | 17344 | 2026-07-25T03:43:28.244284+00:00 |
| 2976 | TIV_Project\backup_before_GUI_v53_optimization_20260725\apps\TIV_2D_GUI.m | .m | 34713 | 2026-07-25T03:48:18.671355+00:00 |
| 2977 | TIV_Project\backup_before_GUI_v53_optimization_20260725\src\model_2D\plate\solve_plate_modes.m | .m | 3059 | 2026-07-22T04:25:47.459844+00:00 |
| 2978 | TIV_Project\backup_before_GUI_v53_optimization_20260725\src\model_2D\run_tiv_2d_case.m | .m | 14388 | 2026-07-25T12:23:06.211235+00:00 |
| 2979 | TIV_Project\backup_before_GUI_v53_optimization_20260725\src\model_2D\solve_plate_transient.m | .m | 8419 | 2026-07-22T11:17:32.212626+00:00 |
| 2980 | TIV_Project\backup_before_GUI_v53_optimization_20260725\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 7218 | 2026-07-25T08:43:30.032544+00:00 |
| 2981 | TIV_Project\backup_before_GUI_v53_optimization_20260725\src\utils\select_observation_nodes_2d.m | .m | 2381 | 2026-07-24T15:23:34.681293+00:00 |
| 2982 | TIV_Project\backup_before_GUI_v53_optimization_20260725\src\utils\showAll_v6.m | .m | 6875 | 2026-07-23T14:53:19.323238+00:00 |
| 2983 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\apps\TIV_2D_GUI.m | .m | 35123 | 2026-07-25T15:14:58.702074+00:00 |
| 2984 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\model_2D\nonlinear\check_consistent_tangent.m | .m | 2052 | 2026-07-23T13:59:23.244413+00:00 |
| 2985 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\model_2D\nonlinear\element_mindlin_vk_q4.m | .m | 7354 | 2026-07-23T13:45:24.639961+00:00 |
| 2986 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\model_2D\run_tiv_2d_case.m | .m | 16892 | 2026-07-25T15:15:16.520216+00:00 |
| 2987 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\model_2D\solve_plate_transient.m | .m | 10612 | 2026-07-25T15:09:59.396232+00:00 |
| 2988 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 7611 | 2026-07-25T15:15:53.401084+00:00 |
| 2989 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\utils\export_results_2d.m | .m | 2657 | 2026-07-22T04:34:09.475601+00:00 |
| 2990 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\src\utils\showAll_v6.m | .m | 7209 | 2026-07-25T15:02:57.103816+00:00 |
| 2991 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\tests\test_gui_optimized_contract.m | .m | 3532 | 2026-07-25T15:08:27.156084+00:00 |
| 2992 | TIV_Project\backup_before_GUI_v54_repro_fix_20260726\tests\test_vk_linear_limit.m | .m | 2037 | 2026-07-23T14:36:34.151563+00:00 |
| 2993 | TIV_Project\backup_before_strict_2D_refactor\apps\ThermalResponseAnalysisSystem_v25.m | .m | 209407 | 2026-07-25T06:03:13.390724+00:00 |
| 2994 | TIV_Project\backup_before_strict_2D_refactor\apps\TIV_2D_GUI.m | .m | 34713 | 2026-07-25T06:03:13.388724+00:00 |
| 2995 | TIV_Project\backup_before_strict_2D_refactor\apps\TIV_2D_GUI_original.m | .m | 31044 | 2026-07-25T06:03:13.391724+00:00 |
| 2996 | TIV_Project\backup_before_strict_2D_refactor\examples\cylindrical_shell_panel\README.md | .md | 149 | 2026-07-25T06:03:13.502594+00:00 |
| 2997 | TIV_Project\backup_before_strict_2D_refactor\examples\honeycomb_solar_array\README.md | .md | 189 | 2026-07-25T06:03:13.485595+00:00 |
| 2998 | TIV_Project\backup_before_strict_2D_refactor\examples\isotropic_square_plate\example_2D_plate_TIV.m | .m | 829 | 2026-07-25T06:03:13.500595+00:00 |
| 2999 | TIV_Project\backup_before_strict_2D_refactor\examples\isotropic_square_plate\run_2D_TIV_optimized.m | .m | 11772 | 2026-07-25T06:03:13.493595+00:00 |
| 3000 | TIV_Project\backup_before_strict_2D_refactor\examples\laminated_plate\README.md | .md | 173 | 2026-07-25T06:03:13.503595+00:00 |
| 3001 | TIV_Project\backup_before_strict_2D_refactor\legacy\grillage_screening_solver.m | .m | 13948 | 2026-07-25T06:03:13.531595+00:00 |
| 3002 | TIV_Project\backup_before_strict_2D_refactor\legacy\plate_analysis_modules.m | .m | 7466 | 2026-07-25T06:03:13.538602+00:00 |
| 3003 | TIV_Project\backup_before_strict_2D_refactor\legacy\plate_export.m | .m | 9466 | 2026-07-25T06:03:13.545608+00:00 |
| 3004 | TIV_Project\backup_before_strict_2D_refactor\legacy\plate_static_demo.m | .m | 13553 | 2026-07-25T06:03:13.551605+00:00 |
| 3005 | TIV_Project\backup_before_strict_2D_refactor\legacy\solve_2D_TIV_response_legacy.m | .m | 6906 | 2026-07-25T06:03:13.560235+00:00 |
| 3006 | TIV_Project\backup_before_strict_2D_refactor\reports\checkcode_before.txt | .txt | 0 | 2026-07-25T06:03:13.504599+00:00 |
| 3007 | TIV_Project\backup_before_strict_2D_refactor\reports\checkcode_summary.txt | .txt | 0 | 2026-07-25T06:03:13.516596+00:00 |
| 3008 | TIV_Project\backup_before_strict_2D_refactor\reports\CODE_AUDIT_2D_BEFORE_FIX.md | .md | 2774 | 2026-07-25T06:03:13.505594+00:00 |
| 3009 | TIV_Project\backup_before_strict_2D_refactor\reports\file_change_manifest.csv | .csv | 2659 | 2026-07-25T06:03:13.515596+00:00 |
| 3010 | TIV_Project\backup_before_strict_2D_refactor\reports\function_shadowing_audit.txt | .txt | 259 | 2026-07-25T06:03:13.512596+00:00 |
| 3011 | TIV_Project\backup_before_strict_2D_refactor\reports\GUI_2D_CHANGELOG.md | .md | 2651 | 2026-07-25T06:03:13.513594+00:00 |
| 3012 | TIV_Project\backup_before_strict_2D_refactor\reports\GUI_FUNCTION_SHADOWING_AUDIT.txt | .txt | 702 | 2026-07-25T06:03:13.506594+00:00 |
| 3013 | TIV_Project\backup_before_strict_2D_refactor\reports\test_summary.txt | .txt | 2253 | 2026-07-25T06:03:13.515596+00:00 |
| 3014 | TIV_Project\backup_before_strict_2D_refactor\reports\TIV_2D_refactor_report.md | .md | 5398 | 2026-07-25T06:03:13.513594+00:00 |
| 3015 | TIV_Project\backup_before_strict_2D_refactor\src\common\compute_heat_flux_profile.m | .m | 8372 | 2026-07-25T06:03:13.406590+00:00 |
| 3016 | TIV_Project\backup_before_strict_2D_refactor\src\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-25T06:03:13.396724+00:00 |
| 3017 | TIV_Project\backup_before_strict_2D_refactor\src\common\daf_f_spectral.m | .m | 2742 | 2026-07-25T06:03:13.401733+00:00 |
| 3018 | TIV_Project\backup_before_strict_2D_refactor\src\common\export_results.m | .m | 1597 | 2026-07-25T06:03:13.396724+00:00 |
| 3019 | TIV_Project\backup_before_strict_2D_refactor\src\common\fft_analysis.m | .m | 3199 | 2026-07-25T06:03:13.401733+00:00 |
| 3020 | TIV_Project\backup_before_strict_2D_refactor\src\common\get_plot_colors.m | .m | 293 | 2026-07-25T06:03:13.407598+00:00 |
| 3021 | TIV_Project\backup_before_strict_2D_refactor\src\common\get_plot_linestyles.m | .m | 135 | 2026-07-25T06:03:13.399724+00:00 |
| 3022 | TIV_Project\backup_before_strict_2D_refactor\src\common\gravity_correction_factor.m | .m | 3754 | 2026-07-25T06:03:13.393733+00:00 |
| 3023 | TIV_Project\backup_before_strict_2D_refactor\src\common\heat_flux_value.m | .m | 1099 | 2026-07-25T06:03:13.395723+00:00 |
| 3024 | TIV_Project\backup_before_strict_2D_refactor\src\common\journal_plot_style.m | .m | 1215 | 2026-07-25T06:03:13.394724+00:00 |
| 3025 | TIV_Project\backup_before_strict_2D_refactor\src\common\material_database.m | .m | 4602 | 2026-07-25T06:03:13.394724+00:00 |
| 3026 | TIV_Project\backup_before_strict_2D_refactor\src\common\newmark_full.m | .m | 529 | 2026-07-25T06:03:13.400725+00:00 |
| 3027 | TIV_Project\backup_before_strict_2D_refactor\src\common\newmark_solver.m | .m | 422 | 2026-07-25T06:03:13.403785+00:00 |
| 3028 | TIV_Project\backup_before_strict_2D_refactor\src\common\newmark_step.m | .m | 725 | 2026-07-25T06:03:13.406590+00:00 |
| 3029 | TIV_Project\backup_before_strict_2D_refactor\src\common\orbit_presets.m | .m | 4183 | 2026-07-25T06:03:13.404785+00:00 |
| 3030 | TIV_Project\backup_before_strict_2D_refactor\src\common\parse_numeric_vector3.m | .m | 2467 | 2026-07-25T06:03:13.399724+00:00 |
| 3031 | TIV_Project\backup_before_strict_2D_refactor\src\common\save_figure.m | .m | 372 | 2026-07-25T06:03:13.397725+00:00 |
| 3032 | TIV_Project\backup_before_strict_2D_refactor\src\common\set_journal_style.m | .m | 424 | 2026-07-25T06:03:13.398725+00:00 |
| 3033 | TIV_Project\backup_before_strict_2D_refactor\src\common\stable_linear_solve.m | .m | 752 | 2026-07-25T06:03:13.400725+00:00 |
| 3034 | TIV_Project\backup_before_strict_2D_refactor\src\common\stable_solve.m | .m | 192 | 2026-07-25T06:03:13.403785+00:00 |
| 3035 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\assemble_thermal_load_global.m | .m | 820 | 2026-07-25T06:03:13.411595+00:00 |
| 3036 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-25T06:03:13.413594+00:00 |
| 3037 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-25T06:03:13.410594+00:00 |
| 3038 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\compute_2d_boley_metrics.m | .m | 4011 | 2026-07-25T06:03:13.415596+00:00 |
| 3039 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\compute_2d_daf_zones.m | .m | 252 | 2026-07-25T06:03:13.417596+00:00 |
| 3040 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\compute_modal_coupling_matrix.m | .m | 599 | 2026-07-25T06:03:13.409594+00:00 |
| 3041 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\compute_thermal_structural_modes.m | .m | 2795 | 2026-07-25T06:03:13.413594+00:00 |
| 3042 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\computeDAFAlpha2D.m | .m | 9559 | 2026-07-25T06:03:13.414595+00:00 |
| 3043 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-25T06:03:13.416595+00:00 |
| 3044 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\computeThermalStress2D.m | .m | 3208 | 2026-07-25T06:03:13.410594+00:00 |
| 3045 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\consistent_gravity_load_element.m | .m | 787 | 2026-07-25T06:03:13.416595+00:00 |
| 3046 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\consistent_thermal_load_element.m | .m | 2069 | 2026-07-25T06:03:13.412594+00:00 |
| 3047 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\coupling\map_temperature_to_thermal_load.m | .m | 277 | 2026-07-25T06:03:13.417596+00:00 |
| 3048 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\geometry\build_rectangular_plate_mesh.m | .m | 3144 | 2026-07-25T06:03:13.423595+00:00 |
| 3049 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\geometry\build_shallow_shell_mesh.m | .m | 441 | 2026-07-25T06:03:13.421595+00:00 |
| 3050 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\geometry\define_plate_boundary.m | .m | 5566 | 2026-07-25T06:03:13.422595+00:00 |
| 3051 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\laminate\compute_laminate_abd.m | .m | 4756 | 2026-07-25T06:03:13.448596+00:00 |
| 3052 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\laminate\compute_laminate_shear_matrix.m | .m | 1949 | 2026-07-25T06:03:13.445597+00:00 |
| 3053 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\laminate\compute_thermal_resultants.m | .m | 1651 | 2026-07-25T06:03:13.445597+00:00 |
| 3054 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\laminate\transform_lamina_properties.m | .m | 3149 | 2026-07-25T06:03:13.447598+00:00 |
| 3055 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\nonlinear\check_consistent_tangent.m | .m | 2052 | 2026-07-25T06:03:13.425596+00:00 |
| 3056 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\nonlinear\element_mindlin_vk_q4.m | .m | 7354 | 2026-07-25T06:03:13.426595+00:00 |
| 3057 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-25T06:03:13.438597+00:00 |
| 3058 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate\apply_plate_bc.m | .m | 1336 | 2026-07-25T06:03:13.436596+00:00 |
| 3059 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate\assemble_plate_system.m | .m | 3134 | 2026-07-25T06:03:13.435596+00:00 |
| 3060 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate\element_mass_plate_q4.m | .m | 331 | 2026-07-25T06:03:13.437596+00:00 |
| 3061 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate\element_mindlin_q4.m | .m | 8053 | 2026-07-25T06:03:13.435596+00:00 |
| 3062 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate\solve_plate_modes.m | .m | 3059 | 2026-07-25T06:03:13.437596+00:00 |
| 3063 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate_params.m | .m | 8197 | 2026-07-25T06:03:13.424595+00:00 |
| 3064 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plate_solver_2D_robust.m | .m | 13948 | 2026-07-25T06:03:13.442595+00:00 |
| 3065 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\plot_2D_results.m | .m | 9217 | 2026-07-25T06:03:13.419595+00:00 |
| 3066 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-25T06:03:13.418596+00:00 |
| 3067 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\run_tiv_2d_case.m | .m | 14107 | 2026-07-25T06:03:13.443595+00:00 |
| 3068 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\shell\assemble_shell_system.m | .m | 443 | 2026-07-25T06:03:13.441597+00:00 |
| 3069 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\shell\compute_curvature_terms.m | .m | 407 | 2026-07-25T06:03:13.440597+00:00 |
| 3070 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\shell\element_shallow_shell_q4.m | .m | 497 | 2026-07-25T06:03:13.441597+00:00 |
| 3071 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\solve_plate_transient.m | .m | 8419 | 2026-07-25T06:03:13.433596+00:00 |
| 3072 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\compute_thermal_geometric_stiffness.m | .m | 4859 | 2026-07-25T06:03:13.432595+00:00 |
| 3073 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-25T06:03:13.427596+00:00 |
| 3074 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\solve_nonlinear_transient_plate.m | .m | 5926 | 2026-07-25T06:03:13.431595+00:00 |
| 3075 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\solve_postbuckling_equilibrium.m | .m | 6739 | 2026-07-25T06:03:13.429595+00:00 |
| 3076 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\solve_prebuckling_state.m | .m | 2954 | 2026-07-25T06:03:13.429595+00:00 |
| 3077 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\solve_prestressed_modes.m | .m | 1178 | 2026-07-25T06:03:13.428595+00:00 |
| 3078 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\solve_thermal_buckling.m | .m | 249 | 2026-07-25T06:03:13.432595+00:00 |
| 3079 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\stability\solve_thermal_buckling_eigen.m | .m | 2313 | 2026-07-25T06:03:13.430595+00:00 |
| 3080 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\apply_radiation_boundary.m | .m | 1696 | 2026-07-25T06:03:13.450594+00:00 |
| 3081 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\assemble_surface_radiation_q4.m | .m | 2565 | 2026-07-25T06:03:13.452595+00:00 |
| 3082 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\assemble_thermal_2d.m | .m | 5947 | 2026-07-25T06:03:13.456595+00:00 |
| 3083 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\build_surface_heat_flux.m | .m | 248 | 2026-07-25T06:03:13.457594+00:00 |
| 3084 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\compute_2D_thermal_load.m | .m | 3170 | 2026-07-25T06:03:13.454595+00:00 |
| 3085 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\element_heat_q4.m | .m | 5492 | 2026-07-25T06:03:13.455595+00:00 |
| 3086 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\heatFluxModel.m | .m | 4777 | 2026-07-25T06:03:13.453596+00:00 |
| 3087 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\heatFluxModel2D.m | .m | 5203 | 2026-07-25T06:03:13.457594+00:00 |
| 3088 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\recover_through_thickness_temperature.m | .m | 1776 | 2026-07-25T06:03:13.450594+00:00 |
| 3089 | TIV_Project\backup_before_strict_2D_refactor\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 7351 | 2026-07-25T06:03:13.451595+00:00 |
| 3090 | TIV_Project\backup_before_strict_2D_refactor\src\plotting\plot_buckling_path.m | .m | 298 | 2026-07-25T06:03:13.462596+00:00 |
| 3091 | TIV_Project\backup_before_strict_2D_refactor\src\plotting\plot_deflection_surface.m | .m | 1867 | 2026-07-25T06:03:13.460594+00:00 |
| 3092 | TIV_Project\backup_before_strict_2D_refactor\src\plotting\plot_frequency_temperature.m | .m | 346 | 2026-07-25T06:03:13.461594+00:00 |
| 3093 | TIV_Project\backup_before_strict_2D_refactor\src\plotting\plot_modal_energy_map.m | .m | 400 | 2026-07-25T06:03:13.461594+00:00 |
| 3094 | TIV_Project\backup_before_strict_2D_refactor\src\plotting\plot_modal_shapes_2d.m | .m | 339 | 2026-07-25T06:03:13.458594+00:00 |
| 3095 | TIV_Project\backup_before_strict_2D_refactor\src\plotting\plot_temperature_contour.m | .m | 2825 | 2026-07-25T06:03:13.459593+00:00 |
| 3096 | TIV_Project\backup_before_strict_2D_refactor\src\utils\audit_units.m | .m | 3174 | 2026-07-25T06:03:13.465593+00:00 |
| 3097 | TIV_Project\backup_before_strict_2D_refactor\src\utils\build_case_def_2d.m | .m | 5454 | 2026-07-25T06:03:13.467594+00:00 |
| 3098 | TIV_Project\backup_before_strict_2D_refactor\src\utils\compute_derived_parameters_2d.m | .m | 2338 | 2026-07-25T06:03:13.464593+00:00 |
| 3099 | TIV_Project\backup_before_strict_2D_refactor\src\utils\export_results_2d.m | .m | 2657 | 2026-07-25T06:03:13.469595+00:00 |
| 3100 | TIV_Project\backup_before_strict_2D_refactor\src\utils\select_observation_nodes_2d.m | .m | 2381 | 2026-07-25T06:03:13.466594+00:00 |
| 3101 | TIV_Project\backup_before_strict_2D_refactor\src\utils\showAll_v6.m | .m | 6875 | 2026-07-25T06:03:13.466594+00:00 |
| 3102 | TIV_Project\backup_before_strict_2D_refactor\src\utils\validate_case_2d.m | .m | 5773 | 2026-07-25T06:03:13.468593+00:00 |
| 3103 | TIV_Project\backup_before_strict_2D_refactor\tests\compare_2D_with_literature.m | .m | 13877 | 2026-07-25T06:03:13.478595+00:00 |
| 3104 | TIV_Project\backup_before_strict_2D_refactor\tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-25T06:03:13.474596+00:00 |
| 3105 | TIV_Project\backup_before_strict_2D_refactor\tests\run_gui_functional_test.m | .m | 3186 | 2026-07-25T06:03:13.475595+00:00 |
| 3106 | TIV_Project\backup_before_strict_2D_refactor\tests\run_validation_2D_backend.m | .m | 3480 | 2026-07-25T06:03:13.472599+00:00 |
| 3107 | TIV_Project\backup_before_strict_2D_refactor\tests\run_validation_2D_plate.m | .m | 7440 | 2026-07-25T06:03:13.477594+00:00 |
| 3108 | TIV_Project\backup_before_strict_2D_refactor\tests\test_heat_transient_through_thickness.m | .m | 3668 | 2026-07-25T06:03:13.482597+00:00 |
| 3109 | TIV_Project\backup_before_strict_2D_refactor\tests\test_heatFluxModel.m | .m | 1276 | 2026-07-25T06:03:13.475595+00:00 |
| 3110 | TIV_Project\backup_before_strict_2D_refactor\tests\test_mindlin_modes_ssss.m | .m | 4409 | 2026-07-25T06:03:13.479596+00:00 |
| 3111 | TIV_Project\backup_before_strict_2D_refactor\tests\test_mindlin_static_ssss.m | .m | 5520 | 2026-07-25T06:03:13.481595+00:00 |
| 3112 | TIV_Project\backup_before_strict_2D_refactor\tests\test_nl0_linear_foundations.m | .m | 4387 | 2026-07-25T06:03:13.476595+00:00 |
| 3113 | TIV_Project\backup_before_strict_2D_refactor\tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-25T06:03:13.479596+00:00 |
| 3114 | TIV_Project\backup_before_strict_2D_refactor\tests\test_thermal_buckling_ssss_immovable.m | .m | 3091 | 2026-07-25T06:03:13.471596+00:00 |
| 3115 | TIV_Project\backup_before_strict_2D_refactor\tests\test_uniform_free_thermal_expansion.m | .m | 2055 | 2026-07-25T06:03:13.480596+00:00 |
| 3116 | TIV_Project\backup_before_strict_2D_refactor\tests\test_vk_linear_limit.m | .m | 2037 | 2026-07-25T06:03:13.473596+00:00 |
| 3117 | TIV_Project\backup_before_strict_2D_refactor\tests\validate_result_physics.m | .m | 17344 | 2026-07-25T06:03:13.482597+00:00 |
| 3118 | TIV_Project\examples\cylindrical_shell_panel\README.md | .md | 149 | 2026-07-22T04:34:28.785274+00:00 |
| 3119 | TIV_Project\examples\honeycomb_solar_array\README.md | .md | 189 | 2026-07-22T04:34:35.495345+00:00 |
| 3120 | TIV_Project\examples\isotropic_square_plate\example_2D_plate_TIV.m | .m | 829 | 2026-07-22T04:34:17.876372+00:00 |
| 3121 | TIV_Project\examples\isotropic_square_plate\run_2D_TIV_optimized.m | .m | 11772 | 2026-07-22T04:34:17.911049+00:00 |
| 3122 | TIV_Project\examples\laminated_plate\README.md | .md | 173 | 2026-07-22T04:34:24.822280+00:00 |
| 3123 | TIV_Project\legacy\grillage_screening_solver.m | .m | 13948 | 2026-07-22T09:36:40.682998+00:00 |
| 3124 | TIV_Project\legacy\plate_analysis_modules.m | .m | 7466 | 2026-07-22T04:23:49.851763+00:00 |
| 3125 | TIV_Project\legacy\plate_export.m | .m | 9466 | 2026-07-22T04:23:49.815722+00:00 |
| 3126 | TIV_Project\legacy\plate_static_demo.m | .m | 13553 | 2026-07-22T04:23:49.919488+00:00 |
| 3127 | TIV_Project\legacy\solve_2D_TIV_response_legacy.m | .m | 6906 | 2026-07-22T09:39:31.932138+00:00 |
| 3128 | TIV_Project\reports\00_ENVIRONMENT_AND_PATH_AUDIT.txt | .txt | 365 | 2026-07-25T06:03:22.248055+00:00 |
| 3129 | TIV_Project\reports\00_PATH_AND_VERSION_AUDIT.txt | .txt | 886 | 2026-07-25T08:09:51.990544+00:00 |
| 3130 | TIV_Project\reports\02_CHECKCODE_REPORT.txt | .txt | 45 | 2026-07-25T06:04:46.162210+00:00 |
| 3131 | TIV_Project\reports\13_FINAL_ACCEPTANCE_REPORT.md | .md | 4865 | 2026-07-25T06:05:23.760164+00:00 |
| 3132 | TIV_Project\reports\14_FINAL_ACCEPTANCE.md | .md | 5143 | 2026-07-25T08:41:56.037962+00:00 |
| 3133 | TIV_Project\reports\15_P0_CLOSURE_PATH_AUDIT.txt | .txt | 880 | 2026-07-25T12:22:52.089648+00:00 |
| 3134 | TIV_Project\reports\21_FINAL_ACCEPTANCE_AFTER_P0_CLOSURE.md | .md | 4740 | 2026-07-25T12:31:48.318892+00:00 |
| 3135 | TIV_Project\reports\checkcode_before.txt | .txt | 0 | 2026-07-22T09:46:43.689031+00:00 |
| 3136 | TIV_Project\reports\checkcode_summary.txt | .txt | 0 | 2026-07-22T09:46:43.689031+00:00 |
| 3137 | TIV_Project\reports\CODE_AUDIT_2D_BEFORE_FIX.md | .md | 2774 | 2026-07-24T15:23:57.080121+00:00 |
| 3138 | TIV_Project\reports\file_change_manifest.csv | .csv | 2659 | 2026-07-22T10:01:15.812750+00:00 |
| 3139 | TIV_Project\reports\function_shadowing_audit.txt | .txt | 259 | 2026-07-22T09:40:00.028989+00:00 |
| 3140 | TIV_Project\reports\GUI_2D_CHANGELOG.md | .md | 2651 | 2026-07-25T03:50:36.863547+00:00 |
| 3141 | TIV_Project\reports\GUI_FUNCTION_SHADOWING_AUDIT.txt | .txt | 702 | 2026-07-25T03:43:47.703484+00:00 |
| 3142 | TIV_Project\reports\test_summary.txt | .txt | 2253 | 2026-07-22T11:06:30.388206+00:00 |
| 3143 | TIV_Project\reports\TIV_2D_refactor_report.md | .md | 5398 | 2026-07-22T10:01:46.395106+00:00 |
| 3144 | TIV_Project\src\common\compute_heat_flux_profile.m | .m | 8372 | 2026-07-22T04:23:18.376177+00:00 |
| 3145 | TIV_Project\src\common\daf_alpha_improved_v20.m | .m | 13421 | 2026-07-22T04:23:18.568516+00:00 |
| 3146 | TIV_Project\src\common\daf_f_spectral.m | .m | 2742 | 2026-07-22T04:23:18.501846+00:00 |
| 3147 | TIV_Project\src\common\export_results.m | .m | 1597 | 2026-07-22T04:23:18.533387+00:00 |
| 3148 | TIV_Project\src\common\fft_analysis.m | .m | 3199 | 2026-07-22T04:23:18.470810+00:00 |
| 3149 | TIV_Project\src\common\get_plot_colors.m | .m | 293 | 2026-07-22T08:07:40.969972+00:00 |
| 3150 | TIV_Project\src\common\get_plot_linestyles.m | .m | 135 | 2026-07-22T08:07:45.817413+00:00 |
| 3151 | TIV_Project\src\common\gravity_correction_factor.m | .m | 3754 | 2026-07-22T04:23:18.602060+00:00 |
| 3152 | TIV_Project\src\common\heat_flux_value.m | .m | 1099 | 2026-07-23T13:38:48.360213+00:00 |
| 3153 | TIV_Project\src\common\journal_plot_style.m | .m | 1215 | 2026-07-22T08:09:50.775774+00:00 |
| 3154 | TIV_Project\src\common\material_database.m | .m | 4602 | 2026-07-22T04:23:18.407224+00:00 |
| 3155 | TIV_Project\src\common\newmark_full.m | .m | 529 | 2026-07-22T09:37:55.167079+00:00 |
| 3156 | TIV_Project\src\common\newmark_solver.m | .m | 422 | 2026-07-22T09:38:18.127455+00:00 |
| 3157 | TIV_Project\src\common\newmark_step.m | .m | 725 | 2026-07-22T09:37:35.961443+00:00 |
| 3158 | TIV_Project\src\common\orbit_presets.m | .m | 4183 | 2026-07-22T04:23:18.636094+00:00 |
| 3159 | TIV_Project\src\common\parse_numeric_vector3.m | .m | 2467 | 2026-07-22T09:46:26.874366+00:00 |
| 3160 | TIV_Project\src\common\save_figure.m | .m | 372 | 2026-07-22T08:07:37.916523+00:00 |
| 3161 | TIV_Project\src\common\set_journal_style.m | .m | 424 | 2026-07-22T08:07:35.258384+00:00 |
| 3162 | TIV_Project\src\common\stable_linear_solve.m | .m | 752 | 2026-07-22T09:57:27.312660+00:00 |
| 3163 | TIV_Project\src\common\stable_solve.m | .m | 192 | 2026-07-22T09:38:21.605304+00:00 |
| 3164 | TIV_Project\src\model_2D\coupling\assemble_thermal_load_global.m | .m | 820 | 2026-07-23T14:10:17.071176+00:00 |
| 3165 | TIV_Project\src\model_2D\coupling\classifyDAFAlphaRegime2D.m | .m | 7652 | 2026-07-22T04:23:49.549304+00:00 |
| 3166 | TIV_Project\src\model_2D\coupling\classifyHeatFluxOrbitSuitability.m | .m | 5128 | 2026-07-22T04:23:49.644437+00:00 |
| 3167 | TIV_Project\src\model_2D\coupling\compute_2d_boley_metrics.m | .m | 4011 | 2026-07-22T04:26:08.291893+00:00 |
| 3168 | TIV_Project\src\model_2D\coupling\compute_2d_daf_zones.m | .m | 252 | 2026-07-22T08:07:24.703784+00:00 |
| 3169 | TIV_Project\src\model_2D\coupling\compute_modal_coupling_matrix.m | .m | 599 | 2026-07-22T04:31:03.734184+00:00 |
| 3170 | TIV_Project\src\model_2D\coupling\compute_thermal_structural_modes.m | .m | 2795 | 2026-07-22T04:26:22.350312+00:00 |
| 3171 | TIV_Project\src\model_2D\coupling\computeDAFAlpha2D.m | .m | 9559 | 2026-07-22T04:23:49.581367+00:00 |
| 3172 | TIV_Project\src\model_2D\coupling\computeFrequencyEnergy2D.m | .m | 7238 | 2026-07-22T04:23:49.612907+00:00 |
| 3173 | TIV_Project\src\model_2D\coupling\computeThermalStress2D.m | .m | 3208 | 2026-07-23T13:37:14.790412+00:00 |
| 3174 | TIV_Project\src\model_2D\coupling\consistent_gravity_load_element.m | .m | 787 | 2026-07-22T11:18:31.977611+00:00 |
| 3175 | TIV_Project\src\model_2D\coupling\consistent_thermal_load_element.m | .m | 2069 | 2026-07-24T15:26:47.415431+00:00 |
| 3176 | TIV_Project\src\model_2D\coupling\map_temperature_to_thermal_load.m | .m | 277 | 2026-07-22T08:07:20.872963+00:00 |
| 3177 | TIV_Project\src\model_2D\geometry\build_rectangular_plate_mesh.m | .m | 3144 | 2026-07-22T04:24:12.409975+00:00 |
| 3178 | TIV_Project\src\model_2D\geometry\build_shallow_shell_mesh.m | .m | 441 | 2026-07-22T04:29:50.785617+00:00 |
| 3179 | TIV_Project\src\model_2D\geometry\define_plate_boundary.m | .m | 5566 | 2026-07-23T13:40:00.747076+00:00 |
| 3180 | TIV_Project\src\model_2D\laminate\compute_laminate_abd.m | .m | 4756 | 2026-07-22T04:29:21.683639+00:00 |
| 3181 | TIV_Project\src\model_2D\laminate\compute_laminate_shear_matrix.m | .m | 1949 | 2026-07-22T04:29:40.072278+00:00 |
| 3182 | TIV_Project\src\model_2D\laminate\compute_thermal_resultants.m | .m | 1651 | 2026-07-22T04:29:36.565652+00:00 |
| 3183 | TIV_Project\src\model_2D\laminate\transform_lamina_properties.m | .m | 3149 | 2026-07-22T04:26:41.114810+00:00 |
| 3184 | TIV_Project\src\model_2D\nonlinear\check_consistent_tangent.m | .m | 2209 | 2026-07-26T04:09:49.294330+00:00 |
| 3185 | TIV_Project\src\model_2D\nonlinear\element_mindlin_vk_q4.m | .m | 7225 | 2026-07-26T04:10:59.670779+00:00 |
| 3186 | TIV_Project\src\model_2D\performThermalAnalysis2D_Enhanced.m | .m | 18148 | 2026-07-22T04:23:49.708568+00:00 |
| 3187 | TIV_Project\src\model_2D\plate\apply_plate_bc.m | .m | 1336 | 2026-07-22T04:25:36.786961+00:00 |
| 3188 | TIV_Project\src\model_2D\plate\assemble_plate_system.m | .m | 3134 | 2026-07-22T09:53:56.154895+00:00 |
| 3189 | TIV_Project\src\model_2D\plate\element_mass_plate_q4.m | .m | 331 | 2026-07-22T09:53:16.137151+00:00 |
| 3190 | TIV_Project\src\model_2D\plate\element_mindlin_q4.m | .m | 8053 | 2026-07-23T13:37:24.683636+00:00 |
| 3191 | TIV_Project\src\model_2D\plate\solve_plate_modes.m | .m | 1854 | 2026-07-25T15:15:36.806336+00:00 |
| 3192 | TIV_Project\src\model_2D\plate_params.m | .m | 8197 | 2026-07-22T04:23:49.778672+00:00 |
| 3193 | TIV_Project\src\model_2D\plate_solver_2D_robust.m | .m | 13948 | 2026-07-22T04:23:49.884952+00:00 |
| 3194 | TIV_Project\src\model_2D\plot_2D_results.m | .m | 9217 | 2026-07-22T08:05:37.735530+00:00 |
| 3195 | TIV_Project\src\model_2D\postprocess_2D_response.m | .m | 2220 | 2026-07-22T04:23:49.949512+00:00 |
| 3196 | TIV_Project\src\model_2D\run_tiv_2d_case.m | .m | 20191 | 2026-07-26T03:46:05.752945+00:00 |
| 3197 | TIV_Project\src\model_2D\shell\assemble_shell_system.m | .m | 443 | 2026-07-22T04:30:22.240326+00:00 |
| 3198 | TIV_Project\src\model_2D\shell\compute_curvature_terms.m | .m | 407 | 2026-07-22T04:30:16.315221+00:00 |
| 3199 | TIV_Project\src\model_2D\shell\element_shallow_shell_q4.m | .m | 497 | 2026-07-22T04:30:13.218399+00:00 |
| 3200 | TIV_Project\src\model_2D\solve_plate_transient.m | .m | 10512 | 2026-07-26T03:40:31.797294+00:00 |
| 3201 | TIV_Project\src\model_2D\stability\compute_thermal_geometric_stiffness.m | .m | 4859 | 2026-07-23T13:52:07.873183+00:00 |
| 3202 | TIV_Project\src\model_2D\stability\evaluateThermalBuckling2D.m | .m | 3274 | 2026-07-22T04:23:49.676008+00:00 |
| 3203 | TIV_Project\src\model_2D\stability\solve_nonlinear_transient_plate.m | .m | 5926 | 2026-07-23T13:57:15.812522+00:00 |
| 3204 | TIV_Project\src\model_2D\stability\solve_postbuckling_equilibrium.m | .m | 6739 | 2026-07-23T13:56:34.119182+00:00 |
| 3205 | TIV_Project\src\model_2D\stability\solve_prebuckling_state.m | .m | 2954 | 2026-07-23T13:52:26.998076+00:00 |
| 3206 | TIV_Project\src\model_2D\stability\solve_prestressed_modes.m | .m | 1178 | 2026-07-23T13:53:07.933192+00:00 |
| 3207 | TIV_Project\src\model_2D\stability\solve_thermal_buckling.m | .m | 249 | 2026-07-22T08:07:22.889602+00:00 |
| 3208 | TIV_Project\src\model_2D\stability\solve_thermal_buckling_eigen.m | .m | 2313 | 2026-07-23T13:52:48.125342+00:00 |
| 3209 | TIV_Project\src\model_2D\thermal\apply_radiation_boundary.m | .m | 1696 | 2026-07-22T04:25:20.597904+00:00 |
| 3210 | TIV_Project\src\model_2D\thermal\assemble_surface_radiation_q4.m | .m | 2937 | 2026-07-25T12:57:47.210753+00:00 |
| 3211 | TIV_Project\src\model_2D\thermal\assemble_thermal_2d.m | .m | 4591 | 2026-07-25T08:42:44.374649+00:00 |
| 3212 | TIV_Project\src\model_2D\thermal\build_surface_heat_flux.m | .m | 248 | 2026-07-22T08:07:18.242501+00:00 |
| 3213 | TIV_Project\src\model_2D\thermal\compute_2D_thermal_load.m | .m | 3170 | 2026-07-22T09:38:58.887084+00:00 |
| 3214 | TIV_Project\src\model_2D\thermal\element_heat_q4.m | .m | 5492 | 2026-07-22T10:53:31.616306+00:00 |
| 3215 | TIV_Project\src\model_2D\thermal\heatFluxModel.m | .m | 4777 | 2026-07-22T04:23:49.383702+00:00 |
| 3216 | TIV_Project\src\model_2D\thermal\heatFluxModel2D.m | .m | 5203 | 2026-07-22T04:23:49.419249+00:00 |
| 3217 | TIV_Project\src\model_2D\thermal\recover_through_thickness_temperature.m | .m | 1776 | 2026-07-22T04:25:33.897767+00:00 |
| 3218 | TIV_Project\src\model_2D\thermal\solve_transient_heat_2d.m | .m | 10220 | 2026-07-26T03:38:56.599133+00:00 |
| 3219 | TIV_Project\src\plotting\plot_buckling_path.m | .m | 298 | 2026-07-22T04:32:52.245450+00:00 |
| 3220 | TIV_Project\src\plotting\plot_deflection_surface.m | .m | 1867 | 2026-07-22T04:32:24.377891+00:00 |
| 3221 | TIV_Project\src\plotting\plot_frequency_temperature.m | .m | 346 | 2026-07-22T04:32:50.395006+00:00 |
| 3222 | TIV_Project\src\plotting\plot_modal_energy_map.m | .m | 400 | 2026-07-22T04:32:54.199475+00:00 |
| 3223 | TIV_Project\src\plotting\plot_modal_shapes_2d.m | .m | 339 | 2026-07-22T04:32:47.625498+00:00 |
| 3224 | TIV_Project\src\plotting\plot_temperature_contour.m | .m | 2825 | 2026-07-22T04:31:33.791947+00:00 |
| 3225 | TIV_Project\src\utils\audit_units.m | .m | 3174 | 2026-07-22T04:34:07.612206+00:00 |
| 3226 | TIV_Project\src\utils\build_case_def_2d.m | .m | 5454 | 2026-07-25T03:46:50.137555+00:00 |
| 3227 | TIV_Project\src\utils\compute_derived_parameters_2d.m | .m | 2338 | 2026-07-25T03:44:15.061874+00:00 |
| 3228 | TIV_Project\src\utils\export_results_2d.m | .m | 3227 | 2026-07-26T03:45:53.159159+00:00 |
| 3229 | TIV_Project\src\utils\select_observation_nodes_2d.m | .m | 2475 | 2026-07-25T15:04:09.149487+00:00 |
| 3230 | TIV_Project\src\utils\showAll_v6.m | .m | 8602 | 2026-07-26T04:14:37.029433+00:00 |
| 3231 | TIV_Project\src\utils\validate_case_2d.m | .m | 5773 | 2026-07-22T04:33:56.376208+00:00 |
| 3232 | TIV_Project\tests\compare_2D_with_literature.m | .m | 13877 | 2026-07-22T04:34:17.806395+00:00 |
| 3233 | TIV_Project\tests\run_2D_heatFlux_DAF_validation.m | .m | 14914 | 2026-07-22T04:34:17.706354+00:00 |
| 3234 | TIV_Project\tests\run_all_2d_tests.m | .m | 2726 | 2026-07-25T06:04:09.061429+00:00 |
| 3235 | TIV_Project\tests\run_gui_functional_test.m | .m | 3186 | 2026-07-25T04:57:06.064575+00:00 |
| 3236 | TIV_Project\tests\run_validation_2D_backend.m | .m | 3480 | 2026-07-22T04:34:17.637058+00:00 |
| 3237 | TIV_Project\tests\run_validation_2D_plate.m | .m | 7440 | 2026-07-22T04:34:17.672732+00:00 |
| 3238 | TIV_Project\tests\test_gui_optimized_contract.m | .m | 4900 | 2026-07-26T04:04:30.804186+00:00 |
| 3239 | TIV_Project\tests\test_heat_transient_through_thickness.m | .m | 3668 | 2026-07-22T10:56:28.935791+00:00 |
| 3240 | TIV_Project\tests\test_heatFluxModel.m | .m | 1276 | 2026-07-22T04:34:17.737884+00:00 |
| 3241 | TIV_Project\tests\test_mindlin_modes_ssss.m | .m | 4409 | 2026-07-22T10:00:05.094747+00:00 |
| 3242 | TIV_Project\tests\test_mindlin_static_ssss.m | .m | 5520 | 2026-07-22T09:56:28.378998+00:00 |
| 3243 | TIV_Project\tests\test_nl0_linear_foundations.m | .m | 4387 | 2026-07-23T14:36:45.452747+00:00 |
| 3244 | TIV_Project\tests\test_P0_radiation_full.m | .m | 2262 | 2026-07-25T12:53:57.037107+00:00 |
| 3245 | TIV_Project\tests\test_performThermalAnalysis2D_Enhanced.m | .m | 4920 | 2026-07-22T04:34:17.772874+00:00 |
| 3246 | TIV_Project\tests\test_thermal_buckling_ssss_immovable.m | .m | 3091 | 2026-07-23T14:36:34.189637+00:00 |
| 3247 | TIV_Project\tests\test_thermal_energy_closure.m | .m | 4193 | 2026-07-25T13:25:55.542128+00:00 |
| 3248 | TIV_Project\tests\test_thermal_extended_validation.m | .m | 4490 | 2026-07-25T13:10:23.129297+00:00 |
| 3249 | TIV_Project\tests\test_tiv_2d_gui_functional.m | .m | 3842 | 2026-07-26T04:05:43.053077+00:00 |
| 3250 | TIV_Project\tests\test_uniform_free_thermal_expansion.m | .m | 2055 | 2026-07-22T10:58:32.753721+00:00 |
| 3251 | TIV_Project\tests\test_vk_linear_limit.m | .m | 1844 | 2026-07-26T04:09:51.006830+00:00 |
| 3252 | TIV_Project\tests\validate_result_physics.m | .m | 17344 | 2026-07-22T04:34:17.841356+00:00 |
| 3253 | tools\analyze_2D_code_structure.m | .m | 5343 | 2026-07-09T04:52:04.763148+00:00 |
| 3254 | tools\check_function_shadowing.m | .m | 2293 | 2026-07-09T04:50:27.825779+00:00 |
| 3255 | v20_code_analysis\2D_code_literature_integrated_optimization_plan.md | .md | 13953 | 2026-07-09T04:03:54.860014+00:00 |
| 3256 | v20_code_analysis\2D_code_reorganization_master_report.md | .md | 14954 | 2026-07-09T04:49:27.094970+00:00 |
| 3257 | v20_code_analysis\2D_code_search_report.md | .md | 11434 | 2026-07-09T02:35:10.386224+00:00 |
| 3258 | v20_code_analysis\2D_system_backend_completeness_analysis_report.md | .md | 16301 | 2026-07-09T03:16:10.542575+00:00 |
| 3259 | v20_code_analysis\DAF-alpha与热流模型轨道环境适用性深度分析报告.md | .md | 23531 | 2026-07-08T14:35:51.538475+00:00 |
| 3260 | v20_code_analysis\DAF_alpha_frequency_energy_2D_applicability_report.md | .md | 17167 | 2026-07-08T15:26:17.013424+00:00 |
| 3261 | v20_code_analysis\duplicate_file_resolution_report.md | .md | 13328 | 2026-07-09T02:52:46.780711+00:00 |
| 3262 | v20_code_analysis\result_tabs_function_report.md | .md | 9574 | 2026-07-09T02:55:04.078699+00:00 |
| 3263 | v20_code_analysis\ThermalResponseAnalysisSystem_v20_完整技术分析报告.md | .md | 21114 | 2026-07-08T10:13:07.980508+00:00 |
| 3264 | v20_code_analysis\TIV_2D_GUI_curve_shape_diagnosis_report.md | .md | 6709 | 2026-07-09T04:36:58.870780+00:00 |
| 3265 | v20_code_analysis\二维代码详细分析与优化方案.md | .md | 11365 | 2026-07-09T03:48:51.986126+00:00 |
| 3266 | validation_output\timeseries_constant.csv | .csv | 633747 | 2026-07-01T07:36:08.138602+00:00 |
| 3267 | validation_output\timeseries_exponential.csv | .csv | 634872 | 2026-07-01T07:36:08.245512+00:00 |
| 3268 | validation_output\timeseries_linear.csv | .csv | 634096 | 2026-07-01T07:36:08.174000+00:00 |
| 3269 | validation_output\timeseries_sinusoidal.csv | .csv | 634965 | 2026-07-01T07:36:08.227509+00:00 |
| 3270 | validation_output\validation_results.csv | .csv | 558 | 2026-06-27T03:25:54.882997+00:00 |
| 3271 | validation_output\validation_summary.csv | .csv | 556 | 2026-07-01T07:36:08.103108+00:00 |

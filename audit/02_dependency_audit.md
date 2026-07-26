# 02 依赖与路径审计

## 结论

当前主文件把 `fileparts(mfilename('fullpath'))` 命名为 `project_root`，但该值实际是：

`D:\CC——matlab\TIV_manuscript_Code\matlab_code`

因此当前 `src_root = fullfile(project_root,'src')` 只覆盖 `matlab_code\src`，不会覆盖工程级 `D:\CC——matlab\TIV_manuscript_Code\src`。路径变量语义错误，且没有统一返回 `tests/results/docs/literature` 等位置。

当前初始化只移除 `matlab_code\legacy_disabled`。它没有防止调用者执行 `addpath(genpath(matlab_code))` 时把 `TIV_v22_optimized_audit`、`TIV_v22_optimized_reanalysis_v28`、`reviewed` 和各类嵌套备份加入路径。

## MATLAB 实际解析结果

以下结果来自 R2024a、`restoredefaultpath` 后按当前主文件策略加入 `matlab_code\src` 与 `matlab_code` 的实测：

| 函数 | 状态 | 实际解析路径 | 备注 |
| --- | --- | --- | --- |
| ThermalResponseAnalysisSystem_v22_optimized | FOUND | matlab_code\ThermalResponseAnalysisSystem_v22_optimized.m | 主入口 |
| performThermalAnalysis_Enhanced | FOUND | matlab_code\performThermalAnalysis_Enhanced.m | 主求解调度 |
| evaluate_boley | FOUND | matlab_code\evaluate_boley.m | 当前主文件的 Boley 页主要使用内嵌优化实现 |
| material_database | MISSING | — | MATLAB exist=0；温度相关材料和材料下拉回调可失败 |
| compute_material_analysis_v24 | FOUND | matlab_code\src\material\compute_material_analysis_v24.m | 由 mainDir/src 的 genpath 解析 |
| orbit_presets | FOUND | matlab_code\orbit_presets.m | 当前活动版本 |
| compute_heat_flux_profile | FOUND | matlab_code\compute_heat_flux_profile.m | 108-byte 包装器，委派 compute_heat_flux_profile_v25 |
| compute_separation_metrics | FOUND | matlab_code\compute_separation_metrics.m | 当前活动版本 |
| compute_hub_beam_frequency | FOUND | matlab_code\compute_hub_beam_frequency.m | 675-byte 包装器，异常时生成 invalid 结果 |
| compute_effective_boley_analytical | FOUND | matlab_code\compute_effective_boley_analytical.m | 捕获全部异常并进入解析回退，需改为可追踪失败 |
| solve_structural_modes | FOUND | matlab_code\solve_structural_modes.m | Euler-Bernoulli 平面梁 FE，含 Mtip/Jtip |
| compute_spectral_screening_v22opt | MISSING | — | 文件仅在嵌套 audit/reanalysis 目录，当前路径不可见 |
| simulate_lumped_temperature_v28 | MISSING | — | 文件仅在嵌套 audit/reanalysis 目录，当前路径不可见 |
| inverse_heat_flux_tikhonov_v28 | MISSING | — | 文件仅在嵌套 audit/reanalysis 目录，当前路径不可见 |
| compute_probabilistic_risk_v22opt | MISSING | — | 文件仅在嵌套 audit/reanalysis 目录，当前路径不可见 |

## 主文件/主求解器出现次数

| 函数 | 主 GUI 调用/定义次数 | 主求解器调用/定义次数 |
| --- | --- | --- |
| performThermalAnalysis_Enhanced | 10 | 1 |
| compute_heat_flux_profile | 1 | 3 |
| displayVibrationResults | 2 | 0 |
| solve_structural_modes | 8 | 0 |
| evaluate_boley | 0 | 0 |
| material_database | 1 | 1 |
| compute_material_analysis_v24 | 1 | 0 |
| orbit_presets | 1 | 0 |
| compute_separation_metrics | 0 | 2 |
| compute_hub_beam_frequency | 0 | 1 |
| compute_effective_boley_analytical | 0 | 1 |

## 已确认的冲突模式

- `compute_heat_flux_profile.m` 当前是 108 字节包装器，真实实现是同目录的 `compute_heat_flux_profile_v25.m`。
- `compute_hub_beam_frequency.m` 当前是 675 字节包装器，真实计算继续委派 `compute_hub_beam_frequency_v22.m`。
- `compute_effective_boley_analytical.m` 对所有异常使用无条件 `catch` 并返回解析回退，可能把依赖缺失伪装为正常结果。
- 全仓库共有 108 个活动候选重复函数名；项目内还有大量备份/审计副本。不能使用全目录无过滤 `genpath`。
- `material_database_v24.m` 存在，但调用方要求的兼容入口 `material_database.m` 在当前活动路径缺失。
- 反演/频谱/风险后端存在于嵌套审计目录，却不在当前活动路径；这解释了 GUI 页面存在而按钮后端不可解析。

## 修复准则

1. 建立 `initialize_project_paths()`，明确 `main_file_dir` 与 `project_root=fileparts(main_file_dir)`。
2. 只加入批准的源目录；显式排除 backup/legacy/old/deprecated/archive/audit/reanalysis/reviewed 副本。
3. 为旧入口建立可追踪、带字段适配的兼容层；不得吞掉异常。
4. 初始化后保存 `which -all` 解析清单并在测试中断言唯一活动版本。

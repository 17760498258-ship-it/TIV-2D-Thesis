# 03 GUI 回调与调用图审计

## 主计算链

```text
GUI 输入控件
  -> getAnalysisParameters
  -> validateAnalysisParameters
  -> calculateCallback
  -> performThermalAnalysis_Enhanced
       -> vibration_analysis_module / deformation_analysis_module / flutter_analysis_module
       -> compute_heat_flux_profile
       -> 热传导与辐射边界
       -> assemble_stiffmass / 阻尼 / 重力 / 热载荷
       -> Newmark 时间积分
       -> compute_separation_metrics / frequency_info / angle_info
  -> results 共享结构
  -> displayHeatFluxResults
  -> displayVibrationResults / displayDeformationResults / displayFlutterResults
  -> displayDisplacementAnalysis / displayFrequencyResultsEnhanced
  -> displayDataResults
  -> exportTxtCallback
```

## 重点模块

| 模块 | GUI callback | 后端链 | 当前状态 | 审计说明 |
| --- | --- | --- | --- | --- |
| 主热致振动计算 | calculateCallback | performThermalAnalysis_Enhanced | 短算例通过 | GUI 启动通过；完整按钮尚未自动点击 |
| Boley 筛选 | boleyAnalysisCallback | 内嵌 compute_boley_scan_optimized + solve_structural_modes | 静态完整 | RSS 被标注为工程筛查；尚无瞬态交叉验证 |
| 材料属性 | materialAnalysisCallback | 内嵌适配器 + compute_material_analysis_v24 | 受阻 | material_database 缺失；仅属性/模态筛查，非瞬态 TIV |
| 轨道对比 | orbitComparisonCallback | compute_orbit_comparison_v24 | 筛查可解析 | 代码明确写明 transient FEM NOT RUN |
| 重力修正 | gravityCorrectionCallback | compute_gravity_correction_v24 | 筛查可解析 | 水平/悬吊等工况的高保真验证未完成 |
| 分离度量 | separationMetricsCallback | compute_separation_comparison_v23 -> compute_separation_metrics | 可解析 | 当前 RMS 定义已是 sqrt(mean(x.^2))；频域规范待复核 |
| 参数灵敏度 | sensitivityAnalysisCallback | compute_boley_sensitivity_v23 | 范围不足 | 当前以 Boley 筛查为主，未覆盖用户要求的完整响应/步长收敛 |
| 增长率与事件 | escapeTimeAnalysisCallback | compute_escape_analysis_v24 | 可解析 | escapeTableMode 已有默认值；需实际运行判别置信度 |
| 多辐射源 | radiationAnalysisCallback | compute_multi_radiation_v23 | 可解析 | 需核对相位、视因子、incident/absorbed 语义 |
| 复合材料 | compositeAnalysisCallback | compute_composite_clt_v24 | 可解析 | CLT 筛查；部分铺层数据标注 estimates |
| Hub-Beam | hubBeamAnalysisCallback | compute_hub_beam_v24 | 可解析 | 平面 Ry 投影，其他 5 个 SADA 坐标和时域 TIV 未实现 |
| 热流反演与频谱 | inverseSpectralCallback | 4 个后端函数 | 不可运行 | 4 个后端当前均不在 MATLAB path |
| 概率风险 | probabilisticRiskCallback | compute_probabilistic_risk_v22opt | 不可运行 | 后端当前不在 MATLAB path；样本为代理筛查而非全 FEM |

## GUI 注册的 callbacks

| 编号 | callback |
| --- | --- |
| 1 | angleSweepCallback |
| 2 | boleyAnalysisCallback |
| 3 | calculateCallback |
| 4 | clearCallback |
| 5 | compareCallback |
| 6 | compositeAnalysisCallback |
| 7 | crossSectionChanged |
| 8 | dafAlphaScanCallback |
| 9 | escapeTimeAnalysisCallback |
| 10 | exportTxtCallback |
| 11 | fourFreqCompareCallback |
| 12 | fourModeCompareCallback |
| 13 | gravityCorrectionCallback |
| 14 | gravityModeChanged |
| 15 | heatRateStudyCallback |
| 16 | hubBeamAnalysisCallback |
| 17 | inverseSpectralCallback |
| 18 | materialAnalysisCallback |
| 19 | materialDropdownChanged |
| 20 | orbitComparisonCallback |
| 21 | orbitDropdownChanged |
| 22 | performanceAnalysisCallback |
| 23 | previewCallback |
| 24 | probabilisticRiskCallback |
| 25 | radiationAnalysisCallback |
| 26 | responseCompareCallback |
| 27 | sensitivityAnalysisCallback |
| 28 | separationMetricsCallback |
| 29 | tempStudyCallback |
| 30 | threeZoneValidationCallback |
| 31 | transientModeCompareCallback |
| 32 | updateAnalysisTypeInfo |
| 33 | updateBoleyRadiationState |
| 34 | updateCyclicControls |
| 35 | updateExpTauControls |
| 36 | updateHeatFluxInfo |
| 37 | updateSunAngleFromVector |
| 38 | updateVectorFromSunAngle |

## 作用域审计

- `displayHeatFluxResults`、`displayVibrationResults` 和 `displayFrequencyResultsEnhanced` 确实存在于主函数的嵌套作用域；“缺失”历史报错当前不能通过语法解析复现。
- 主文件末尾还有大量局部函数。它们只能由该主函数内部访问，不是可独立测试的公共后端。
- `results` 是多个 callback 的共享闭包变量；部分页面依赖旧结果。后续需为每个模块记录输入哈希/时间戳，避免把缓存数据误绘为新结果。
- 多数 callback 的 `catch` 只弹出 `ME.message`；没有统一记录模块名、建议操作、完整 stack 和日志位置。

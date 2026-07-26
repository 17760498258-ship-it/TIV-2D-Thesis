# 05 已知错误复现审计

审计环境：MATLAB R2024a；`restoredefaultpath` 后按当前主文件策略加入路径；修改前代码。

## 基线实测摘要

- GUI 主窗口：**启动成功**，检测到 1 个 figure；尚未点击全部按钮。
- 主求解器短算例：**成功**，`nt=41`，`u=60×41`，`T0=41×11`，`T_cs=41×44`。
- 统一模态：**成功**，`f1=0.0557474346804 Hz`，首模态残差 `3.05363e-08`。
- 经典热时间：`25.2637246555 s`；`B_classical=8.8491617832`；`DAF=1.11229034607`。
- MATLAB Code Analyzer：主 GUI 85 条提示、主求解器 13 条提示；未发现语法阻断，但有嵌套 `end` 对齐、无 catch 的 try、废弃 API 和多处未使用变量提示。

## 1. `compute_heat_flux_profile` 未定义

当前状态：**历史错误当前不能复现**。MATLAB 实际解析到 `matlab_code\compute_heat_flux_profile.m`，该文件委派 `compute_heat_flux_profile_v25`。短算例输出范围为 `[0,1372] W/m²`。

风险：项目中有多份同名文件；错误的 `genpath` 仍可能覆盖活动包装器。

## 2. `heat_flux_info.max_value` 缺失

当前状态：**可复现**。当前后端只满足标准结构 11 个字段中的 2 个：

| 标准字段 | 当前后端 |
| --- | --- |
| time | 有 |
| incident | 缺 |
| absorbed | 缺 |
| max_value | 缺 |
| min_value | 缺 |
| mean_value | 有 |
| rms_value | 缺 |
| model_name | 缺 |
| units | 缺 |
| source_breakdown | 缺 |
| validation_status | 缺 |

因此不能只在 GUI 绘图处绕过 `max_value`；需要统一适配器。

## 3. `displayVibrationResults` 缺失

当前状态：**历史错误当前不能通过解析复现**。该函数存在于主 GUI 的嵌套作用域（约第 3391 行），GUI 能启动。尚未证明“开始计算”按钮运行后所有轴、表和总结均更新。

## 4. `solve_structural_modes` 不在路径

当前状态：**历史错误当前不能复现**。实际解析到 `matlab_code\solve_structural_modes.m`，基准频率与用户给定参考值一致到约 4.3e-7 Hz。

## 5. `material_database`

当前状态：**可复现**。`exist=0`，直接调用产生 `MATLAB:UndefinedFunction`。这会影响温度相关材料属性和材料下拉回调。项目中存在 `material_database_v24.m` 和工程级 `src\common\material_database.m`，但当前主文件路径均未提供兼容入口。

## 6. 反演/频谱/风险后端

当前状态：**可复现为路径缺失**。以下 4 个函数 `exist=0`：

- `compute_spectral_screening_v22opt`
- `simulate_lumped_temperature_v28`
- `inverse_heat_flux_tikhonov_v28`
- `compute_probabilistic_risk_v22opt`

它们只存在于嵌套审计/重分析副本，不应通过把整个目录 `genpath` 加入路径来解决；应审查后恢复到正式模块目录。

## 7. 其他运行告警

- 20 s 短算例频率提取出现 `findpeaks` 的 `MinPeakHeight` 无有效数据点告警；短记录不足以估计 0.0557 Hz 主频，应输出“记录长度不足”，而不是普通告警。
- GUI 启动时 `rmpath` 对未在路径中的 `legacy_disabled` 目录发出告警；应先检查目录是否确实在 path。

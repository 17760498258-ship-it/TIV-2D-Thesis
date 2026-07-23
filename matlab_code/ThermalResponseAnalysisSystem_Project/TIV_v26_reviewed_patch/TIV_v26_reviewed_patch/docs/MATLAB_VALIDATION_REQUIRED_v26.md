# MATLAB 实机验收要求

当前生成环境没有 MATLAB 或 GNU Octave。以下步骤必须在用户电脑上执行，任何一步失败都不能把结果用于论文。

## 1. 路径和依赖

```matlab
restoredefaultpath
rehash toolboxcache
cd('<合并后的项目根目录>')
audit = tiv_startup_v26;

which ThermalResponseAnalysisSystem_v26_reviewed -all
which performThermalAnalysis_Enhanced_v25 -all
which performThermalAnalysis_Enhanced -all
which solve_structural_modes_v26 -all
which compute_heat_flux_profile -all
```

确认 `src_v26` 位于旧版同名兼容文件之前，且只解析到一个实际瞬态求解器。

## 2. 静态检查

```matlab
R = run_v26('tests');
C = run_v26('code-analyzer');
```

必须消除语法错误、未定义函数、维度不一致和危险的隐式扩展警告。Code Analyzer 的风格提示可记录后分级处理，但错误级提示必须清零。

## 3. 模态验收

- 质量矩阵正定；
- 特征残差 `< 1e-8`；
- 质量归一化后正交误差 `< 1e-8`；
- `ne=10,20,40` 最后两级第一频率差 `<1%`；
- 无端部质量基准应与 Euler–Bernoulli 解析频率差 `<1%`。

## 4. 瞬态时间步和网格

至少运行：

```matlab
dt = [0.1, 0.05, 0.025];
ne = [10, 20, 40];
```

最后两级建议要求：

- 总位移峰值差 `<2%`；
- 准静态位移差 `<1%`；
- 动态 RMS 差 `<2%`；
- 主频差 `<1%`；
- 温差峰值差 `<2%`。

## 5. 分离度量

每个有效工况必须满足：

```matlab
norm(u_total-u_qs-u_dyn)/max(norm(u_total),realmin) < 1e-10
abs(C_qs+C_dyn+C_cross-100) < 1e-8
```

若瞬态求解器未返回物理 `tip_quasi_static` / `tip_dynamic`，不得用平滑结果替代。

## 6. Hub–Beam

- 高刚度端弯曲分支趋近固定悬臂频率比 1；
- 报告点 `MAC>=0.8`；
- 特征残差 `<1e-8`；
- 动能闭合误差 `<1e-6%`；
- 模态交换区域必须分支标识，不得跨无效点连线。

## 7. 性能

- 只报告 `compute_performance_benchmark_v26` 实际测得的墙钟时间；
- 若“自适应”返回均匀时间网格，不得报告自适应加速；
- 至少重复 3 次并报告中位数和硬件/版本信息；
- 性能结论必须同时满足误差门槛，不能只比较速度。

## 8. 文献复现

在当前 5.91 m 结构参数研究前，分别完成：

1. Wang 等文献的原始试件、热流历史和温差定义复现；
2. 重力研究的独立试件与边界条件复现；
3. Hub–Beam 文献的完整惯量、SADA 矩阵、面板参数和姿态自由度复现。

缺少原文参数时应写“无法验证/缺少参数”，不得补入代表值。

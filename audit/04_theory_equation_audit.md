# 04 理论、方程与单位初审

本文件是修改前初审，不等价于最终文献溯源。凡未完成页码/公式号核对的条目均保持“待确认”，不编造编号。

| 模型/公式 | 表达式 | 单位 | 代码位置 | 初审结论 |
| --- | --- | --- | --- | --- |
| 经典热扩散时间 | $\tau_{cond}=\rho c R^2/k$ | s | evaluate_boley.m；主文件 5896 起 | 量纲正确；R=d/2 的适用性需逐文献核对 |
| Boley 数 | $B=\omega_1\tau$ | — | evaluate_boley.m；内嵌 Boley 模块 | 已区分 classical 与 effective；文献年份/公式号仍需全文确认 |
| Boley DAF | $DAF=1+1/\sqrt{1+B^2}$ | — | evaluate_boley.m | 代码声称 Boley/Wang 来源；需对原文适用边界和公式号做页码级核查 |
| RSS 时间尺度 | $\tau_{RSS}=\sqrt{\tau_{base}^2+\tau_r^2}$ | s | 内嵌 compute_boley_scan_optimized | 代码已标为工程筛查，不应冒充 Wang 2022 的统计 Teff |
| 梁模态 | $K\phi=\omega^2M\phi$ | Hz/rad·s⁻¹ | solve_structural_modes.m | 一致质量矩阵，含梁质量/Mtip/Jtip；仅平面 Euler-Bernoulli |
| 薄壁圆环截面 | $A=\pi(D^2-D_i^2)/4,\ I=\pi(D^4-D_i^4)/64$ | m²/m⁴ | solve_structural_modes.m | 量纲正确；未覆盖剪切变形与翘曲 |
| 外部热流 | $q_{total}=q_{solar}+q_{IR}+q_{albedo}$ | W/m² | compute_heat_flux_profile_v25.m | incident/applied 语义部分区分；标准结果字段缺 8/11 |
| 准静态/动态分离 | $u_{dyn}=u_{total}-u_{qs}$；RMS=$\sqrt{{mean}(u^2)}$ | m | compute_separation_metrics.m | RMS 定义当前正确；位移均方占比不是机械能，代码已有提示 |
| 重力修正 | 预应力/几何刚度筛查 | Hz, m | compute_gravity_correction_v24.m | 不得解释为完整几何非线性；需运行极限连续性测试 |
| 增长率 | 周期幅值 + 稳健拟合/事件检测 | s⁻¹, s | src/escape/compute_escape_analysis_v24.m | 静态存在；需报告拟合窗、R²、CI 并防止把受迫响应称颤振 |
| CLT | $[N;M]=[A\ B;B\ D][\epsilon_0;\kappa]-[N^T;M^T]$ | N/m, N, 1/m | compute_composite_clt_v24.m 及 src/composite | 实现层级是 CLT/等效梁筛查，非完整壳/3D FE |
| Hub-Beam | Hub 转角 + 梁 FE + SADA Ry 弹簧 | Hz, kg·m² | compute_hub_beam_v24.m | 只投影 6×6 SADA 的 Ry；其他 5 坐标和时域 TIV 未实现 |
| 热流反演 | 二阶 Tikhonov + GCV | W/m² | inverseSpectralCallback（后端当前不可解析） | 仅合成降阶自检；本地文献库无直接 IHCP 核心来源证据 |
| 概率风险 | 分层样本 + FEM 锚定代理 + Wilson CI | 概率 | probabilisticRiskCallback（后端当前不可解析） | 不是全 FEM Monte Carlo；输入分布未由试验标定 |

## 当前高风险理论问题

1. 主求解器与 Boley 模块中仍有固定太阳吸收率 `0.5`，而 GUI 已有 `solar_absorptivity`；需要统一数据入口。
2. `compute_effective_boley_analytical` 的无条件回退会掩盖缺失依赖，违背“无法验证应明确显示”的要求。
3. 轨道页面当前是 Boley/DAF 筛查图，代码明确未运行轨道瞬态 FEM；不能称为完整轨道热响应对比。
4. 材料页面明确只做属性与模态筛查，不能从中推出材料瞬态 TIV 排名。
5. Hub-Beam 是平面 Ry 投影，不是完整 6×6 刚柔耦合时域模型。
6. 热流反演与概率风险页面的后端当前不可解析；页面存在不等于功能可用。
7. 主 GUI 的太阳向量解析只检查非零，没有归一化或拒绝非单位向量。
8. `stable_solve` 在二次求解仍失败时返回零向量，可能把数值失败伪装为零响应，必须改为显式 invalid/exception。

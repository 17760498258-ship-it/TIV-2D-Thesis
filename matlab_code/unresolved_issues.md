# 未解决问题清单 v21

**日期**: 2026-07-11

---

## 一、已识别但尚未修复

### U01: 开口截面弯扭耦合 FEM 未实现
- **严重度**: P1
- **描述**: 当前开口截面切换仅改变判据显示文字，未实现真正的弯扭耦合 FEM
- **建议**: 实现 Yuan & Xiang (2018) 子准则 A+B，包含翘曲常数、扭转常数和弯曲-扭转耦合
- **临时方案**: GUI 显示"当前版本仅提供判据说明，尚未实现开口截面弯扭耦合有限元"

### U02: 时域 FEM 求解器未与 v21 热求解器集成
- **严重度**: P1
- **描述**: `performThermalAnalysis_Enhanced.m` 尚未更新为使用新的 `solve_thermal_transient_v21` 和 Newmark-β 时间积分
- **影响**: GUI 主计算按钮仍使用旧的显式热求解器
- **建议**: 在下一次迭代中替换为 Backward Euler + Newton 方案

### U03: GUI 回调尚未全部迁移到 v21 函数
- **严重度**: P2
- **描述**: `ThermalResponseAnalysisSystem_v21_verified.m` 仅修复了 P0 运行错误，但各模块回调仍调用旧函数（如 `compute_effective_boley_analytical` 而非 `evaluate_boley`）
- **建议**: 分批更新回调以使用 v21 统一函数

### U04: 太阳入射角变化和 beta 角未建模
- **严重度**: P2
- **描述**: 轨道模块假设固定的太阳入射角，未考虑 beta 角随季节和轨道位置的变化
- **建议**: 在辐射模型中添加 beta 角参数和轨道力学计算

### U05: 截面温差仅通过 0 阶 Fourier 项估算
- **严重度**: P2
- **描述**: 热模型假设截面温度均匀，实际存在周向温差（Ding & Xue 2002 指出约 19.8K）
- **影响**: 低估了弯曲热弯矩
- **建议**: 添加一阶 Fourier 展开项（cosθ 摄动温度）

### U06: 部分扫描版 PDF 无法可靠提取公式
- **严重度**: P3
- **描述**: 23 篇扫描版 PDF（主要为清华 2002-2008 早期论文）OCR 质量差，公式可能丢失或错位
- **建议**: 对关键公式（如丁勇的 Fourier-FEM 温度场公式）进行人工核对

---

## 二、文献证据缺口

### G01: RSS τ_eff 公式无文献直接支持
- **公式**: τ_eff = √(τ_th² + τ_r²)
- **状态**: 代码工程假设（证据等级 D）
- **已采取措施**: 在 v21 中标注为"Engineering approximation"

### G02: 逃逸时间 3σ 阈值无文献标准
- **参数**: 3 倍初始噪声标准差作为逃逸阈值
- **状态**: 代码工程选择（证据等级 C）
- **已采取措施**: 在 v21 中标注为"Code-defined metric"

### G03: "最优铺层" [45/-45/45/-45] 的优化目标和约束未明确
- **文献**: 吴剑晨 (2021)
- **状态**: 文献提到该铺层对抗热冲击有利，但未给出完整的优化目标和 Pareto 前沿

---

## 三、需要在下一阶段完善

1. **完整时域仿真验证**: 用 v21 热求解器 + Newmark-β 积分器运行完整 TIV 仿真
2. **文献对照算例**: 复现 Wang 2022 Table 5 和 Fan 2020 实验工况
3. **GUI 全功能测试**: 交互式点击所有 29 个 Tab 的功能按钮
4. **用户文档**: 编写面向用户的使用说明
5. **代码注释**: 补充关键公式的文献引用注释

---

## 四、已完成（无需进一步处理）

- ✅ P0 运行错误全部修复（4项）
- ✅ 统一频率入口 solve_structural_modes()
- ✅ 统一 Boley/DAF evaluate_boley()
- ✅ Rayleigh 阻尼 build_rayleigh_damping()
- ✅ 重力双模式 gravity_correction_factor_v21()
- ✅ Hub-Beam 量纲修复 compute_hub_beam_frequency_v21()
- ✅ 复合材料真 CLT laminate_CLT_v21()
- ✅ 隐式热求解器 solve_thermal_transient_v21()
- ✅ 三源辐射模型 radiation_orbit_model_v21()
- ✅ OAT 灵敏度 compute_sensitivity_v21()
- ✅ 自适应时间步长 adapt_time_step_v21()
- ✅ 逃逸时间修复 detect_escape_time_v21()
- ✅ 关键公式的文献证据矩阵（13 条）
- ✅ 代码-文献追踪矩阵（15 条）
- ✅ 统一物理模型规范
- ✅ 统一数据字典

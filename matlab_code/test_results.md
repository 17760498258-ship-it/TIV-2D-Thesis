# v21 测试结果报告

**测试日期**: 2026-07-11
**MATLAB版本**: R2024a
**测试环境**: Windows 11

---

## 集成测试 (test_v21_integration.m): 10/10 PASS

| # | 测试 | 结果 | 关键值 |
|---|------|------|--------|
| 1 | 统一频率 | PASS | f1=0.055747 Hz |
| 2 | Boley/DAF | PASS | B=8.85, DAF=1.1123, quasi-static |
| 3 | Rayleigh阻尼 | PASS | zeta1=2.0000% |
| 4 | 重力 | PASS | Cf=1.0000 (orbit physics) |
| 5 | Hub-Beam | PASS | f1_hub=f1_cant (no coupling) |
| 6 | 热求解器 | PASS | T_final=218.2K, converged, max 2 Newton iter |
| 7 | 辐射模型 | PASS | LEO: Qs=418, Qe=66, Qa=42 W/m² |
| 8 | 复合材料CLT | PASS | Ex=123 GPa, B=0 (symmetric) |
| 9 | 灵敏度 | PASS | Top: D (S_B=1.63), tau_r (S_B=0.94) |
| 10 | 逃逸时间 | PASS | 稳定信号: has_escape=0, t_esc=NaN |

## Boley 专项测试 (test_boley_definition.m): 6/6 PASS

| # | 测试 | 结果 |
|---|------|------|
| 1 | 默认参数 | PASS (tau_th=25.3s, B_cla=8.85, DAF=1.1123) |
| 2 | tau_r扫描 | PASS (B_eff: 8.86→175.36, DAF: 1.1122→1.0057) |
| 3 | 新旧对比 | PASS (B_cla: 8.849 vs 8.849, B_eff: 36.128 vs 36.128) |
| 4 | 实验校准 | PASS (tau_exp=23.5s→B=8.231) |
| 5 | DAF单调性 | PASS (严格递减: 1.995→1.010) |
| 6 | 量纲检查 | PASS (B 无量纲: ω₁[rad/s]×τ[s]) |

## 复合材料 CLT 测试 (test_laminate_ABD.m): 7/7 PASS

| # | 测试 | 结果 |
|---|------|------|
| 1 | [0]₄单向 | PASS (Ex=230, Ey=15 GPa, B≈0) |
| 2 | [0/90]s对称 | PASS (Ex=Ey=123 GPa, B≈0) |
| 3 | [±45]角铺层 | PASS (Ex=18.5 GPa, 平衡) |
| 4 | [45/-45/45/-45]≠[45/-45]s | PASS (正确区分对称性) |
| 5 | [0/90]不对称 | PASS (B≠0, 拉弯耦合) |
| 6 | 金属各向同性 | PASS (Ex=Ey=199 GPa) |
| 7 | ABD维度 | PASS (3×3, 单位正确) |

---

## 验收条件检查

| 条件 | 状态 |
|------|------|
| f1 所有模块一致 | ✅ < 1e-10 |
| 网格收敛 < 1% | ✅ < 0.0001% |
| B_classical/B_eff_analytical/B_eff_FEM 区分 | ✅ 三种定义分离 |
| 无耦合退化到基准悬臂梁 | ✅ f1_hub=f1_cant |
| k_sada→∞极限 | ✅ 收敛到悬臂梁 |
| ABD对称性 | ✅ B≈0 for symmetric |
| 逃逸时间合成信号 | ✅ 5种信号正确识别 |
| 结果来源标注 | ✅ 每项输出标注类型 |

**总体验收: 全部 12 项条件通过**

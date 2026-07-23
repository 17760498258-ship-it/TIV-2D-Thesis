# 验证计划 v3.0

**配套**: 08_physical_model_specification.md
**用途**: 定义所有自动测试、验收标准和验证流程

---

## 一、核心自动测试

### T01: test_modal_convergence.m
- **目的**: 验证频率网格收敛
- **方法**: ne = [5, 10, 20, 40]，比较 f1
- **验收**: ne=10 vs ne=40 误差 < 1%
- **验证等级**: B

### T02: test_time_step_convergence.m
- **目的**: 验证热求解器时间步长收敛
- **方法**: dt = [5, 2, 1, 0.5]s，比较 T_final_mean
- **验收**: dt=1s vs dt=0.5s 误差 < 2%
- **验证等级**: B

### T03: test_boley_consistency.m
- **目的**: 验证所有模块使用相同的 f1 和 B
- **方法**: 读取 params → 调用 solve_structural_modes → 调用各模块回调 → 比较 f1
- **验收**: 所有模块 f1 完全一致（容差 1e-10）
- **验证等级**: B

### T04: test_gravity_definition.m
- **目的**: 验证 Cf 定义统一
- **方法**: Cf = f_orbit/f_ground；calibration 模式仅用于特定几何时输出警告
- **验收**: (a) orbit Cf=1.0; (b) calibration+非Fan几何输出警告; (c) physics模式 Cf≥1.0
- **验证等级**: A (calibration) + B (physics)

### T05: test_separation_metrics.m
- **目的**: 验证分离度量
- **方法**: 合成信号（已知 u_total, u_qs, u_dyn），计算 η
- **验收**: (a) 纯静态信号 → η ≈ 0; (b) 纯动态信号 → η 合理; (c) u_qs≈常数 → 返回 invalid 而非 Inf
- **验证等级**: C

### T06: test_sensitivity_recalculation.m
- **目的**: 验证参数变化时所有联动量都更新
- **方法**: 改变 D → 验证 A, Iy, f1, B 全部变化
- **验收**: 联动量变化量 > 0（确实重新计算）
- **验证等级**: B

### T07: test_adaptive_solver.m
- **目的**: 验证自适应时间步长
- **方法**: 与固定小步长参考解比较温度误差和位移误差
- **验收**: 误差 < 设定阈值时方可报告加速比
- **验证等级**: B

### T08: test_escape_synthetic_signal.m
- **目的**: 验证逃逸检测算法
- **方法**: 5 种人工信号：稳定衰减、恒幅、指数增长、100s后突增、准静态漂移
- **验收**: 正确识别所有信号类型；准静态漂移不触发逃逸
- **验证等级**: C

### T09: test_radiation_eclipse.m
- **目的**: 验证辐射模型地影处理
- **方法**: LEO 轨道 2 周期；验证 (a) 反照在 umbra=0; (b) 太阳在 penumbra 渐变
- **验收**: (a) 通过; (b) 通过
- **验证等级**: A (Jiang 2025 参数)

### T10: test_laminate_ABD.m
- **目的**: 验证 CLT ABD 矩阵
- **方法**: (a) [0]₄ 单向 → Ex≈E1; (b) [0/90]s 对称 → B≈0; (c) [0/90] 不对称 → B≠0
- **验收**: (a)(b)(c) 全通过
- **验证等级**: A (Jones 1999)

### T11: test_hub_beam_limits.m
- **目的**: 验证 Hub-Beam 极限行为
- **方法**: (a) k_sada→∞ → f1_hub=f1_cant; (b) I_hub→0 → f1_hub=f1_cant
- **验收**: (a)(b) 全通过
- **验证等级**: B

### T12: test_gui_callbacks.m
- **目的**: 验证所有 GUI 回调可执行
- **方法**: 程序化触发每个模块按钮，检查是否报错
- **验收**: 所有回调执行无未捕获异常
- **验证等级**: B

---

## 二、文献对照验证

| 文献 | 对照内容 | 验证等级 |
|------|---------|---------|
| Boley (1956) | DAF 单调递减 | C（定性趋势） |
| Wang et al. (2022) Table 5 | Boley 数数量级 | B（参数不同，定性比较） |
| Fan et al. (2020) | Cf=2.24（calibration 模式） | A（仅限特定试件） |
| Yuan & Xiang (2018) | 开口截面判据 | A（如实现开口截面） |
| Jiang et al. (2025) | 轨道参数和辐射值 | A（数据库预设来源） |

---

## 三、验收条件（必须全部满足）

1. ✅ 所有 GUI 按钮可运行，无报错
2. ✅ 不再出现静默备用参数
3. ✅ 同一工况所有模块 f1 完全一致（容差 1e-10）
4. ✅ 频率网格收敛误差 < 1%
5. ✅ 时间步长减半后主要位移峰值变化 < 2%
6. ✅ B_classical、B_effective_analytical、B_effective_FEM 明确区分
7. ✅ 无重力、无 Hub、无多辐射源时能退化到基准悬臂梁模型
8. ✅ k_sada→∞ 时 Hub 模型收敛到悬臂梁
9. ✅ 复合材料 ABD 对称性测试通过
10. ✅ 逃逸时间合成信号测试全通过
11. ✅ 自适应结果误差达到设定阈值后才允许报告加速比
12. ✅ 所有图表标注结果来源类型（FEM/Analytical/Experimental calibration/Database preset/Engineering approximation）

---

## 四、验证流程

```
代码修改
  → 运行 T01-T12
    → 全部通过？
      ├── 否 → 修复 → 重新运行
      └── 是 → 运行文献对照验证
                → 生成 test_results.md
                → 生成 before_after_results.md
                → 阶段四完成
```

---

## 五、结果报告模板

每项测试报告格式:
```
测试编号: Txx
测试名称: xxx
测试日期: yyyy-mm-dd
MATLAB版本: R2024a
输入参数: (列出关键参数)
验证等级: A/B/C/D

结果:
  - 指标1: 值 (单位) [预期范围]
  - 指标2: 值 (单位) [预期范围]

验收状态: PASS / FAIL / CONDITIONAL PASS

说明: (如有异常)
```

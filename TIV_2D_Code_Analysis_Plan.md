# 二维结构代码系统性分析与优化方案

> 版本: v1.0 | 日期: 2026-06-27

---

## 1. 文件清单与调用关系

```
src/model_2D/  (8 个文件)
├── create_2D_plate_model.m      ← 函数名: plate_params (不一致!)
│     输入: ('Lx',val,'Ly',val,...)
│     输出: pp (flat: .geom, .matl, .thermal, .bc, .solver, .mesh, .obs)
│
├── compute_2D_thermal_load.m    ← 函数名: plate_heat_flux (不一致!)
│     输入: t_vec, pp, sun_angle_deg
│     输出: I_eff (1×nSteps), sun_info
│
├── compute_2D_temperature.m     ← ⚠ 旧模块 (稳态板厚模型, 已被替代)
│     输入: pp, I_sun_t, t_vec
│     输出: T_field, T_diff (使用稳态公式: ΔT = q·t/k ≈ 0.006K)
│     状态: 被 solve_2D_TIV_response 调用但结果被丢弃
│
├── solve_2D_plate_response.m    ← 函数名: plate_solver_2D (不一致!)
│     输入: pp, I_sun_t, t_vec
│     内部: Block 4 (瞬态温度) + Block 5 (梁网格+Newmark) + Block 6 (FFT)
│     输出: result (.W_field, .T_field, .qs_corner, .dyn_amp, ...)
│
├── solve_2D_TIV_response.m      ← 统一入口 (params → results)
│     输入: params (.geometry|.material|.thermal|.solver)
│     内部: Step 0 (向后兼容) → pp → I_sun → plate_solver_2D → postprocess
│     输出: results (.time, .q_t, .T_field, .W_field, .w_center, ...)
│
├── postprocess_2D_response.m    ← FFT + 位移分解
│     输入: t_vec, W_field, T_field, pp, dt_val
│     输出: result (.qs_corner, .dyn_amp, .f_main, ...)
│
├── plate_analysis_modules.m     ← Block 7-9: 角度扫描/重力/DAF-α/GUI接口
│     包含: plate_angle_sweep, plate_gravity_compare, plate_daf_alpha
│
└── plot_2D_results.m            ← 导出模块 (已重写, v2.0)

调用链:
  GUI → solve_2D_TIV_response → plate_heat_flux + plate_solver_2D + postprocess_2D_response
  调试 → 同上, 通过 tests/run_debug_2D_plate.m
```

---

## 2. 诊断发现的 8 个问题

### P1: 函数名与文件名不一致 (3 处)

| 文件 | 内部函数名 | 应该 |
|------|-----------|------|
| `create_2D_plate_model.m` | `plate_params` | `create_2D_plate_model` |
| `compute_2D_thermal_load.m` | `plate_heat_flux` | `compute_2D_thermal_load` |
| `solve_2D_plate_response.m` | `plate_solver_2D` | `solve_2D_plate_TIV` |

**影响**: 调用者需知旧名, 新人读代码困惑。

### P2: 死代码 — compute_2D_temperature.m

`compute_2D_temperature.m` 使用**稳态板厚温差公式** (`ΔT=q·t/k≈0.006K`), 已被 `plate_solver_2D` 内部的**瞬态两节点模型**替代。

`solve_2D_TIV_response.m:48` 调用它但结果被丢弃 (temperature from solver_result is used instead)。

**建议**: 删除或标记 `@deprecated`。

### P3: 温度场被求解两次

`solve_2D_TIV_response` 先调用 `compute_2D_temperature` (旧), 再调用 `plate_solver_2D` (新, 内部再次求解温度)。温度场被计算了两次。

**影响**: 浪费时间, 且旧模块的结果被丢弃。

### P4: 文献物理差距 — 薄金属板 T_diff 本征小

文献综述 (§4.2) 指出: "二维板壳结构的热致响应评价不宜简单套用一维杆件方式...板壳结构通常具有较高的面内刚度...评价指标更适合采用临界温度、无量纲振幅、模态频率变化。"

**物理事实**: 2mm Al 板在太阳常数下的稳态板厚温差 ≈ 0.003K, 瞬态峰值 ≈ 0.5K。即使完全正确计算, 热弯矩也极小。

**文献解决方案**:
- Hamza-Cherif[40]: 使用 40m 大尺度 (挠度 ∝ L²)
- Saetta & Rega[27]: 关注屈曲后非线性
- FGM 论文: 使用低导热材料 (陶瓷)

### P5: 无面内热传导 → 温度场均匀

当前 `plate_solver_2D` 的 Block 4 中所有节点的温度演化为独立 ODE (无空间耦合)。结果: `T_field` 所有行完全相同, 无空间温差, 位移场仅反映悬臂弯曲模态。

### P6: GUI addSec 使用脆弱的 ans.Layout.Row

`apps/TIV_2D_GUI.m:278`: `uilabel(...); ans.Layout.Row=r;`

如果任何中间操作产生未赋值输出, `ans` 被覆盖, 布局错乱。

### P7: postprocess 中 f1_FEM 始终为 NaN

`postprocess_2D_response.m` 不计算 FEM 特征值 (`f1_FEM = NaN`), 但调用者期望此字段。

### P8: 测试脚本过多 (4 个)

```
tests/run_validation_2D_plate.m    ← 10项验证 (与 run_debug 功能重叠)
tests/run_debug_2D_plate.m         ← 调试脚本 (主要使用)
tests/run_validation_2D_backend.m  ← 后端测试 (5项)
tests/diagnose_2D_backend.m        ← 诊断脚本
```

4 个脚本功能重叠, 维护负担大。

---

## 3. 文献对照

| 文献 | 关键发现 | 对本代码的意义 |
|------|----------|---------------|
| Hamza-Cherif[40] | 40m 板 Al −0.46m TOTAL | 大尺度板挠度可达数十cm, 代码应能复现趋势 |
| Thornton[9] | HST 254mm STAT (梁+毯) | 非纯板, 不可直接比较 |
| 吴剑晨[33] | IGA DOF 减少 52-71% | 方法对比参考, 同参数可比较 FEM vs IGA |
| Saetta[27] | 临界屈曲温度附近响应放大 | 薄板 TIV 与屈曲耦合 |
| 本文综述 §4.2 | "二维不宜套用一维 DYN mm 方式" | 评价指标应包含临界温度/无量纲振幅/频率变化 |

---

## 4. 优化方案

### Phase 1: 清理 (保证功能不变)

| # | 文件 | 行动 |
|---|------|------|
| 1.1 | `compute_2D_temperature.m` | 标记 `@deprecated`, 函数体替换为 warning + 重定向到 `plate_solver_2D` |
| 1.2 | `solve_2D_TIV_response.m` | 删除对 `compute_2D_temperature` 的调用 |
| 1.3 | `create_2D_plate_model.m` | 添加 `create_2D_plate_model` 别名包装器 |
| 1.4 | `compute_2D_thermal_load.m` | 添加 `compute_2D_thermal_load` 别名包装器 |
| 1.5 | `solve_2D_plate_response.m` | 添加 `solve_2D_plate_TIV` 别名包装器 |
| 1.6 | `apps/TIV_2D_GUI.m` | 修复 `addSec` 的 `ans` 脆弱模式 |
| 1.7 | `postprocess_2D_response.m` | 添加 FEM 特征值计算 (`f1_FEM`) |

### Phase 2: 物理增强 (可选, 需确认)

| # | 文件 | 行动 |
|---|------|------|
| 2.1 | `plate_solver_2D` Block 4 | 添加简化的面内热传导 (根部恒温边界条件) |
| 2.2 | 新文件 | 添加 `plate_inplane_thermal_BC` 函数 |

### Phase 3: 测试整合

| # | 行动 |
|---|------|
| 3.1 | 保留 `run_debug_2D_plate.m` 作为主要调试脚本 |
| 3.2 | 删除或合并 `run_validation_2D_backend.m` 和 `diagnose_2D_backend.m` |
| 3.3 | `run_validation_2D_plate.m` → 简化为快速健全性检查 |

---

## 5. 建议实施顺序

```
Phase 1 (清理):  1.3 → 1.4 → 1.5 → 1.2 → 1.1 → 1.6 → 1.7
  每步后运行 tests/run_debug_2D_plate.m 确认无退化

Phase 2 (增强):  2.1 (需确认)
Phase 3 (整合):  3.1-3.3
```

**预计工作量**: Phase 1 约 1-2 小时, 全部为低风险清理操作。

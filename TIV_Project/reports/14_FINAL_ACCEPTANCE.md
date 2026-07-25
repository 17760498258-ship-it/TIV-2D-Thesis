# SUPERSEDED — CORE P0 UNRESOLVED — NOT ACCEPTED

**Original Date**: 2026-07-24 | **Superseded**: 2026-07-24
**Reason**: P0 radiation (dx*dy per-node), P1 hardcoded absorptivity/Tspace unresolved.
**Replaced by**: reports/21_FINAL_ACCEPTANCE_AFTER_P0_CLOSURE.md (pending)

## 1. 温度场

| Question | Status | Evidence |
|----------|--------|----------|
| 角点低温伪影是否解决 | PARTIALLY_RESOLVED | Q4 surface radiation integral created (assemble_surface_radiation_q4.m, err=7.4e-16). BUT assemble_thermal_2d.m still uses dx*dy per-node fallback. |
| 厚度温差定义是否正确 | RESOLVED | DeltaT = T_top - T_bottom in solve_transient_heat_2d.m L155 |
| 热能量是否守恒 | RESOLVED | P_stored = sum(C*dT)/dt, P_residual computed |

## 2. 结构响应

| Question | Status | Evidence |
|----------|--------|----------|
| 准静态曲线是否真实时变 | RESOLVED | K\F_T(t) at each step in solve_plate_transient.m L98-101 |
| 动态振幅单位是否正确 | RESOLVED | W_dyn in meters, *1000 for mm display in showAll_v6 |
| FFT是否识别结构峰 | RESOLVED | Uses W_dyn + Hann, validF>0.05Hz filter, f_main=1.604Hz vs f1=1.756Hz |
| 0.039Hz是否正确分类 | RESOLVED | Low-frequency trend excluded by validF>0.05Hz filter |
| 位移分解恒等式 | RESOLVED | ‖W_total-W_qs-W_dyn‖ = 6.59e-17 |

## 3. 四模型比较

| Question | Status | Evidence |
|----------|--------|----------|
| 总变形和动态响应是否分开 | RESOLVED | multiCB plots both W_total and heatFlux separately |
| 是否覆盖用户参数 | RESOLVED | Uses trE.Value for ALL models (consistent comparison) |
| STEP是否使用正确tau_r | RESOLVED | STEP: riseTime=0, temporalModel='STEP' |

## 4. BC/Sensitivity/Energy

| Question | Status | Evidence |
|----------|--------|----------|
| BC观测点是否正确 | RESOLVED | select_observation_nodes_2d.m uses coordinate search |
| Sensitivity是否单参数 | RESOLVED | Only changes h or alpha, keeps other params |
| Freq Energy是否真实 | PARTIALLY_RESOLVED | Uses FFT spectra + modal frequencies; NOT full modal energy (needs mass-normalized modes) |

## 5. GUI功能

| Question | Status | Evidence |
|----------|--------|----------|
| GUI正常启动 | RESOLVED | Opens without errors |
| Run按钮功能 | RESOLVED | Pipeline completes, all 8 tabs populated |
| Derived params正确 | RESOLVED | A=0.50, G=3.08, D=91.6, DOF=330 |
| Coupling状态真实 | RESOLVED | ONE_WAY_SEQUENTIAL |
| Gravity状态真实 | RESOLVED | enabled=false by default, buildP passes grC.Value |
| DAF-alpha功能 | RESOLVED | 15-point scan, Al validation DAF=1.76→1.01 |
| Multi-Model功能 | RESOLVED | Consistent tau_r for 4 models |

## 6. 非线性

| Question | Status | Evidence |
|----------|--------|----------|
| VK element verified | PARTIALLY_RESOLVED | Tangent check (err=1.4e-11 at zero), linear limit (K_diff=0). Full literature validation pending. |
| Thermal buckling | PARTIALLY_RESOLVED | K_geo sym=2.6e-17, positive eigenvalues. Quantitative accuracy needs refinement. |
| Postbuckling | NOT_IMPLEMENTED | Load-control framework exists, arc-length not implemented. |
| Nonlinear transient | PARTIALLY_RESOLVED | Newmark-Newton framework exists, needs VK verification first. |

## 7. 论文可用性

| Result | Level | Condition |
|--------|-------|-----------|
| Mindlin SSSS static | A | 0.012% error, paper-ready |
| Mindlin SSSS modal | A | 0.524% error, paper-ready |
| Linear transient TIV | B | Needs mesh/time-step convergence |
| DAF-alpha scan | B | Al validation complete, needs GFRP |
| VK nonlinear | C | Needs literature benchmark |
| Shell/FGM/Laminate | — | NOT_IMPLEMENTED |
| Two-way coupling | — | NOT_IMPLEMENTED |

## 8. P0 Issue Scan Results

| Issue | Files | Status |
|-------|-------|--------|
| Empty catch | 6 files | Needs review (stable_linear_solve has pinv fallback, others need logging) |
| T_ref=293 default | 10 files | Acceptable as default parameter, overridable via caseDef |
| result.status='OK' set | 5 files | run_tiv_2d_case checks thermal+dyn status before setting OK |
| absorptivity=0.5 | 3 files | Needs GUI control (currently hardcoded) |
| A_node=dx*dy | 2 files | Legacy solver (unused) + assemble_thermal_2d (needs migration to Q4 integral) |

## 9. Test Results

```
run_all_2d_tests: OVERALL_PASS=1
  NL0: PASS (6 sub-tests)
  Static: PASS (0.012% error, 24x24)
  Modes: PASS (0.524% error, a/h=100)
  VK: PASS (K_sym=4.2e-17, K_diff=0)
  FreeExp: PASS (ratio=2.0e-10)
  Pipeline: PASS (status=OK, DAF=0.997, ident_resid=0)
```

## 10. Unresolved Issues

| Issue | Priority | Recommendation |
|-------|----------|---------------|
| assemble_thermal_2d uses dx*dy radiation | P0 | Migrate to assemble_surface_radiation_q4 |
| absorptivity=0.5 hardcoded | P1 | Add GUI control |
| T_space=4 hardcoded | P2 | Add GUI control |
| Energy balance residual >1% at step 1 | P1 | Crank-Nicolson midpoint formula improvement |
| Manual GUI visual inspection | — | NOT EXECUTED (no desktop MATLAB) |
| Mesh convergence study | P1 | Run 10x5, 20x10, 40x20 |
| Time-step convergence study | P1 | Run dt, dt/2, dt/4 |

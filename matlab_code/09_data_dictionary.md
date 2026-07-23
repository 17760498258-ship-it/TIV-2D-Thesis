# 数据字典 v3.0

**配套**: 08_physical_model_specification.md
**用途**: 统一所有模块的变量名、单位、数据来源和流向

---

## 一、参数结构 `params`

| 字段 | 类型 | 默认值 | 单位 | 来源 | GUI 控件 |
|------|------|--------|------|------|----------|
| l | double | 5.91 | m | lengthEdit | 几何面板 |
| d | double | 0.02184 | m | diameterEdit | 几何面板 |
| thick | double | 0.000235 | m | thicknessEdit | 几何面板 |
| ne | integer | 10 | — | elementsEdit | 几何面板 |
| A | double | (计算) | m² | solve_structural_modes | 自动显示 |
| Iy | double | (计算) | m⁴ | solve_structural_modes | 自动显示 |
| J | double | (计算) | m⁴ | solve_structural_modes | 自动显示 |
| Mtip | double | 5 | kg | tipMassEdit | 几何面板 |
| Jtip | double | 200 | kg·m² | tipInertiaEdit | 几何面板 |
| E | double | 193e9 | Pa | modulusEdit×1e9 | 力学面板 |
| rho | double | 7010 | kg/m³ | densityEdit | 力学面板 |
| nu | double | 0.3 | — | poissonEdit | 力学面板 |
| mu | double | 0.02 | —(模态阻尼比 ζ) | dampingEdit | 力学面板 |
| c | double | 502 | J/(kg·K) | heatCapEdit | 热学面板 |
| k | double | 16.61 | W/(m·K) | conductEdit | 热学面板 |
| alpha | double | 1.613e-5 | /K | alphaEdit | 热学面板 |
| epsilon | double | 0.13 | — | emissivityEdit | 热学面板 |
| T0 | double | 173 | K | initTempEdit | 热学面板 |
| dt | double | 0.1 | s | dtEdit | 分析设置 |
| t_end | double | 1000 | s | timeEdit | 分析设置 |
| heat_flux_mode | char | 'constant' | — | heatFluxModeDropdown | 热流面板 |
| heat_flux_max | double | 1372 | W/m² | heatFluxMaxEdit | 热流面板 |
| heat_flux_rise_time | double | 100 | s | heatFluxRiseTimeEdit | 热流面板 |
| heat_flux_start_time | double | 0 | s | heatFluxStartEdit | 热流面板 |
| orbit_preset | char | 'manual' | — | orbitDropdown | 热流面板 |
| orbit_period | double | 5400 | s | orbitPeriodEdit | 热流面板 |
| shadow_ratio | double | 0.35 | — | shadowRatioEdit | 热流面板 |
| penumbra_s | double | 10 | s | penumbraEdit | 热流面板 |
| include_gravity | logical | false | — | gravityCheckbox | 重力面板 |
| g | double | 9.81 | m/s² | gravityEdit | 重力面板 |
| gravity_test_mode | char | 'orbit' | — | gravityModeDropdown | 重力面板 |
| is_coupled | logical | true | — | coupledRadio | 分析设置 |
| cross_section_type | char | 'closed' | — | crossSectionDropdown | 分析设置 |
| material_name | char | 'User' | — | materialDropdown | 力学面板 |
| use_temp_dependent | logical | false | — | tempDepCheckbox | 力学面板 |
| use_exp_tau | logical | false | — | expTauCheckbox | 热流面板 |
| tau_exp | double | 23.5 | s | expTauEdit | 热流面板 |
| vsun | double(3×1) | [-1;0;√3] | — | sunVectorEdit | 分析设置 |
| use_adaptive_dt | logical | false | — | adaptiveDtCheckbox | 分析设置 |

---

## 二、模态结构 `modal`

**来源**: solve_structural_modes(params)

| 字段 | 类型 | 单位 | 说明 |
|------|------|------|------|
| frequencies | double(n×1) | Hz | 固有频率（升序） |
| omega | double(n×1) | rad/s | 角频率 |
| modes | double(m×n) | — | 振型矩阵 |
| K | double(m×m) | N/m, N·m/rad | 约束后刚度矩阵 |
| M | double(m×m) | kg, kg·m² | 约束后质量矩阵 |
| A | double | m² | 截面积（精确圆环） |
| Iy | double | m⁴ | 惯性矩（精确圆环） |
| J | double | m⁴ | 扭转常数 |
| D | double | m | 外径 |
| Di | double | m | 内径 |
| n_dof | integer | — | 约束后自由度 |
| ne | integer | — | 单元数 |
| residuals | double(n×1) | — | 特征值残差 |

---

## 三、Boley 结构 `boley`

**来源**: evaluate_boley(params, modal, thermalResult)

| 字段 | 类型 | 单位 | 来源类型 |
|------|------|------|---------|
| f1 | double | Hz | FEM |
| omega1 | double | rad/s | FEM |
| tau_th_classical | double | s | Analytical |
| tau_eff_analytical | double | s | Engineering approximation |
| tau_eff_fem | double 或 NaN | s | FEM |
| B_classical | double | — | Analytical |
| B_effective_analytical | double | — | Engineering approximation |
| B_effective_fem | double 或 NaN | — | FEM |
| DAF_theory_classical | double | — | Analytical |
| DAF_theory_analytical | double | — | Engineering approximation |
| DAF_fem_extracted | double 或 NaN | — | FEM |
| response_type | char | — | Analytical (classification) |

---

## 四、热求解结果 `thermal`

**来源**: solve_thermal_transient_v21(params, modal)

| 字段 | 类型 | 单位 | 说明 |
|------|------|------|------|
| t | double(Nt×1) | s | 时间向量 |
| T | double(Nx×Nt) | K | 温度场 |
| T_mean | double(Nt×1) | K | 平均温度 |
| T_grad | double(Nt×1) | K | 端部-根部温差 |
| Q_abs | double(Nt×1) | W/m² | 吸收热流 |
| converged | logical | — | 全部收敛？ |
| energy_balance | double | J | 能量平衡残差 |

---

## 五、辐射结果 `rad`

**来源**: radiation_orbit_model_v21(params, t)

| 字段 | 类型 | 单位 | 来源类型 |
|------|------|------|---------|
| Qs | double(Nt×1) | W/m² | Analytical + Database preset |
| Qe | double(Nt×1) | W/m² | Analytical + Database preset |
| Qa | double(Nt×1) | W/m² | Analytical + Database preset |
| Q_total | double(Nt×1) | W/m² | Analytical |
| in_shadow | logical(Nt×1) | — | Analytical |
| in_penumbra | logical(Nt×1) | — | Analytical |
| orbit_info | struct | — | Database preset (Jiang 2025) |

---

## 六、阻尼结果 `damp`

**来源**: build_rayleigh_damping(modal, params)

| 字段 | 类型 | 单位 | 说明 |
|------|------|------|------|
| aM | double | 1/s | 质量比例系数 |
| aK | double | s | 刚度比例系数 |
| zeta1 | double | — | 一阶模态阻尼比 |
| zeta2 | double | — | 二阶模态阻尼比 |
| damping_ratio | double | — | 主阻尼比 (= params.mu) |

---

## 七、重力结果 `gcf`

**来源**: gravity_correction_factor_v21(params, modal)

| 字段 | 类型 | 单位 | 来源类型 |
|------|------|------|---------|
| mode | char | — | 'calibration' 或 'physics' |
| f_orbit | double | Hz | FEM |
| f_ground | double | Hz | FEM (physics) 或 Experimental calibration |
| Cf | double | — | Cf = f_orbit/f_ground |

---

## 八、禁止使用的变量名

| 旧变量名 | 问题 | 替代 |
|---------|------|------|
| tau_T | 不明确，可能是 τ_th 或 T_eff | 使用 tau_th_classical 或 tau_eff_analytical |
| B | 不区分经典/有效 | 使用 B_classical, B_effective_analytical, B_effective_fem |
| Cg | 与 Cf 方向混淆 | 只用 Cf = f_orbit/f_ground |
| mu (作为黏性系数) | 与阻尼比混淆 | 阻尼比用 zeta，黏性系数用 c_phys |
| D (在 solve_structural_modes 中) | 与直径 D 冲突 | eig() 输出使用 Lambda |

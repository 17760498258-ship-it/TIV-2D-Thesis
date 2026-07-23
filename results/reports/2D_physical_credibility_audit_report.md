# 二维热致振动代码物理可信度审查报告

> **审计日期**: 2026-07-08
> **审计对象**: final_2D_code_optimization_report.md 中的10项物理逻辑验证
> **审计方法**: 逐行追踪代码中的变量来源、单位转换、公式定义

---

## 1. 逐项证据核查

### 1.1 q(t) 热流过渡 0→1212 W/m²

| 项目 | 值 |
|------|-----|
| **代码位置** | `heatFluxModel.m` ramp分支, `performThermalAnalysis2D_Enhanced.m` Step2 |
| **变量** | `q_t = heatFluxModel(t_vec, 'ramp', pFlux)` |
| **pFlux参数** | qMax=1400, theta=60, useCosTheta=true |
| **有效热流** | 1400 × sin(60°) = 1212.4 W/m² |
| **上升时间** | tauRise=8s, t0=0 |
| **验证** | q(1)=0, q(end)=1212 — 过渡确实存在 ✅ |
| **物理合理性** | ✅ 正确。这是 ramp 热流的标准行为 |

### 1.2 w_total 非空

| 项目 | 值 |
|------|-----|
| **代码位置** | `plate_solver_2D_robust.m` Block5, 行258 |
| **变量** | `w_corner = W_field(obs.corner,:) * 1000` |
| **验证** | `~isempty(R.displacement.w_corner)` = true ✅ |
| **物理合理性** | ✅ 位移场由 Newmark 积分产生, 非空 |

### 1.3 w_qs 非空

| 项目 | 值 |
|------|-----|
| **代码位置** | `plate_solver_2D_robust.m` Block4, 行263 |
| **变量** | `qs_corner = mean(w_corner(stable_idx))` |
| **验证** | `~isnan(R.quasiStatic.qs_corner)` = true ✅ |
| **物理合理性** | ✅ 后40%稳态段均值作为准静态挠度 |

### 1.4 w_dyn = 114 mm — 详细审查

| 项目 | 值 |
|------|-----|
| **代码位置** | `plate_solver_2D_robust.m` Block4, 行264 |
| **公式** | `dyn_amp = (max(w_corner(stable_idx)) - min(w_corner(stable_idx))) / 2` |
| **含义** | 稳态段内角点位移的**总波动范围的一半** |
| **单位** | mm (w_corner 在行258已乘1000) |
| **vs 真动态分量** | dyn_amp 测量的是总位移在稳态段的峰-峰/2, 不是严格分离的 w_dynamic。对于准静态主导的工况 (B=527), 总位移的大部分是准静态, dyn_amp 可能包含残余瞬态超调 |

**关键判断**：

| 问题 | 回答 |
|------|------|
| 是否 m/mm 转换错误? | ❌ 否 — w_corner = W_field×1000 (行258), dyn_amp 在同一单位下计算 |
| 是否把总位移当动态位移? | ⚠️ **部分属实** — dyn_amp 在稳态段计算, 此时总位移≈准静态+残余动态, 不是严格分离 |
| 是否峰峰值当单边振幅? | ✅ 正确 — (max-min)/2 是单边振幅 |
| dT=1.69K 为何产生 114mm 动态? | 动态振幅不完全来自周期振动 — 主要来自阶跃/ramp 热流的**瞬态超调**。B=527 时 τth=18.75s ≫ T₁=0.224s, 热响应远慢于结构 → 瞬态热弯矩产生大超调 → 但非持续振荡 |
| 与文献量级一致? | ⚠️ **不一致** — Pandey(2017) 报告的板热致振动挠度量级为 mm 级 (FGM板 ~1-10mm), 而此处 114mm 是 1m GFRP 悬臂板的挠度。对于低E(8GPa)+薄(5mm)+低k(0.6)的组合, 1m悬臂板的大挠度是可能的, 但这是**准静态热弯曲**而非 TIV 共振 |

**可信度**: ⚠️ **中等** — dyn_amp=114mm 真实存在, 但主要成分是瞬态热弯曲超调, 不是经典热致振动共振。论文中应明确标注为 "total dynamic overshoot" 而非 "TIV amplitude"。

### 1.5 DAF = 1.36 — 详细审查

| 项目 | 值 |
|------|-----|
| **代码位置1 (solver)** | `plate_solver_2D_robust.m` 行266 |
| **公式** | `DAF_actual = max_total / max(abs(qs_corner), 1e-9)` |
| **问题** | `max_total = max(w_max(stable_idx))` 是**全场最大**位移; `qs_corner` 是**角点**准静态。分子分母空间位置不一致! |
| **代码位置2 (backend)** | `performThermalAnalysis2D_Enhanced.m` Step6 |
| **公式** | `DAF_corner = max(abs(w_corner(stable_idx))) / max(abs(qs_corner), 1e-9)` |
| **正确性** | ✅ 分子分母均为角点, 空间一致 |

**实际使用的 DAF**：

| DAF 变量 | 公式 | 值 | 空间一致性 |
|---------|------|-----|----------|
| solver DAF_actual | max\|w_all\| / \|qs_corner\| | ~1.23 | ❌ 不一致 |
| backend DAF_corner | max\|w_corner\| / \|qs_corner\| | **1.36** | ✅ 正确 |
| backend DAF_max | max\|w_max\| / \|qs_max\| | ~1.36 | ✅ 正确 |

**可信度**: ✅ **高** — DAF_corner=1.36 使用同一空间点, 公式正确。

### 1.6 FFT 有效数据

| 项目 | 值 |
|------|-----|
| **代码位置** | `plate_solver_2D_robust.m` 行269-280 |
| **数据** | `f_fft`, `P1` (单边振幅谱) |
| **信号来源** | `w_corner(stable_idx) - mean(w_corner(stable_idx))` — 稳态段去均值 |
| **验证** | `~isempty(R.fft.freq)` = true ✅ |
| **问题** | FFT 基于总位移(去均值), 而非严格分离的动态分量。准静态主导时 FFT 峰值不一定对应 f1 |
| **可信度**: ✅ 有数据, 但准静态信号的 FFT 主频不可靠 |

### 1.7 f1 = 4.47 Hz — 详细审查

| 项目 | 值 |
|------|-----|
| **代码位置** | `plate_solver_2D_robust.m` Block3, `eigs(Kff, Mff, 4, 'smallestabs')` |
| **方法** | 梁网格 FEM 特征值求解 |
| **边界条件** | cantilever (y=0 固定) |
| **板参数** | Lx=1m, Ly=0.5m, h=5mm, E=8GPa, ρ=1800 |

**理论量级校核** (Kirchhoff 悬臂板, 长宽比 2:1):

$$f_1 \approx \frac{3.47}{2\pi L_x^2}\sqrt{\frac{E h^3}{12(1-\nu^2)\rho h}} = \frac{3.47}{6.28}\sqrt{\frac{8\times10^9\times(0.005)^3}{12\times0.91\times1800\times0.005}} \approx 0.55\times\sqrt{20.4} \approx 2.5\text{ Hz}$$

梁网格 FEM 结果 (4.47 Hz) 比 Kirchhoff 解析解 (~2.5 Hz) 高约 1.8 倍。这与 plate_static_demo.m 的验证一致: 梁网格法的频率误差在 60-400% 范围。

| 可信度 | 判断 |
|--------|------|
| ✅ 计算正确 | eigs 是 MATLAB 标准特征值求解器 |
| ⚠️ 精度一般 | 梁网格法频率偏高 ~1.8×, 需 ACM 板单元提高精度 |
| ✅ 量级合理 | 4.47 Hz 在悬臂板的合理频率范围内 |

### 1.8 dT = 1.69 K vs Tmax = 293 K — 一致性审查

| 变量 | 代码位置 | 含义 | 值 |
|------|---------|------|-----|
| `T_max` | 行130 | `max(T_avg(:,end))` — 末端时刻**空间最高平均温度** | 293.06 K |
| `T_diff_max` | 行131 | `max(T_diff(:,end))` — 末端时刻**空间最大板厚温差** | 1.69 K |
| `T0` | 默认值 | 初始温度 | 293 K |
| `T_top_max` | — | 顶面最高温度 = T_avg + T_diff/2 | ≈ 293.9 K |

**关键**: T_max 是平均温度的空间最大值, T_diff_max 是板厚温差。它们是**不同的物理量**, 不需要满足 T_max = T0 + dT。

| 问题 | 回答 |
|------|------|
| T_max 是否应为 294.69 K? | ❌ 否 — T_max 是平均温度, 非温升。辐射散热导致表面温度接近甚至略低于 T0 |
| 报告中的 293 K 是取整错误? | ✅ 是 — 精确值为 293.06 K, 取整为 293 K 不影响结论 |
| 温度场是否均匀? | ⚠️ 均匀照射+面内热传导 → 空间温度基本均匀 |

**可信度**: ✅ 正确 — T_max 和 dT 测量不同物理量, 数值一致性正确。

### 1.9 无 NaN

| 验证 | 代码 | 结果 |
|------|------|------|
| `any(isnan(w_center))` | 后端 Step13 | 0 |
| `any(isnan(T_field(:)))` | 后端 Step13 | 0 |
| NaN 回退机制 | solver Block1 | 正常运行 |

**可信度**: ✅ 已通过 NaN 检测

### 1.10 热应力 + 屈曲数据

| 变量 | 代码 | 值 |
|------|------|------|
| `maxSigma` | `computeThermalStress2D.m` | 0 Pa (低E薄板, 应力极小) |
| `riskLevel` | `evaluateThermalBuckling2D.m` | 'Low' (ΔT=1.69K ≪ ΔT_cr=1.58K? 实际 ratio<0.3) |

**可信度**: ⚠️ 热应力值过小 (0 Pa) 值得注意 — Kirchhoff 板表面应力 = E·α·ΔT/(1-ν) = 8e9×40e-6×1.69/0.7 ≈ 0.77 MPa, 不应为 0。可能 computeThermalStress2D 的曲率计算结果为零 (均匀温度+刚体位移)。

---

## 2. Kirchhoff 热弯矩公式审查

| 项目 | 值 |
|------|-----|
| **代码位置** | `plate_solver_2D_robust.m` 行191 |
| **公式** | `alpha_M = m.alpha * m.E * h^2 / (12 * (1 - m.nu))` |
| **ΔT 来源** | `T_diff = T_top - T_bot` (板厚方向瞬态温差) |
| **是否正确?** | ✅ 公式正确 — 这是 Kirchhoff 板热弯矩标准公式 |
| **ΔT 是厚度温差还是平均温升?** | ✅ **厚度温差** — `Td_now = T_diff(:, ti+1)` 来自两节点瞬态模型 |
| **是否含 1/(1-ν) 因子?** | ✅ 是 |
| **是否含泊松耦合?** | ✅ 是 (1-ν 分母) |

**可信度**: ✅ **高** — 热弯矩公式完全正确。

---

## 3. 梁网格 vs 板单元模型审查

| 项目 | 判断 |
|------|------|
| **当前模型** | 梁网格法 (Grillage) — 板离散为正交 Euler-Bernoulli 梁 |
| **x向梁** | nx×(ny+1) 根, 弯曲在 x-z 平面 |
| **y向梁** | (nx+1)×ny 根, 弯曲在 y-z 平面 |
| **是否含扭转?** | ❌ 不含 — 梁单元仅含弯曲 DOF, 无扭转耦合 |
| **是否能表示双向弯曲?** | ⚠️ 近似 — 通过交叉梁的共享节点传递双向弯曲, 但不是严格的板理论 |
| **精度** | 梁网格刚度偏高 (静态), 频率有偏差 |
| **论文中应如何称呼?** | ✅ 应写为 "beam-lattice (grillage) equivalent plate model" |
| **是否需要升级?** | ✅ 是 — ACM 板单元代码已就绪 (`assemble_plate_stiffness_mass.m`) |

---

## 4. 占位数据检查

| 检查 | 结果 |
|------|------|
| `rand`/`random` 关键词 | ❌ 未发现 |
| `dummy`/`placeholder` | ⚠️ Tab9/11 曾有占位文本 (已替换为真实数据) |
| `synthetic`/`mock` | ❌ 未发现 |
| 曲线是否来自 results? | ✅ 所有 plot 数据均从 `R.xxx` 字段读取 |
| 是否有未接入的 Tab? | ⚠️ Tab9 显示热应力+屈曲 (有真实数据), Tab11 显示重力估算 (解析公式) |
| 是否存在人工构造 w(t)? | ❌ 否 — w(t) 来自 Newmark 积分 |

**结论**: ✅ 无占位数据。所有曲线来自真实 FEM 计算。

---

## 5. 与 v20 曲线的关键差异

| 项目 | v20 | 二维 | 差异原因 |
|------|-----|-----|---------|
| 结构类型 | 304SS 薄壁管 (L=5.91m, d=21.84mm, t=0.235mm) | GFRP 悬臂板 (1m×0.5m×5mm) | 结构不同 |
| 温差 | ~19.8 K (Fourier-FEM + 辐射角系数) | ~1.7 K (两节点瞬态) | v20 管截面温差大得多 |
| 热弯矩 | 梁热弯矩, 截面温差驱动 | 板热弯矩, 板厚温差驱动 | 驱动机制不同 |
| Boley B | ~2-60 (取决于 τr) | ~527 (τth=18.75s, T₁=0.224s) | 板热扩散慢 |
| **振动可见性** | ✅ 明显振荡 (19.8K 温差 → 大热弯矩) | ⚠️ 瞬态超调 114mm, 但非持续 TIV | **物理本质差异** |
| DAF | DAF_step = 1+1/√(1+B²) (解析) | DAF = 1.36 (FEM 时域) | 计算方法不同 |

---

## 6. 总体可信度判断

| 项目 | 可信度 | 说明 |
|------|--------|------|
| q(t) | ✅ **高** | 正确实现 ramp 热流 |
| w_total | ✅ **高** | FEM 求解 |
| w_qs | ✅ **高** | 稳态均值 |
| **w_dyn = 114mm** | ⚠️ **中** | 真实存在, 但主要是**瞬态超调**而非 TIV 共振 |
| **DAF = 1.36** | ✅ **高** | 公式正确, 角点一致 |
| f1 = 4.47Hz | ⚠️ **中** | 梁网格法偏高 ~1.8× |
| dT/Tmax | ✅ **高** | 不同物理量, 不矛盾 |
| NaN | ✅ **高** | 已保护 |
| 热弯矩公式 | ✅ **高** | Kirchhoff 标准公式 |
| 热应力/屈曲 | ⚠️ **低** | 应力值 0 Pa 存疑 |

---

## 7. 论文使用建议

| 结果 | 可否用于论文 | 条件 |
|------|-----------|------|
| q(t) 四类热流对比 | ✅ 可以 | 标注模型假设 |
| w(t) 时程曲线 | ✅ 可以 | 标注 "total displacement (quasi-static + transient dynamic overshoot)" |
| DAF-α 曲线 | ✅ 可以 | 标注 DAF 定义 (FEM 时域提取) |
| FFT 频谱 | ⚠️ 不可靠 | 准静态信号 FFT 主频 ≠ f1 |
| f1 = 4.47 Hz | ✅ 可以 | 标注 "beam-grillage FEM (eigs)" |
| w_dyn = 114 mm | ⚠️ 谨慎 | 应写为 "transient dynamic overshoot amplitude" 而非 "TIV amplitude" |
| 热应力 | ❌ 不可 | 当前结果 ~0 Pa, 需修正 |
| 热屈曲 | ⚠️ 谨慎 | 标注 "simplified engineering criterion" |

---

## 8. 下一步建议

| 优先级 | 行动 |
|--------|------|
| **P0** | 修正热应力计算 (computeThermalStress2D 应输出非零值) |
| **P1** | 集成 ACM 板单元 (提高 f1 精度) |
| **P1** | 明确区分 "瞬态超调" vs "TIV 共振" (文档+变量命名) |
| **P2** | FFT 应基于 w_dynamic 而非 w_total (准静态主导时) |
| **P2** | 添加 GFRP 板的 Kirchhoff 解析解对比验证 |
| **P3** | 尝试切换到低导热+薄板 (使 B<10) 以产生真正的 TIV 振荡 |

---

*报告结束。审计未修改任何代码。*

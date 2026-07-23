# ThermalResponseAnalysisSystem_v20 — 修改前代码审计报告

**审计日期**: 2026-07-11
**审计方法**: 自动化正则扫描 + 逐函数审查 + MATLAB依赖分析
**主程序**: `ThermalResponseAnalysisSystem_v20.m` (6050行)
**依赖函数**: 15个直接依赖 + 约30个间接依赖

---

## 依赖摘要

| 项目 | 状态 |
|------|------|
| `compute_separation_metrics.m` | ✅ 存在 |
| Signal Processing Toolbox | ✅ v24.1 已安装 |
| 15个直接依赖函数 | ✅ 全部在路径中 |
| 主函数名 vs 文件名 | ✅ 一致 (`ThermalResponseAnalysisSystem_v20`) |
| 重名函数 | ⚠️ 备份目录有同名文件(已处理为.bak) |

---

## 问题分级清单

### P0 — 阻断性错误（必须立即修复）

#### P0-1: `escapeTimeAnalysisCallback` 横坐标使用振幅包络替代时间向量

- **文件**: `ThermalResponseAnalysisSystem_v20.m`
- **行号**: 4620
- **代码**:
```matlab
t = extra.flutter_info.escape_time.amp_envelope;
```
- **问题**: 将振幅包络数组赋值给时间向量 `t`，导致后续所有绘图横坐标错误。`amp_envelope` 是信号的滑动窗口标准差，不是时间。
- **影响**: 逃逸时间模块所有位移-时间图和包络图的横坐标完全错误。
- **修复**: 使用 `performThermalAnalysis_Enhanced` 返回的真实时间向量，或从 `params.dt` 和 `length(tip_disp)` 重建。

#### P0-2: `getAnalysisParamsSafe()` 静默切换到另一套试件参数

- **文件**: `ThermalResponseAnalysisSystem_v20.m`
- **行号**: 5026-5048
- **代码**: try-catch 块在 `getAnalysisParameters()` 出错时静默返回硬编码的 Be-Cu 参数（E=19.3GPa, t=0.0006m, ρ=7010, T0=290K 等）
- **问题**: 
  1. 备用参数与 GUI 默认参数完全不同（GUI: E=193GPa/304SS, Safe: E=19.3GPa/Be-Cu）
  2. 厚度从 0.235mm 变为 0.6mm
  3. 末端质量从 5kg 变为 0
  4. 阻尼从 0.02 变为 0.001
  5. 没有任何 warning 输出
- **影响**: 所有调用 `getAnalysisParamsSafe()` 的模块（逃逸时间、分离度量等）在参数读取失败时会静默使用完全不同的结构，产生无法解释的结果差异。
- **修复**: 参数读取失败时应 `error()` 并输出具体错误信息，不得静默切换。

#### P0-3: 5个 ValueChangedFcn 回调参数签名不匹配

- **文件**: `ThermalResponseAnalysisSystem_v20.m`
- **涉及函数**:
  | 函数 | 行号 | 定义参数 | 调用方式 |
  |------|------|---------|---------|
  | `materialDropdownChanged` | 1531 | `(~, ~)` | `@(~,~) materialDropdownChanged()` — 0个实参 |
  | `orbitDropdownChanged` | 1298 | `(~, ~)` | `@(~,~) orbitDropdownChanged()` — 0个实参 |
  | `gravityModeChanged` | 1347 | `(~, ~)` | `@(~,~) gravityModeChanged()` — 0个实参 |
  | `crossSectionChanged` | 1516 | `(~, ~)` | `@(~,~) crossSectionChanged()` — 0个实参 |
  | `flutterAngleChanged` | 1498 | `(~, ~)` | 类似模式 |
- **问题**: 函数定义需要2个参数，但通过匿名函数调用时传入0个参数。MATLAB会抛出"输入参数不足"错误。
- **修复方案A**: 将函数定义改为无参数 `function materialDropdownChanged()`
- **修复方案B** (推荐): 将 ValueChangedFcn 改为 `@materialDropdownChanged`（直接传递 src 和 event）

#### P0-4: 逃逸时间因素扫描使用同一横坐标绘制不同量纲的数据

- **文件**: `ThermalResponseAnalysisSystem_v20.m`
- **行号**: 4679-4687
- **问题**: 热流扫描（W/m²）和阻尼扫描（无量纲）绘制在同一横坐标轴上，xlabel 写为 `'Heat Flux (W/m²) / Damping μ'`。这是两个不同的参数扫描，量纲不同，不应混在一个横坐标。
- **修复**: 使用两个独立子图分别绘制热流扫描和阻尼扫描。

---

### P1 — 物理模型错误（必须修复）

#### P1-1: 三套不一致的频率算法

当前工程存在三套频率：

| 算法 | 函数 | 方法 | 默认f₁ |
|------|------|------|--------|
| Euler-Bernoulli FEM | `compute_theoretical_f1.m` | 2D梁FEM特征值 | 0.05665 Hz |
| Rayleigh近似 | `performThermalAnalysis_Enhanced.m` 内部 | 集中质量近似 | 可能不同 |
| 3D梁单元 | `assemble_stiffmass()` | 3D FEM | 可能不同 |

- **问题**: 不同模块可能使用不同频率，导致 Boley 数、DAF 不一致。
- **修复**: 建立唯一入口 `solve_structural_modes(params)`。

#### P1-2: 截面积和惯性矩公式不统一

- **当前**: `A = pi * d * thick`（薄壁近似）
- **应使用**: `A = pi/4*(D^2 - (D-2t)^2)`（精确圆环公式）
- 在 `getAnalysisParameters()` (行1404) 和 `compute_theoretical_f1()` (行31) 中使用薄壁近似，`gravity_correction_factor()` 中也使用薄壁近似
- Iy 公式也需统一: 当前 `Iy = pi * d^3 * thick / 8`，应为 `Iy = pi/64*(D^4 - (D-2t)^4)`

#### P1-3: Hub-Beam 量纲不一致

- **文件**: `compute_hub_beam_frequency.m`
- **行号**: 79
- **代码**: `flex_total = 1/k_beam_tip + flex_sada + flex_hub`
- **问题**: 
  - `1/k_beam_tip` 单位: m/N（线柔度）
  - `1/k_sada` 单位: rad/(N·m)（角柔度）
  - `L²/I_hub*0.1` 单位: 1/kg
  - 这三个量量纲不同，不能直接相加
- **修复**: 建立至少三自由度模型，组装统一 M_hb 和 K_hb 矩阵

#### P1-4: 重力修正因子 2.24 被当作通用常数

- **文件**: `gravity_correction_factor.m`
- **行号**: 64
- **代码**: `gcf.f_correction_ratio = 2.24;`
- **问题**: 2.24 来自 Fan et al. (2020) 对特定试件（长2.05m，t=0.15mm 不锈钢管）的实验值，不适用于所有结构。当用户改变几何参数时，该因子不会相应改变。
- **修复**: 建立 calibration 模式和 physics 模式。

#### P1-5: 复合材料使用经验式冒充 CLT

- **文件**: `laminate_effective_props.m`
- **行号**: 75, 83-84, 86
- **代码**:
  - `E_k(i) = mt.E * 0.1;`（90°层固定取1/10轴向）
  - `E_k(i) = mt.E * (cos_t^4 * 1.0 + sin_t^4 * 0.1);`（偏轴 cos⁴ 经验式）
  - `a_k(i) = mt.alpha * (cos_t^2 + 0.3*sin_t^2);`（CTE 任意0.3因子）
- **问题**: 这些是经验近似，不是经典层合板理论(CLT)。CLT应使用 Q、Qbar、ABD 矩阵。
- **修复**: 实现真正的 CLT 或明确标注为"等效各向同性近似"。

#### P1-6: 阻尼模型不明确

- 当前: `mu = dampingEdit.Value`（GUI标为"μ"）
- `performThermalAnalysis_Enhanced.m` 中将 μ 直接用于阻尼矩阵
- 不清楚是模态阻尼比 ζ、质量比例阻尼 aM 还是刚度比例阻尼 aK
- **修复**: 明确阻尼类型，实现 Rayleigh 阻尼 C = aM*M + aK*K

---

### P2 — 数值和实现问题（应当修复）

#### P2-1: 自适应时间步长未真正集成到求解器

- `use_adaptive_dt` 参数在 GUI 中存在但 `performThermalAnalysis_Enhanced.m` 中未使用
- 当前性能分析使用每步1ms的假设估算，不是实际测量

#### P2-2: 热求解器使用显式方法 (theta=0)

- 辐射 T⁴ 项未进行 Newton 迭代
- 负温度被裁剪为 1K 而不报告
- 无热能平衡残差输出

#### P2-3: 热流历史变量不明确

- `extra.flutter_info.escape_time.amp_envelope` 的命名暗示它属于颤振分析，但被逃逸时间模块使用
- heat_flux_info 未明确是 solar、incident_total 还是 absorbed_total

#### P2-4: 开口截面切换只改变文字

- 切换开口截面仅改变判据显示文字，未实现真正的开口薄壁弯扭耦合模型

#### P2-5: 分离度量数据耦合

- `compute_separation_metrics` 需要 `tip_disp` 和 `quasi_static` 作为输入，但 GUI 中未提供这些数据的来源
- 该模块是纯后处理，依赖上游时域仿真

#### P2-6: NaN 显示为 0

- 逃逸时间汇总表中，未检测到逃逸时 `t_esc=NaN` 在表格中可能显示为0，误导用户

#### P2-7: 灵敏度分析为局部 OAT 但命名不明确

- 当前是 OAT（One-At-a-Time）局部灵敏度（±30%）
- 无 Sobol、Morris 等全局方法
- alpha 和 damping 对 Boley 的灵敏度为0（因为它们不影响 Boley 数定义），但代码中仍显示这些参数

#### P2-8: 辐射分量被当作恒定值

- `orbit_presets.m` 中的 earth_ir=165.2 和 albedo_flux=280.7 W/m² 是 LEO 特定值
- 代码注释中提到"Jiang et al. 2025"但这些值不随轨道位置变化

#### P2-9: 指数热流模式在 rise_time 末端可能跳变

- `heatFluxModel.m` 中指数模式 `q(t) = qMax*(1-exp(-(t-t0)/tauC))` 在 t≥t0+tauR 时直接切换到 qMax
- 如果 tauC 选择使得 (1-exp(-tauR/tauC)) ≠ 1.0，会有跳变

---

## 函数调用关系问题

| 调用者 | 被调用者 | 问题 |
|--------|---------|------|
| `escapeTimeAnalysisCallback` | `getAnalysisParamsSafe()` | 静默备用参数 |
| `separationMetricsCallback` | `getAnalysisParamsSafe()` | 同上 |
| `compute_effective_boley_analytical` | `material_database` | 温度相关属性使用 T_eval=max(T0,100) |
| `compute_hub_beam_frequency` | 使用独立 f1 计算 | 与主 FEM 不一致 |
| 多个回调 | `compute_theoretical_f1` | 每个回调独立调用，可能使用不同 params |

---

## Catch 块审计

发现的5个 catch 块:
1. `catch params.vsun = [-1; 0; sqrt(3)];` — 太阳方向解析失败，静默使用默认值
2. `catch params.gravity_direction = [0; -1; 0];` — 重力方向解析失败，静默使用默认值
3. `catch end` (2处) — 空 catch，完全吞掉错误
4. `catch angleSweepInfo.Text = '...';` — 更新UI失败静默

所有 catch 块都不输出 warning，用户无法知道参数解析是否失败。

---

## 全局修复优先级

1. **P0-1**: 修复逃逸时间 x 轴 bug
2. **P0-2**: 删除 getAnalysisParamsSafe 静默切换
3. **P0-3**: 统一回调函数参数签名
4. **P0-4**: 拆分逃逸时间因素扫描图
5. **P1-1**: 建立统一频率入口
6. **P1-2**: 统一截面公式
7. **P1-3**: 修复 Hub-Beam 量纲
8. **P1-4**: 重构重力模块
9. **P1-5**: 重构复合材料模块
10. **P1-6**: 重构阻尼

---

**审计完成时间**: 2026-07-11
**下一步**: 开始 P0 修复（第二步）

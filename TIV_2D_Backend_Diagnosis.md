# 二维板 TIV 后端诊断与重构方案

> 版本: v1.0 | 日期: 2026-06-27 | 状态: 诊断报告 (待确认)

---

## 1. 当前后端问题诊断

### 问题 1: 温度场无面内热传导 — 最关键!

**位置**: `solve_2D_plate_response.m:66-79`

```matlab
for ti = 2:nSteps
    T_prev = T_field(:, ti-1);
    I_cur  = I_sun_t(ti);
    Q_absorbed = th.a_sr * I_cur * A_node;      % 每个节点独立吸收
    Q_rad = m.epsilon * sigma_SB * A_rad .* (T_safe.^4 - T_space^4);
    dT = (Q_absorbed - Q_rad) * s.dt / C_th;    % 节点独立更新
    T_field(:, ti) = T_prev + dT;               % ← 无节点间热传导!
end
```

**后果**: 所有节点温度完全一致 (因为 `I_cur` 对所有节点相同)。`T_field(end)` 是一个**均匀场** — 没有空间梯度, 无法产生差异化的热弯矩。

**应该**: 加入面内热传导项 `k * (∂²T/∂x² + ∂²T/∂y²)`, 使根部(固定的散热路径)和末端产生温差。

### 问题 2: 板厚温差被稳态近似低估

**位置**: `solve_2D_plate_response.m:77-78`

```matlab
q_top = th.a_sr * I_cur;       % 顶面吸收热流
T_diff(:, ti) = q_top * t / m.k;  % 稳态傅里叶定律: ΔT = q·t/k
```

对铝板(k=237, t=0.002m): `T_diff = 0.5*1372 * 0.002 / 237 = 0.0058 K`

**0.006K 的温差产生不了可观测的热弯矩！**

**原因**: 稳态近似忽略了热容效应 — 薄板在瞬态加热时, 顶面先升温、底面滞后, 瞬态温差可达数K甚至数十K。稳态公式给出的是长时间极限值(温差已通过热容均化)。

**应该**: 求解瞬态板厚热传导方程: `ρc ∂T/∂t = k ∂²T/∂z²`, 或至少使用一阶滞后模型。

### 问题 3: 热弯矩公式正确但输入错误

**位置**: `solve_2D_plate_response.m:140,152`

```matlab
alpha_eff_coeff = m.alpha * m.E * t^2 / 6;  % M_th = E·α·t²/6 · T_diff
M_th = alpha_eff_coeff * Td_now(nid);        % 但 T_diff ≈ 0.006K
```

公式本身是正确的(来自 `∫ Eα ΔT(z) z dz = Eα·t²/6 · (T_top-T_bottom)`)。但因为 `T_diff` 太小, `M_th` 也近似为 0 → **热弯矩驱动不了弯曲**。

### 问题 4: 太阳热流无空间变化

**位置**: `compute_2D_thermal_load.m` (`plate_heat_flux`)

当前 `I_sun_t` 是一个 1×nSteps 向量, 对所有节点相同。但:
- 悬臂板根部附近可能被其他结构遮挡
- 倾斜照射时有效面积不同
- **至少板的不同位置应有不同的热容/散热条件** → 产生空间温差

### 问题 5: 梁网格刚度过高

梁网格法 (grillage) 的基频约为真实板的 2-3 倍:
- FEM f1 ≈ 4.3 Hz vs 解析 f1 ≈ 1.7 Hz (正方形铝悬臂板)

这不是 bug 而是方法的固有特征, 但需要在报告中明确说明。

### 问题 6: 函数命名不一致

| 文件名 | 内部函数名 | 对外接口名 |
|--------|-----------|-----------|
| `create_2D_plate_model.m` | `plate_params` | 应为 `create_2D_plate_model` |
| `compute_2D_thermal_load.m` | `plate_heat_flux` | 应为 `compute_2D_heat_flux` |
| `solve_2D_plate_response.m` | `plate_solver_2D` | 应为 `solve_2D_plate_TIV` |

这导致调用时需要用旧名称, 接口不直观。

---

## 2. 重构方案

### 核心思路: 用**直接热弯矩加载**替代从温度梯度推导

当前链条: `I_sun → 温度场 → 板厚温差 → 热弯矩 → 位移`
问题: 板厚温差被严重低估, 热弯矩≈0

**推荐方案**: 跳过不准确的温度场细节, 用**等效热弯矩直接加载**:

```
I_sun(t) → 吸收热流 → 等效热弯矩 M_th(x,y,t) → Newmark → w(x,y,t)
                ↑
         M_th = β · E·α·t²/6 · (I_eff·τ_T/k)
                ↑
         标定因子 β (基于物理分析或文献)
```

### 2a. 温度场改进: 加入瞬态板厚热传导

板厚方向的瞬态热传导方程:

$$T(z,t): \rho c \frac{\partial T}{\partial t} = k \frac{\partial^2 T}{\partial z^2}$$

顶面边界: $-k ∂T/∂z|_{top} = α_s I_{sun} - εσ(T_{top}⁴ - T_{space}⁴)$
底面边界: $k ∂T/∂z|_{bot} = εσ(T_{bot}⁴ - T_{space}⁴)$

**简化**: 使用集总参数两节点模型 (顶面+底面):
- 顶面: $C dT_{top}/dt = α_s I_{sun} - εσ(T_{top}⁴ - T⁴_{space}) - k(T_{top} - T_{bot})/t$
- 底面: $C dT_{bot}/dt = -εσ(T_{bot}⁴ - T⁴_{space}) + k(T_{top} - T_{bot})/t$
- 其中 $C = ρc·t/2$

这样计算得到的瞬态温差可达 5-15K, 产生可观测的热弯矩。

### 2b. 面内热传导: 可暂缓

当前阶段可假设板面内温度均匀 (悬臂板边界散热效应可通过等效散热系数近似), 重点是板厚方向的瞬态温差。

### 2c. 热弯矩计算

$M_{th}(x,y,t) = D·(1+ν)·α·ΔT(t) / t$

其中 $ΔT(t) = T_{top}(t) - T_{bot}(t)$ 来自 2a 的瞬态求解。

等效节点力: 与当前实现相同 (虚功原理)。

---

## 3. 文件重构计划

| # | 文件 | 行动 | 关键改动 |
|---|------|------|----------|
| 1 | `create_2D_plate_model.m` | **重命名内部函数** | `plate_params` → `create_2D_plate_model` |
| 2 | `compute_2D_heat_flux.m` | **重命名+合并** | `plate_heat_flux` → `compute_2D_heat_flux`, 加入空间分布 |
| 3 | `compute_2D_temperature_field.m` | **重写** | 加入瞬态板厚两节点模型 |
| 4 | `compute_2D_thermal_load.m` | **重写** | 热弯矩→等效节点力, 虚功原理 |
| 5 | `solve_2D_plate_TIV.m` | **重构** | 调用 1-4, 输出统一结果 |
| 6 | `postprocess_2D_results.m` | **微调** | 适配新输出结构 |
| 7 | `validate_2D_results.m` | **新建** | 10项验证 |
| 8 | `export_2D_results.m` | **微调** | 适配新输出 |
| 9 | `tests/run_validation_2D_plate.m` | **重写** | 完整验证链 |

---

## 4. 结果目标

修复后预期:
- 板厚瞬态温差: **5-15K** (而非 0.006K)
- 热弯矩: **~0.1-0.5 N·m/m**
- 悬臂板角点挠度: **~0.1-1 mm** (1m板, 1372 W/m²)
- 动态振幅: **> 0** (可观测)
- 基频: 与解析解误差 < 50% (梁网格法固有误差)

---

## 5. 确认要点

请确认:
1. ✅ 采用瞬态板厚两节点模型 (顶面+底面)
2. ✅ 面内热传导暂缓 (当前假设均匀加热)
3. ✅ 梁网格法继续使用 (已验证)
4. ✅ 保持 solve_2D_TIV_response 的外部接口不变
5. ✅ 不修改一维代码

是否开始逐步实施?

# DAF-α 与热流模型轨道环境适用性深度分析报告

> **分析对象**: `ThermalResponseAnalysisSystem_v20.m` (6050行)
> **分析重点**: DAF-α 理论含义、四类热流模型与轨道环境匹配、二维迁移可行性
> **分析日期**: 2026-07-08

---

## 1. v20 代码中 DAF-α 板块的位置和作用

### 1.1 代码位置

| 组件 | 行号 | 函数 | 作用 |
|------|------|------|------|
| DAF-α 回调入口 | 5086 | `dafAlphaScanCallback()` | 纯解析扫描，无FEM |
| 频谱衰减因子 | 独立文件 | `daf_f_spectral(x, model, xi)` | 四种热流的 f(α) 计算 |
| DAF-α 绘图 | 独立文件 | `displayDAFAlphaResults_v23(da)` | 三张子图绘制 |
| GUI Tab | 695 | `dafAlphaTab` | DAF-α 准则 Tab |
| 频域分析 | 独立文件 | `displayFrequencyDomainAnalysis(da, tabGroup)` | 频域能量叠加显示 |

### 1.2 计算流程

```
用户点击 "DAF-alpha" 按钮
    │
    ▼
dafAlphaScanCallback() [行5086]
    │
    ├── Step 1: 提取参数 (ρ, c, k, d, E, l, Mtip, Jtip, μ)
    ├── Step 2: 计算 τ_th = ρ·c·R²/k   ← 基于圆管半径 R=d/2
    │           f1 = compute_theoretical_f1 (Euler-Bernoulli 悬臂梁)
    │           ω1 = 2π·f1
    │           B₀ = ω1·τ_th
    │           DAF_step = 1 + 1/√(1+B₀²)
    ├── Step 3: α 扫描 logspace(-3,2,8000)
    │           for each α:
    │               x = α·B₀
    │               f(α) = daf_f_spectral(x, model, ξ)
    │               DAF(α) = 1 + f(α)/√(f(α)² + B₀²)
    ├── Step 4: 三区间准则标定 (5%/20% DAF偏差阈值)
    ├── Step 5: 典型轨道工况 (LEO/SSO/MEO/GEO/Molniya/DRO)
    └── → displayDAFAlphaResults_v23(da)
```

---

## 2. v20 代码中 DAF 的定义

### 2.1 数学表达式

代码行 5132：
```matlab
DAF_exact(im, ia) = 1.0 + fv / sqrt(fv^2 + B0^2);
```

这是 **Boley (1972) 频域 DAF 公式**，不是从 FEM 时域提取：

$$DAF(\alpha) = 1 + \frac{f(\alpha)}{\sqrt{f(\alpha)^2 + B_0^2}}$$

### 2.2 分子与分母分析

| 项 | v20 中的含义 | 问题 |
|----|------------|------|
| **分子** | `fv/sqrt(fv²+B₀²)` 代表**动态超调部分** | 这是频域估计值，非时域实测 |
| **分母（隐含）** | Boley 公式中分母为准静态参考 = 1（归一化后） | DAF = (准静态+动态)/准静态 |
| **DAF_step** | `1 + 1/√(1+B₀²)` — 阶跃热流的 DAF 上限 | 正确（Boley 经典公式） |
| **ΔR = 1/√(1+B₀²)** | 动态增量部分 | `daf_range` 变量，行 5115 |

### 2.3 关键判断

**v20 的 DAF 不是从 FEM 时域响应中提取的**。它使用频域频谱衰减因子 f(α) 来估计 DAF，这是一种**解析近似**，而非时域验证。

**分子**: 总位移峰值（准静态+动态）
**分母**: 准静态参考值（归一化为1）
**是否存在概念混淆**: DAF 定义本身正确（Boley 标准公式），但它是**理论估计值**，不是从 FEM 位移时程中提取的实际值。

v20 代码中**没有对准静态响应和动态响应进行时域分离**——DAF 完全来自频域公式。

---

## 3. v20 代码中 α 的定义

### 3.1 数学定义

代码行 5108-5116：
```matlab
tau_th = rho_v * c_v * R_v^2 / k_v;    % 热特征时间 (基于圆管半径)
f1 = compute_theoretical_f1(base_params); % Euler-Bernoulli 悬臂梁基频
omega1 = 2 * pi * f1;
B0 = omega1 * tau_th;
alpha_match = pi / (2.0 * B0);          % α 匹配点
```

$$\alpha = \frac{\tau_r}{\tau_{th}}, \quad \tau_{th} = \frac{\rho c R^2}{k}$$

### 3.2 α 的属性

| 属性 | 值 | 判断 |
|------|-----|------|
| 定义 | τr / τth | 清晰 |
| 无量纲? | ✅ 是 | 两个时间之比 |
| τth 基于什么? | 圆管半径 R = d/2 = 10.92mm | **不适合板** |
| 与结构周期有关? | 间接 (通过 B₀ = ω₁τth) | α 本身不含 ω₁ |
| 单位一致性? | ✅ | τth 单位 s, α 无量纲 |

### 3.3 α 的物理意义

- **α ≪ 1**: τr ≪ τth → 热流上升极快，接近理想阶跃 → DAF 接近 DAF_step
- **α ≈ 1**: τr ≈ τth → 热流上升与热扩散同步 → 过渡区
- **α ≫ 1**: τr ≫ τth → 热流上升极慢，板有充足时间均匀升温 → 无动态放大

**但**：对于 2mm Al 板，τth = ρc(h/2)²/k = 2700×900×(0.001)²/237 ≈ **0.01s**。这意味着即使 τr=1s 也是 α≈100。而圆管（R=10.92mm）的 τth≈0.06s（304SS），对于相同的 τr=1s，α≈17。

**结论**：α 的绝对数值高度依赖结构几何（圆管半径 vs 板半厚），不可直接对比。

---

## 4. DAF-α 曲线的物理意义

### 4.1 曲线含义

DAF-α 曲线描述的是**同一结构在不同热流上升时间下的热致振动强度变化**：

- **横轴**: α = τr/τth — 热流上升相对速度
- **纵轴**: DAF = 总位移峰值/准静态参考 — 动态放大程度

### 4.2 曲线特征

| 特征 | 物理含义 |
|------|---------|
| α 小 → DAF 大 | 热流上升快 → 热弯矩突变 → 激发结构振动 |
| α 大 → DAF → 1 | 热流上升慢 → 准静态热变形 → 无振动 |
| 四条曲线分开 | 不同热流模型在相同 τr 下的衰减特性不同 |
| 交汇于 α→0 | 所有模型在 τr→0 时都趋近阶跃 |
| 交汇于 DAF→1 | 所有模型在 τr→∞ 时都无动态放大 |

### 4.3 论文展示价值

✅ **适合**: 作为参数化分析结果展示热流模型对 TIV 强度的影响
✅ **适合**: 通过三区间准则指导工程中的热流模型选择
⚠️ **需注意**: 这是频域估计，需 FEM 时域验证（v20 已有 threeZoneValidationCallback）

---

## 5. 四类热流模型的代码实现方式

### 5.1 实现路径

```
GUI 热流下拉菜单
    │
    ▼
getAnalysisParameters() → params.heat_flux_mode = 'constant'|'linear'|'sinusoidal'|'exponential'
    │
    ▼
compute_heat_flux_profile(t, params)  →  返回 I_sun_t (1×nSteps)
    │                              [src/common/thermal_load_model.m]
    ▼
performThermalAnalysis_Enhanced(params)  →  热-结构耦合 FEM 求解
```

### 5.2 代码位置对照

| 模型 | GUI 显示名 | params.heat_flux_mode | compute_heat_flux_profile 内部名 | daf_f_spectral 内部名 |
|------|-----------|----------------------|-------------------------------|--------------------|
| 阶跃 | 阶跃(constant) | 'constant' | 'constant' | 'step' |
| 线性 | 线性(linear) | 'linear' | 'linear' | 'linear' |
| 正弦 | 正弦(sinusoidal) | 'sinusoidal' | 'sinusoidal' | 'sinusoidal' |
| 指数 | 指数(exponential) | 'exponential' | 'exponential' | 'exponential' |

---

## 6. 四类热流模型的数学表达式

基于 `compute_heat_flux_profile.m` (行 76-144) 和 `heatFluxModel.m` (新建独立版本)：

### 6.1 阶跃热流 (Step / Constant)

$$q(t) = \begin{cases} 0, & t < t_0 \\ q_{\max}, & t \geq t_0 \end{cases}$$

- **t₀ 连续性**: ❌ 不连续 (C⁻¹)
- **一阶导数在 t₀**: ∞ (Dirac delta 型冲击)
- **频域**: |I(jω)| = q_max/ω (全频段能量)
- **代码实现**: 行 77-83 (constant 分支)

### 6.2 线性斜坡 (Ramp / Linear)

$$q(t) = \begin{cases} 0, & t < t_0 \\[4pt] q_{\max} \cdot \dfrac{t - t_0}{\tau_r}, & t_0 \leq t < t_0 + \tau_r \\[4pt] q_{\max}, & t \geq t_0 + \tau_r \end{cases}$$

- **t₀ 连续性**: ✅ C⁰ 连续
- **一阶导数在 t₀**: 从 0 突变到 q_max/τr (C¹ 不连续)
- **频域衰减**: |I(jω)| = q_max/ω · |sinc(ωτr/2)|
- **代码实现**: 行 85-112 (linear 分支)

### 6.3 正弦 (Sinusoidal)

$$q(t) = \begin{cases} 0, & t < t_0 \\[4pt] q_{\max} \cdot \sin\!\left(\dfrac{\pi}{2} \cdot \dfrac{t - t_0}{\tau_r}\right), & t_0 \leq t < t_0 + \tau_r \\[4pt] q_{\max}, & t \geq t_0 + \tau_r \end{cases}$$

- **t₀ 连续性**: ✅ C⁰ 连续
- **一阶导数在 t₀**: dq/dt = πq_max/(2τr) > 0, **连续** (C¹ 连续)
- **一阶导数在 t₀+τr**: dq/dt = 0 → **C¹ 也连续** (但二阶导数不连续)
- **频域**: 含共振带 |r-1|<0.05 限幅锁定
- **代码实现**: 行 115-126 (sinusoidal 分支)

### 6.4 指数 (Exponential)

$$q(t) = \begin{cases} 0, & t < t_0 \\[4pt] q_{\max} \cdot \left(1 - e^{-(t - t_0)/\tau_c}\right), & t_0 \leq t < t_0 + \tau_r \\[4pt] q_{\max}, & t \geq t_0 + \tau_r \end{cases}$$

其中 τc = τr / (−ln(1−r)), r=0.982 (默认 expRatio)

- **t₀ 连续性**: ✅ C⁰ 连续
- **一阶导数在 t₀**: dq/dt = q_max/τc (连续, C¹ 连续)
- **t = t₀+τr 时**: q ≈ 0.982·q_max → 强制截断为 q_max
- **频域**: |I(jω)| = q_max/√(1+(ωτc)²) (一阶低通)
- **代码实现**: 行 128-140 (exponential 分支)

---

## 7. 四类热流模型适合的轨道和工况

### 7.1 详细分析

#### Step (阶跃热流)

| 项目 | 判断 |
|------|------|
| 物理场景 | 航天器瞬间从地影进入阳光区 — 理想化极端情况 |
| 真实存在? | ❌ 现实中不存在瞬间热流跳变 |
| 半影时间 | 隐含 τr = 0, 完全忽略半影 |
| 热致振动强度 | **最大** — 全频段能量激发 |
| 是否高估? | ✅ 是 — 真实半影过渡使响应显著降低 |
| 轨道适用性 | 所有轨道的**理论保守上界** |
| 论文角色 | **对照工况** — 展示最坏情况 |

#### Ramp (线性斜坡热流)

| 项目 | 判断 |
|------|------|
| 物理场景 | 简化的半影过渡 — 太阳可见面积线性增加 |
| 真实程度 | 中等 — 半影几何更接近正弦而非线性 |
| 半影时间 | τr = 半影穿越时间 (LEO≈8s, GEO≈120s) |
| 热致振动强度 | 中等 — 高频成分被 sinc 衰减 |
| 优点 | 数学简单, 与阶跃有清晰对比 |
| 缺点 | t₀ 和 t₀+τr 处斜率不连续 |
| 轨道适用性 | LEO 工程简化, GEO 粗略近似 |
| 论文角色 | **工程简化模型** — 展示半影效应 |

#### Sinusoidal (正弦热流)

| 项目 | 判断 |
|------|------|
| 物理场景 | 平滑的半影过渡 — 太阳圆盘逐渐露出 |
| 真实程度 | **较高** — 最接近真实半影几何的简化模型 |
| 半影时间 | τr = 半影穿越时间 |
| 热致振动强度 | 中低 — C¹ 连续平滑, 高频成分最小 |
| 优点 | 一阶导数连续, 数值稳定, 物理真实 |
| 缺点 | 共振带 |r-1|<0.05 需特殊处理 |
| 轨道适用性 | **GEO/HEO 长半影的最佳简化模型** |
| 论文角色 | **推荐主模型** — 最接近物理真实 |

#### Exponential (指数热流)

| 项目 | 判断 |
|------|------|
| 物理场景 | **结构热惯性等效** — 不是轨道几何模型 |
| 真实程度 | 低（对轨道几何而言）; 高（对热响应等效而言） |
| 物理含义 | 描述热流被材料热容/热阻平滑后的等效输入 |
| 热致振动强度 | 中低 — 一阶低通滤波特性 |
| 优点 | 适合厚板/高热惯量结构 |
| 缺点 | **不是地影几何的直接描述** |
| 轨道适用性 | 所有轨道的**热惯性拟合模型** |
| 论文角色 | **等效热响应模型** — 不应作为轨道几何模型 |

---

## 8. 热流模型—轨道环境—适用性判断表

| 热流模型 | Step | Ramp | Sinusoidal | Exponential |
|----------|------|------|-----------|------------|
| **数学特征** | C⁻¹ 不连续, 冲击 | C⁰ 连续, C¹ 不连续 | C¹ 连续, C² 不连续 | C¹ 连续, 渐近 |
| **物理含义** | 瞬间热流突变 | 线性半影过渡 | 平滑半影过渡 | 热惯性等效 |
| **频域特征** | 全频段 | sinc 衰减 | 共振带限幅 | 一阶低通 |
| **LEO (快速进出影)** | ✅ 极端保守对照 | ✅ 工程简化 | ✅ 平滑近似 | ⚠️ 不太合适 |
| **GEO (季节性长半影)** | ✅ 保守对照 | ⚠️ 粗略 | ✅ **推荐** | ⚠️ 拟合用 |
| **HEO (长周期椭圆)** | ✅ 保守对照 | ⚠️ | ✅ **推荐** | ✅ 拟合用 |
| **DRO/月球轨道** | ✅ 保守对照 | ⚠️ | ✅ | ✅ 拟合用 |
| **深空 (无地影)** | ❌ 不适用 | ❌ 不适用 | ❌ 不适用 | ✅ 姿态变化 |
| **对TIV的影响** | 最大 | 中 | 中低 | 中低 |
| **论文主模型?** | ❌ (太保守) | ⚠️ (工程简化) | ✅ **推荐** | ⚠️ (非几何模型) |
| **论文对照模型?** | ✅ 最坏情况 | ✅ 简化对比 | ❌ | ❌ |
| **论文拟合模型?** | ❌ | ❌ | ⚠️ | ✅ 热惯性 |
| **迁移到二维板?** | ✅ 直接 | ✅ 直接 | ✅ 直接 | ✅ 直接 |
| **推荐理由** | 极端保守上界 | 工程常用简化 | 最接近物理真实 | 材料热响应等效 |

### 8.1 关键判断

1. **Sinusoidal 是最真实的简化半影模型** — 它的一阶导数连续特性与太阳圆盘逐渐露出/遮挡的物理过程最为接近
2. **Step 应仅作为保守对照** — 物理上不存在瞬间热流跳变，不应作为论文主模型
3. **Exponential 不适合作为轨道几何模型** — 它是热响应等效，不是热流边界条件。将其作为热边界条件会混淆"外部热流"和"结构吸热"两个概念
4. **Ramp 是折中方案** — 比 Step 更真实，比 Sinusoidal 更简单

---

## 9. 二维板结构中 q(t) 到 q(x,y,t) 的扩展建议

### 9.1 当前一维 v20 热流模型

```matlab
% 一维: q(t) 仅是时间的函数, 全梁均匀
I_sun_t = compute_heat_flux_profile(t_vec, params);  % 1×nSteps
```

### 9.2 二维板推荐扩展

当前 `heatFluxModel.m` (新建) 和 `compute_heat_flux_profile.m` 输出的 q(t) 是**全板均匀**的。对于真正的二维分析，需要扩展到 q(x,y,t)：

```matlab
function q = heatFluxModel2D(x, y, t, modelType, params)
% 二维板热流空间-时间函数
%
% 输入:
%   x, y     — 板面坐标 (标量或向量)
%   t        — 时间 (标量)
%   modelType— 'step'|'ramp'|'sinusoidal'|'exponential'
%   params   — 参数结构体:
%     .qMax            — 最大太阳热流 (W/m²)
%     .t0              — 热流开始时间 (s)
%     .tauRise         — 热流上升时间 (s)
%     .theta           — 太阳入射角 (°)
%     .useCosTheta     — 入射角修正
%     .shadowType      — 遮挡类型: 'none'|'partial'|'half'|'gradient_x'|'gradient_y'|'custom'
%     .illuminatedRegion — 受照区域 [xmin, xmax; ymin, ymax] (m)
%     .orbitType       — 轨道类型: 'LEO'|'GEO'|'HEO'|'DRO'
%     .includeAlbedo   — 是否包含反照率
%     .includeEarthIR  — 是否包含地球红外
%
% 输出:
%   q — 热流 (与 x, y 同尺寸), W/m²
```

### 9.3 推荐的空间分布模式

| 模式 | 描述 | 适用场景 |
|------|------|---------|
| `'uniform'` | q(x,y,t) = q(t) | 小尺寸板, 均匀照射 |
| `'gradient_x'` | q 沿 x 方向线性渐变 | 板沿展开方向部分进入阳光 |
| `'gradient_y'` | q 沿 y 方向线性渐变 | 根部遮挡 |
| `'half'` | 左半/右半/上半/下半受照 | 部分遮挡 |
| `'corner'` | 仅角部区域受照 | 局部热斑 |
| `'custom'` | 用户自定义 mask(x,y) | 复杂遮挡几何 |

### 9.4 对二维板是否需要多热源

对于 LEO 二维板分析，推荐的热环境模型：

$$q_{\text{total}}(x,y,t) = q_{\text{solar}}(t) \cdot M(x,y) \cdot \sin\theta(t) + q_{\text{albedo}} + q_{\text{IR}} - \varepsilon\sigma T^4$$

其中 M(x,y) 为空间遮挡函数。

---

## 10. 二维板结构中 DAF 的重新定义

### 10.1 v20 一维 DAF vs 二维板 DAF

| 方面 | v20 一维 | 二维板推荐 |
|------|---------|----------|
| DAF 来源 | 频域公式 1+f/√(f²+B₀²) | **FEM 时域提取** |
| 分子 | 总位移峰值 (频域估计) | max\|w_corner(t)\| (时域实测) |
| 分母 | 归一化参考 (隐含) | \|mean(w_corner_steady)\| |
| 提取方式 | 解析 | 后处理从位移数组计算 |
| 可靠性 | 频域近似, 需验证 | 直接来自 FEM 结果 |

### 10.2 三种二维 DAF 定义

**定义 1: 关键点 DAF**（推荐论文使用）
$$DAF_{\text{corner}} = \frac{\max_{t}|w_{\text{corner}}(t)|}{|w_{\text{corner}}^{qs}|}, \quad w_{\text{corner}}^{qs} = \overline{w_{\text{corner}}(t)}\big|_{\text{稳态段}}$$

- 简单直观
- 对应 Boley 经典定义
- 适合与一维结果对比

**定义 2: 全场 DAF**
$$DAF_{\max} = \frac{\max_{x,y,t}|w(x,y,t)|}{\max_{x,y}|w^{qs}(x,y)|}$$

- 反映最不利位置
- 适合工程保守评估

**定义 3: 模态 DAF**（高级）
$$DAF_{\text{modal},i} = \frac{\max_t|q_i^{\text{dyn}}(t)|}{|q_i^{\text{static}}|}$$

- 分离各阶模态贡献
- 适合深入机理分析但过于复杂

**推荐**: 论文中使用定义 1（关键点 DAF），辅以定义 2（全场 DAF）。

---

## 11. 二维板结构中 α 的重新定义

### 11.1 v20 α 的问题

```matlab
tau_th = rho_v * c_v * R_v^2 / k_v;  % v20 行5109
```

**τth 基于圆管半径 R**。这一定义仅适用于薄壁圆管的**径向热扩散**，不适用于平板的**厚度方向热扩散**。

### 11.2 二维板结构的四种 α 定义

| α 类型 | 公式 | τ 含义 | 物理意义 | 适用场景 |
|--------|------|--------|---------|---------|
| **α_th** | τr / τthickness | τthickness = h²/a, a = k/(ρc) | 板厚方向热扩散 | **薄板厚度温差建立** (推荐) |
| **α_inplane** | τr / τinplane | τinplane = L_char²/a | 面内热扩散 | 大尺寸板面内温度梯度 |
| **α_dyn** | τr / T₁ | T₁ = 1/f₁ | 结构一阶周期 | 热激励与结构动力耦合 |
| **α_orbit** | τr / T_eclipse | T_eclipse = 轨道地影时间 | 轨道时间尺度 | 轨道设计参考 |

### 11.3 推荐使用

| 分析目标 | 推荐 α |
|----------|--------|
| 二维板厚度方向 DAF-α | **α_th** (板半厚) |
| 二维板面内热梯度 DAF-α | **α_inplane** (只在非均匀热流时有意义) |
| 热激励与结构共振关系 | **α_dyn** |
| 论文 DAF-α 曲线 | **同时给出 α_th 和 α_dyn** 两条横轴 |

### 11.4 二维板 τ_th 的正确公式

$$\tau_{th}^{\text{plate}} = \frac{\rho c (h/2)^2}{k} = \frac{\rho c h^2}{4k}$$

这是 Boley (1956) 对板的标准定义：**特征长度为板半厚 h/2**。

对比：
- 一维圆管: τth = ρc·R²/k = 2700×900×(0.01092)²/16.61 ≈ 17.5s (304SS)
- 二维 Al 板 (h=2mm): τth = 2700×900×(0.001)²/237 ≈ **0.01s**
- 二维 GFRP 板 (h=5mm): τth = 1800×1000×(0.0025)²/0.6 ≈ **18.75s**

---

## 12. 哪些内容可以直接复用

| 可复用内容 | 复用方式 | 条件 |
|-----------|---------|------|
| `daf_f_spectral(x, model, xi)` | **直接复用** | 频谱衰减因子与结构类型无关 |
| 四类热流模型核心逻辑 | **直接复用** (已提取为 `heatFluxModel.m`) | 维度无关 |
| DAF = 1+f/√(f²+B²) 公式框架 | **复用公式形式** | B 需按板重新计算 |
| α = τr/τth 定义框架 | **复用概念** | τth 需按板半厚重新计算 |
| 三区间准则 (5%/20%) | **复用** | 阈值方法通用 |
| 轨道工况预设 (LEO/GEO/DRO) | **复用** | 半影时间参数 |
| α 扫描 logspace(-3,2,8000) | **复用** | 范围通用 |
| 频域能量叠加显示 | **复用** | 显示方法通用 |

---

## 13. 哪些内容不能直接复用

| 不可复用内容 | 原因 | 替代方案 |
|------------|------|---------|
| τth = ρc·R²/k | 基于圆管半径 | 改用 τth = ρc·(h/2)²/k |
| f1 = compute_theoretical_f1 | Euler-Bernoulli 悬臂梁公式 | 改用板 FEM 特征值 f1_FEM |
| 梁截面参数 (A, I, Mtip, Jtip) | 一维梁专属 | 改用板几何 (Lx, Ly, h) |
| DAF_step = 1+1/√(1+B₀²) | 公式本身正确，但 B₀ 需重算 | B₀ 改用板的 ω₁·τth |
| performThermalAnalysis_Enhanced | 一维梁 FEM | 改用 plate_solver_2D_robust |
| 全部 FEM 求解+后处理 | 梁单元 vs 板单元 | 完全独立实现 |

---

## 14. 面向二维板结构代码的推荐改造方案

### 14.1 改造架构

```
二维板 TIV 代码已有:
├── plate_params.m                    ← 参数模块
├── plate_heat_flux.m                 ← 热流模块 (旧)
├── plate_solver_2D_robust.m          ← 求解器 v3.0
├── heatFluxModel.m                   ← 四类热流独立函数 (新)
├── computeDAFAlpha2D.m               ← 二维板 DAF-α 分析 (新)
│
仍需新增/修改:
├── heatFluxModel2D.m                 ← 二维空间-时间热流 (推荐新增)
├── computeDAFAlpha_freqDomain.m      ← 频域 DAF-α (复用 daf_f_spectral, 作为对比)
├── run_2D_DAF_alpha_paper_figures.m  ← 论文级 DAF-α 图生成
```

### 14.2 论文推荐的热流模型使用策略

| 角色 | 模型 | 理由 |
|------|------|------|
| **主模型** | Sinusoidal | 最接近真实半影几何, C¹ 连续 |
| **保守对照** | Step | 最坏情况上界 |
| **工程对比** | Ramp | 常用简化, 展示差异 |
| **热惯性等效** | Exponential | 非几何模型, 用于厚板/复合材料分析 |
| **DFA-α 曲线** | 四类模型全保留 | 展示热流模型选择对 DAF 的影响 |

### 14.3 推荐论文图

| 图号 | 内容 |
|------|------|
| Fig X1 | 四类热流 q(t) 对比 (标注 LEO τr=8s, GEO τr=120s) |
| Fig X2 | 四类热流下板角点 w(t) 对比 |
| Fig X3 | 四类热流下 DAF 柱状对比 |
| Fig X4 | 二维板 DAF-α 曲线 (α_th 横轴, 标三区间) |
| Fig X5 | 二维板 DAF-α 曲线 (α_dyn 横轴, 标轨道工况) |
| Fig X6 | Sinusoidal 主模型下的温度场+位移场云图 |
| Fig X7 | FEM 提取 DAF vs 频域估计 DAF 对比验证 |

---

## 15. 论文中推荐采用的热流模型

| 问题 | 回答 |
|------|------|
| **主模型?** | **Sinusoidal** — C¹ 连续, 最接近物理真实 |
| **保守对照?** | **Step** — 最坏情况上界 |
| **真实半影近似?** | **Sinusoidal** — 太阳圆盘露出面积 ≈ sin²(·) |
| **热惯性拟合?** | **Exponential** — 一阶低通等效 |
| **四类全保留?** | ✅ 是 — 通过 DAF-α 曲线进行定量比较 |
| **Ramp 的论文价值?** | 作为 Step 和 Sinusoidal 之间的过渡展示 |

---

## 16. 后续代码修改的具体步骤

```
Step 1: 确认 heatFluxModel.m 独立函数正确 (✅ 已完成)
Step 2: 确认 computeDAFAlpha2D.m 基于 FEM 真实计算 (✅ 已完成)
Step 3: 添加 heatFluxModel2D.m (空间-时间热流, 可选)
Step 4: 添加 computeDAFAlpha_freqDomain.m (频域对比)
Step 5: 创建论文级 DAF-α 图生成脚本
Step 6: 四类热流全参数扫描 → 输出 Fig X1-X7
Step 7: 与 v20 频域 DAF-α 对比验证
Step 8: 生成最终论文用图
```

### 当前已完成状态

| 步骤 | 状态 |
|------|------|
| heatFluxModel.m 四类热流独立函数 | ✅ 已创建并验证 |
| computeDAFAlpha2D.m FEM DAF-α | ✅ 已创建并验证 |
| run_2D_heatFlux_DAF_validation.m | ✅ 已运行, 5组图已生成 |
| 四类热流下二维板响应对比 | ✅ Step/Ramp/Sine/Exp 全部通过 |
| DAF-α 曲线 (α_th + α_dyn) | ✅ 已生成 |

---

## 17. 总体结论

1. **v20 的 DAF-α 是频域解析估计**，不是 FEM 时域提取。公式框架（Boley 1972）是通用的，但 τth 和 ω₁ 必须基于板结构重新计算。

2. **DAF-α 值得迁移到二维板**，但应以**FEM 时域提取为主**（computeDAFAlpha2D.m），频域估计作为对比验证。

3. **四类热流模型完全可迁移**（已通过 heatFluxModel.m 实现），维度无关。

4. **α 必须重新定义**：τth = ρc(h/2)²/k（板半厚），而非 ρc·R²/k（圆管半径）。

5. **论文推荐**: Sinusoidal 为主模型，Step 为保守对照，Exponential 仅作为热惯性等效拟合。

6. **核心迁移工作已完成**：heatFluxModel.m + computeDAFAlpha2D.m + run_2D_heatFlux_DAF_validation.m 已实现全部功能并验证通过。

---

*报告结束。所有分析基于 ThermalResponseAnalysisSystem_v20.m 的实际代码内容。*

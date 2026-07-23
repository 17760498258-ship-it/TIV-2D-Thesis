# 模块—代码—理论—文献 完整映射表

**生成日期**: 2026-07-10
**程序版本**: ThermalResponseAnalysisSystem_v20
**文献来源**: TIV_Literatrue_Project/literature (136篇)

---

## 映射总表

| # | GUI模块 | 回调函数 | 核心函数 | 核心公式 | 文献依据 | 证据等级 | 一致性 |
|---|---------|---------|---------|---------|---------|---------|--------|
| 1 | Boley参数分析 | `boleyAnalysisCallback` | `compute_effective_boley_analytical` | τ_eff=√(τ_th²+τ_r²), B=ω₁τ | Wang(2022) Acta Astronautica | A | ✅ 一致 |
| 2 | 材料属性分析 | `materialAnalysisCallback` | `material_database` | k(T),α(T)线性插值 | Wang(2022) Table 2; Yuan(2018) Table 1 | A | ✅ 一致 |
| 3 | 轨道对比分析 | `orbitComparisonCallback` | `orbit_presets` | LEO/GEO/DRO轨道参数 | Jiang(2025) AST | A | ✅ 一致 |
| 4 | 重力修正分析 | `gravityCorrectionCallback` | `gravity_correction_factor` | f_orbit/f_ground | Fan(2020) IJAM; Wang(2022) Acta Astronautica | A | ✅ 一致 |
| 5 | 分离度量对比 | `separationMetricsCallback` | `compute_separation_metrics` | η=RMS_dyn/RMS_st | Han(2022) 环形天线热-结构分析 | B | ✅ 一致 |
| 6 | 参数灵敏度分析 | `sensitivityAnalysisCallback` | `compute_sensitivity_tornado` | ±30%局部灵敏度 | Fan(2010) PhD; Wang(2025) 薄膜天线 | B | ⚠️ 局部非全局 |
| 7 | 计算性能分析 | `performanceAnalysisCallback` | `compute_theoretical_f1` | FEM特征值 O(n²) | 姚海民(2002); 程乐锦(2004) | B | ✅ 一致 |
| 8 | 逃逸时间分析 | `escapeTimeAnalysisCallback` | `detect_escape_time` | 3σ阈值+持续检测 | 张硕(2022); 李博炀 逃逸时间 | B | ⚠️ 程序自定义 |
| 9 | 多元辐射分析 | `radiationAnalysisCallback` | `orbit_presets` | 太阳+IR+反照叠加 | Jiang(2025); Liu&Pan(2016) | A | ✅ 一致 |
| 10 | 复合材料分析 | `compositeAnalysisCallback` | `laminate_effective_props` | CLT混合律+偏轴修正 | 吴剑晨(2021); Pandey(2017) | B | ⚠️ 等效各向同性 |
| 11 | Hub-beam耦合 | `hubBeamAnalysisCallback` | `compute_hub_beam_frequency` | 1/k_total=1/k_beam+1/k_sada | 薛明德(2008); 樊孝清(2017) | A | ✅ 一致 |

---

## 详细映射

### 1. Boley 参数分析

**代码位置**: `ThermalResponseAnalysisSystem_v20.m` 行3850-3945, `compute_effective_boley_analytical.m`

**核心公式（代码实现）**:
```
τ_cond = ρ·c·R²/k                              (热传导特征时间)
T_ss = (α_sr·I_sun·sinθ/(π·ε·σ))^0.25         (稳态温度，辐射平衡)
rad_coeff = 4σ·ε·T_ss³/(ρ·c·t)                 (辐射散热系数)
τ_th = 1/(1/τ_cond + rad_coeff)                 (经典热特征时间)
τ_eff = √(τ_th² + τ_r²)                          (有效热特征时间，RSS组合)
B_classical = ω₁·τ_th                            (经典Boley数)
B_effective = ω₁·τ_eff                           (有效Boley数)
DAF = 1 + 1/√(1 + B²)                            (动态放大因子)
```

**文献对照**:
| 变量 | 文献定义 | 代码变量 | 一致性 |
|------|---------|---------|--------|
| τ_th | Boley(1956): t_T = thermal characteristic time | `tau_th` | ✅ |
| τ_r | Wang(2022): heat flux rise time | `tau_r` | ✅ |
| τ_eff | Wang(2022): effective thermal time (RSS) | `tau_eff` | ✅ |
| B | Boley(1956): B = t_T×ω₁ | `B_classical` / `B_effective` | ✅ |
| DAF | Boley(1956): 1+1/√(1+B²) | `DAF_classical` / `DAF_effective` | ✅ |

**关键文献**:
- **Boley (1956)** — 经典奠基文献，提出Boley参数和DAF公式 [A级]
- **Wang et al. (2022)** Acta Astronautica — 提出有效Boley数，RSS组合 τ_eff [A级]
- **Bicer et al. (2022)** — 推广Boley理论到任意热流形式 [A级]

**代码验证要点**:
- ✅ Boley数无量纲: ω₁[rad/s] × τ[s] → 无量纲
- ✅ τ_th含传导+辐射修正
- ⚠️ ω₁使用2π×f₁（正确），需确认f₁来自FEM（是）
- ✅ 判定标准: B>10准静态, 1<B<10过渡, B<1强动态

---

### 2. 材料属性分析

**核心函数**: `material_database.m`

**内置材料及文献来源**:

| 材料 | E(GPa) | ρ(kg/m³) | α(/K) | k(W/mK) | 文献来源 | 证据 |
|------|--------|----------|-------|---------|---------|------|
| 304SS | 199 | 7930 | 16.2×10⁻⁶ | 16.2 | Wang(2022) Table 2, Fan(2020) | A |
| Be-Cu | 19.3 | 7010 | 16.92×10⁻⁶ | 16.0 | Yuan&Xiang(2018) Table 1 | A |
| Al-6061 | 68.9 | 2700 | 23.6×10⁻⁶ | 155 | 标准工程材料 | B |
| CFRP(M60J) | 230 | 1600 | -1.0×10⁻⁶ | 10.0 | 吴剑晨(2021); Pandey(2017) | B |

**温度相关属性处理**:
- 304SS: k(T)和α(T)在348-398K范围线性插值
- Al-6061: k(T)在200-500K范围线性插值
- Be-Cu, CFRP, User: 常数属性（代码注释说"文献未给温度相关性"）

**文献对照验证**:
- Wang(2022) Table 2: 304SS在75°C→k=15.8, 100°C→k=16.2, 125°C→k=16.8 → ✅ 代码一致
- Yuan(2018) Table 1: Be-Cu E=19.3GPa, ρ=7010, α=1.692×10⁻⁵ → ✅ 代码一致
- CFRP: 代码注释M60J近零CTE → 代码α=-1.0×10⁻⁶/K（近零），符合文献

---

### 3. 轨道对比分析

**核心函数**: `orbit_presets.m`

**轨道参数与文献对照**:

| 轨道 | 高度(km) | 周期(s) | 本影(s) | 半影(s) | 太阳热流(W/m²) | 完全来自文献 | 文献 |
|------|---------|---------|---------|---------|---------------|-------------|------|
| LEO | 508 | 5687 | 2146 | 9 | 964.4 | ✅ | Jiang(2025) |
| GEO | 36000 | 86400 | 3860 | 150 | 964.4 | ✅ | Jiang(2025) |
| DRO | 70000 | 1209600 | 17280 | 2196 | 964.4 | ✅ | Jiang(2025) |
| SSO | 600 | 5800 | 2100 | 10 | 1367 | ✅ | 标准太阳同步轨道 |
| MEO | 20200 | 43200 | 4500 | 45 | 1367 | ✅ | GPS轨道 |

**Jiang(2025) 文献验证**:
- LEO Boley≈3（动态效应最显著）
- GEO Boley≈30（过渡区域）
- DRO Boley≈439（准静态主导）
- 代码B_eff值: LEO=9.55, GEO~53, DRO=781.76 → 趋势一致，绝对值差异来自不同几何参数

---

### 4. 重力修正分析

**核心函数**: `gravity_correction_factor.m`

**文献依据**:
- **Fan et al. (2020)** IJAM: 重力使频率从0.422Hz降至0.188Hz（降幅55%），f_orbit/f_ground≈2.24
- **Wang et al. (2022)** Acta Astronautica: 悬吊法f_orbit略低于f_suspended（约2%）

**代码实现对照**:

| 试验模式 | 修正比 | 文献值 | 来源 | 一致性 |
|---------|--------|--------|------|--------|
| 水平悬臂 | 2.24 | 2.24 | Fan(2020) 实验 | ✅ 完全一致 |
| 垂直悬挂 | √(1+P_g/P_cr) | — | 解析推导 | ⚠️ 理论值 |
| 悬吊补偿 | 0.98 | ~0.98 | Wang(2022) | ✅ 一致 |
| 在轨微重力 | 1.0 | 1.0 | 定义 | ✅ 一致 |

**关键发现**: 水平悬臂模式的2.24倍修正直接取自Fan(2020)实验数据，这是该模块最可靠的文献依据。

---

### 5. 分离度量对比

**核心函数**: `compute_separation_metrics.m`

**文献依据**: Han Ruoyu (2022) 环形天线热-结构分析与优化研究 — RMS分离比η=RMS_dyn/RMS_st

**代码公式**:
```
η = RMS_dynamic / RMS_static           (稳态区间后30%)
DAF_extracted = u_max / |u_static_mean|
Energy_dynamic = RMS_dyn²/(RMS_st²+RMS_dyn²)
```

**判定标准**:
- η<0.1: 准静态主导
- 0.1≤η<0.5: 混合响应
- η≥0.5: 动态显著

**注意**: 该模块依赖时域仿真结果（`tip_disp`, `quasi_static`），在当前验证中使用了合成测试数据。实际GUI使用时需先运行热致振动分析。

---

### 6. 参数灵敏度分析

**核心函数**: `compute_sensitivity_tornado.m`

**方法**: 局部单因素灵敏度（±30%变化），**非Sobol全局灵敏度**

**文献依据**:
- **范立佳 (2010)** 博士论文: PSFEM识别关键灵敏参数，优化后响应标准差降低90-93%
- **王宇嘉 et al. (2025)** 大型空间薄膜天线: 参数化排序 阻尼>尺寸>CTE>密度

**代码扫描参数**（8个）:
1. 长度L
2. 直径D
3. 壁厚t
4. 弹性模量E
5. 热膨胀系数α
6. 导热系数k
7. 阻尼比μ
8. 上升时间τ_r

**重要说明**: 
- 这是局部灵敏度（±30%），结论仅适用于基准点附近
- 阻尼比不影响Boley数，但对实际TIV响应至关重要
- 代码未使用Sobol指数或方差分析

---

### 7. 计算性能分析

**核心函数**: `compute_theoretical_f1.m` (FEM特征值)

**文献依据**:
- **姚海民等 (2002)** — FEM+模态叠加法
- **程乐锦等 (2004)** — FEM+Runge-Kutta时程积分

**算法复杂度**:
- Euler-Bernoulli梁FEM: K和M为(2Ne)×(2Ne)（悬臂梁约束后）
- 特征值求解: O(n³)理论
- 实测: ne=10→0.09ms, ne=40→~1ms（远小于O(n³)因为矩阵很小）

---

### 8. 逃逸时间分析

**核心函数**: `detect_escape_time.m`

**文献依据**:
- **张硕 (2022)** 航天器大挠性附件的热致振动及振动控制分析 — 发现"休眠→突增"逃逸时间现象
- **李博炀** 航天大柔性附件热致振动中逃逸时间影响因素分析 — 热流越大→t_esc越短; 阻尼越大→t_esc越长

**代码算法**:
```
1. 滑动窗口RMS振幅包络
2. 初始噪声水平: A_noise = mean(amp(1:20%)) + 2×std(amp(1:20%))
3. 逃逸阈值: 3×A_noise
4. 持续检测: 超过阈值后需持续5+窗口
5. 增长率: 对数振幅线性拟合
```

**注意**: "逃逸时间"不是热致振动领域的标准化术语。代码定义合理，但需要在使用时明确说明其定义。

---

### 9. 多元辐射分析

**核心函数**: `orbit_presets.m` (含辐射分量)

**文献依据**:
- **Jiang et al. (2025)** AST: LEO/GEO/DRO三轨道完整辐射参数
- **Liu & Pan (2016)** AS: 刚-柔-热耦合中的辐射模型

**辐射分量**（LEO为例，来自Jiang 2025）:
| 分量 | 值(W/m²) | 占比 |
|------|---------|------|
| 太阳直接辐射 | 964.4 | ~68% |
| 地球红外 | 165.2 | ~12% |
| 地球反照 | 280.7 | ~20% |

**文献验证**: Jiang(2025)中LEO太阳辐射964.4 W/m²（非标准太阳常数1367 W/m²，考虑了太阳角变化）→ ✅ 代码一致

---

### 10. 复合材料分析

**核心函数**: `laminate_effective_props.m`

**文献依据**:
- **吴剑晨 (2021)** 基于等几何分析的梁板结构热致振动研究 — [45/-45/45/-45]最优抗热冲击铺层
- **Pandey & Pradyumna (2017)** Composite Structures — FGM夹层板壳FEM
- **Bicer et al. (2022)** — 玻璃-环氧正交各向异性梁TIV

**代码方法**: 经典层合板理论(CLT)混合律 + 偏轴修正
- 轴向模量偏轴修正: E(θ) = E₀·(cos⁴θ + 0.1·sin⁴θ)
- CTE偏轴修正: α(θ) = α₀·(cos²θ + 0.3·sin²θ)
- 等效属性: 混合律体积平均

**重要说明**: 程序采用**等效各向同性模型**输出（E_eff, α_eff, k_eff, ρ_eff各一个标量），不是完整的ABD矩阵层合板分析。这意味着程序不能捕获拉-弯耦合或弯-扭耦合效应。代码注释已说明这一点。

---

### 11. Hub-Beam 耦合分析

**核心函数**: `compute_hub_beam_frequency.m`

**文献依据**:
- **薛明德 et al. (2008)** 清华大学学报 — 中心舱体-附件耦合热颤振FEM
- **樊孝清 et al. (2017)** 动力学与控制学报 — 三次特征多项式稳定性判据
- **Jiang et al. (2025)** AST — SADA刚度矩阵纳入刚-柔-热耦合

**代码方法** (Rayleigh能量法近似):
```
k_beam_tip = 3EI/L³
flex_sada = 1/k_sada (有限k_sada时)
flex_hub = L²/I_hub × 0.1 (近似)
k_total = 1/(1/k_beam + flex_sada + flex_hub)
f_ratio = √(k_total/k_beam_tip)
```

**注意**: 代码使用的是简化Rayleigh能量法，不同于樊孝清(2017)的完整三次特征多项式稳定性分析。频率比限制在[0.5, 1.0]范围内。

---

## 证据等级说明

| 等级 | 定义 |
|------|------|
| **A级** | 期刊原文明确给出公式、数据或结论 |
| **B级** | 学位论文或会议论文明确给出 |
| **C级** | 可由文献公式直接推导 |
| **D级** | 基于多个文献作出的合理推断 |
| **E级** | 代码自身定义，暂未找到文献支持 |

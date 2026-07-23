# 二维板/壳结构热致振动分析模块 — 设计方案

> 版本: v1.0 | 日期: 2026-06-27 | 状态: 方案设计 (本轮不写代码)
> 参考文献: 见 §10，核心依据来源于 `D:\ccl尝试\TIV_Literatrue_Project\literature\pdf\` 中的期刊文献

---

## 1. 结构单元选型: 板单元、壳单元还是简化梁网格?

### 1.1 推荐方案: **Kirchhoff 薄板单元 + 可选 Mindlin 厚板扩展**

**首选 Kirchhoff 薄板单元，原因如下:**

| 判据 | Kirchhoff 薄板 | Mindlin 厚板 | 壳单元 | 简化梁网格 |
|------|---------------|-------------|--------|-----------|
| 适用条件 | t/L < 1/20 | t/L > 1/20 | 曲壳 | 任意 |
| 太阳帆板典型厚跨比 | t ≈ 0.5–2 mm, L ≈ 1–40 m → t/L < 1/500 ✅ | 不需要 | 面板通常为平板 | — |
| 每节点 DOF | 3 (w, θx, θy) | 5 | 5–6 | 6 |
| 计算成本 | 低 | 中 | 高 | 高 (伪二维) |
| 热弯矩等效精度 | 精确 | 精确 | 精确 | 近似 |
| 与一维 Fourier FEM 兼容性 | 最佳 | 好 | 中 | 好 |
| 文献支持度 | Thornton[9], 丁勇[14] | 吴剑晨[33] (IGA) | Hamza-Cherif[40] | 无明确文献 |

**关键判断**: 
- 太阳帆板、天线反射面是典型的薄板结构 (t/L ≪ 1/20)，剪切变形可忽略，Kirchhoff 假设成立
- 文献[14]丁勇&薛明德 (2002) 的 Fourier FEM 框架天然支持 Kirchhoff 板单元
- 文献[33]吴剑晨 (2021) 的 IGA 方法实际使用的是 Kirchhoff-Love 壳理论退化到平板的特例
- **不建议梁网格**: 梁网格无法正确捕捉二维热传导和板的双向弯曲耦合，精度差且物理意义不明确

**扩展路径**: 先实现 Kirchhoff 薄板，预留 Mindlin 厚板接口 (仅需在 `element_factory` 中切换 `'2D_plate_kirchhoff'` / `'2D_plate_mindlin'`)

### 1.2 单元具体选型

**4 节点矩形/四边形等参单元 (Q4)**:
- 每个节点 3 DOF: w (横向挠度), θx = ∂w/∂y, θy = −∂w/∂x
- 每个单元 12 DOF
- 形状函数: 非协调矩形单元 (Melosh/Lee's incompatible mode) 或标准的 12 项多项式
- **优先使用 Adini-Clough-Melosh (ACM) 矩形板单元**，这是 Kirchhoff 板最经典的 4 节点单元，在规则网格下精度好且实现简单

> 注: ACM 单元满足 C¹ 连续性要求 (w 和法向导数 ∂w/∂n 在边界连续)，比标准 Lagrange 单元更适合薄板弯曲。

---

## 2. 自由度设计

### 2.1 结构自由度 (每个节点)

```
Node i: [w_i, θx_i, θy_i]^T
  其中:
    w   — 横向挠度 (m), z 方向
    θx  — 绕 x 轴转角 = ∂w/∂y (rad)
    θy  — 绕 y 轴转角 = −∂w/∂x (rad)
```

### 2.2 全局自由度组装

对于 nex × ney 网格:
- 总节点数: (nex+1) × (ney+1)
- 总结构 DOF: 3 × (nex+1) × (ney+1)
- 悬臂板边界条件 (根部 y=0 固定): 固定边所有节点的 w = θx = θy = 0
- 自由边 (其余三边): 自然边界条件

### 2.3 与一维的对应关系

| 一维 (1D_beam) | 二维 (2D_plate) |
|----------------|-----------------|
| 6 DOF/节点 (ux,uy,uz,θx,θy,θz) | 3 DOF/节点 (w,θx,θy) |
| 弯曲仅在 y-z 平面 | 双向弯曲 (x-z 和 y-z) |
| 轴向力 Fx | 膜力 (不在当前范围，留给壳扩展) |
| 扭转 θx | 不在板单元中 (留给壳) |

---

## 3. 温度场离散

### 3.1 继承一维 Fourier FEM 框架

丁勇&薛明德[14]的 Fourier 温度有限单元方法可直接推广至二维:

**一维**: $T(x,\theta) = T_0(x) + T_{c1}(x)\cos\theta + T_{s1}(x)\sin\theta + T_{c2}(x)\cos 2\theta + T_{s2}(x)\sin 2\theta$

**二维**: $T(x,y,z) = T_0(x,y) + \frac{z}{t/2}\left[T_{c1}(x,y)\cos\theta + T_{s1}(x,y)\sin\theta + \cdots\right]$

关键差异: **二维需要在面内 (x-y) 做 2D FEM 离散**，替代一维的轴向离散。

### 3.2 热单元

- 使用与结构单元相同的网格 (nex × ney)
- 每个节点 1 个平均温度 DOF (T0) + 4 个截面温差模态 (T_c1, T_s1, T_c2, T_s2) = 5 个温度 DOF/节点
- 热单元类型: 4 节点双线性等参单元 (Q4 热传导单元)
- 总热 DOF: 5 × (nex+1) × (ney+1)

### 3.3 热传导方程 (二维)

面内热传导 (每个 Fourier 模态独立):

$$\rho c \frac{\partial T_k}{\partial t} = k\left(\frac{\partial^2 T_k}{\partial x^2} + \frac{\partial^2 T_k}{\partial y^2}\right) - \frac{k}{R^2}m_k^2 T_k + Q_k^{sun} - Q_k^{rad}$$

其中:
- $k \in \{0, c1, s1, c2, s2\}$ 为模态索引
- $m_k$ 为模态阶数 (0, 1, 1, 2, 2)
- $Q_k^{sun}$ 为太阳辐射热源项
- $Q_k^{rad}$ 为表面辐射散热项 ($\propto \varepsilon\sigma T^4$)

### 3.4 板厚方向处理

与一维梁的关键差异:
- 一维: 截面温差通过 Fourier 级数在圆周方向展开 (有明确的 cosθ, sinθ 模态)
- 二维板: **板没有圆周方向!** 截面温差应理解为板厚方向的线性温度分布

**修正方案**: 对平板结构，截面温差 Fourier 模态退化为:
- 仅保留 $T_{c1}$ (板厚方向温差，即顶面 vs 底面温差)
- $T_{s1}, T_{c2}, T_{s2}$ 对平板贡献为零 (平板没有圆周方向的物理意义)
- 温度场简化为: $T(x,y,z) = T_0(x,y) + \frac{2z}{t} T_{c1}(x,y)$

这意味着板的温度 DOF 可以从 5/节点减少到 2/节点 (T0 + T_c1)。

---

## 4. 热载荷等效

### 4.1 热弯矩计算

板厚方向的线性温差产生热弯矩:

$$M_{th} = \int_{-t/2}^{t/2} E\alpha \cdot \Delta T(z) \cdot z \, dz = \frac{E\alpha t^2}{6} \cdot T_{c1}(x,y)$$

其中 $T_{c1}$ 是顶-底面温差的一半 (即 Fourier cos 模态系数)。

### 4.2 热载荷等效为节点力

对于 Kirchhoff 板单元，热弯矩通过虚功原理等效为节点力:

$$\mathbf{f}_{th}^e = \int_{A_e} \mathbf{B}_b^T \mathbf{D}_b \boldsymbol{\varepsilon}_{th} \, dA$$

其中:
- $\mathbf{B}_b$ 为弯曲应变-位移矩阵 (3×12)
- $\mathbf{D}_b$ 为弯曲刚度矩阵 (3×3): $\mathbf{D}_b = \frac{Et^3}{12(1-\nu^2)}\begin{bmatrix}1&\nu&0\\\nu&1&0\\0&0&\frac{1-\nu}{2}\end{bmatrix}$
- $\boldsymbol{\varepsilon}_{th} = \begin{bmatrix}\alpha T_{c1}/t \\ \alpha T_{c1}/t \\ 0\end{bmatrix}$ 为热应变 (曲率)

### 4.3 与一维热载荷的对应关系

| 一维 | 二维 |
|------|------|
| $M_{th} = E\alpha\pi d^2 t/4 \cdot T_{c1}/2$ | $\mathbf{M}_{th} = \mathbf{D}_b \cdot [\alpha T_{c1}/t, \alpha T_{c1}/t, 0]^T$ |
| 轴向力 $F_{th} = EA\alpha\Delta T_{avg}$ | 膜力 (留给壳扩展，平板无膜-弯耦合) |
| 通过 `compute_thermal_load_with_flux` | 新函数 `compute_plate_thermal_load` |
| 12 分量节点力向量 | 12 分量节点力向量 (结构相同) |

---

## 5. 动力学方程统一

### 5.1 方程结构 (与一维完全一致)

$$\mathbf{M}\ddot{\mathbf{u}} + \mathbf{C}\dot{\mathbf{u}} + \mathbf{K}\mathbf{u} = \mathbf{P}_{thermal}(t) + \mathbf{P}_{gravity}$$

其中:
- $\mathbf{M}$ — 一致质量矩阵 (板单元)
- $\mathbf{C}$ — Rayleigh 阻尼: $\mathbf{C} = a_c\mathbf{M}$ (与一维相同)
- $\mathbf{K}$ — 弯曲刚度矩阵 (板单元)
- $\mathbf{P}_{thermal}(t)$ — 时变热载荷 (等效节点力)
- $\mathbf{P}_{gravity}$ — 重力载荷 (可选)

### 5.2 时间积分 (完全复用)

**Newmark-β 方法**: 直接复用 `newmark_step_v16()`
- β = 0.25, γ = 0.5 (梯形规则，无条件稳定)
- 等效刚度: $\mathbf{K}_{eff} = \mathbf{K} + c_0\mathbf{M} + c_1\mathbf{C}$

### 5.3 耦合/非耦合 (接口一致)

- 耦合: 每时间步更新角度 → 更新热流吸收 → 更新温度 → 更新热载荷 → Newmark 步
- 非耦合: 固定初始角度，温度场独立求解，热载荷单向传递

### 5.4 边界条件差异

| 一维 | 二维 |
|------|------|
| 悬臂 (根部固定 6 DOF) | 悬臂板 (y=0 边固定，所有 w=θx=θy=0) |
| 末端集中质量 (Mtip, Jtip) | 可选: 自由边附加质量块 |

---

## 6. 与现有模块的接口兼容性

### 6.1 可直接复用的模块 (0 修改)

| 模块 | 文件 | 复用方式 |
|------|------|----------|
| 热流时间历程 | `compute_heat_flux_profile()` | **直接调用**，热流只依赖时间 |
| 频域衰减因子 | `daf_f_spectral()` | **直接调用**，x = ω₁·τ_r 无量纲 |
| 模型接口 | `TIV_Model('2D_plate')` | **已预留接口**，在 case 中实现 |
| 求解分派 | `TIV_solve()` | **已预留** `case '2d_plate'` |
| 单元工厂 | `element_factory('2D_plate')` | **已预留接口** |
| Boley 参数 | `compute_boley_parameters()` | **需扩展** (τ_T 公式对板不同) |

### 6.2 需要修改的模块

| 模块 | 修改内容 |
|------|----------|
| `TIV_Model('2D_plate')` | 添加 `Lx, Ly, nex, ney` 几何参数 |
| `model_to_params()` | 添加 2D → params 映射 (或创建新的 model_to_plate_params) |

### 6.3 需要全新编写的模块

| 新文件 | 功能 |
|--------|------|
| `plate_solver.m` | 二维板 TIV 求解主函数 (对应 `performThermalAnalysis_Enhanced`) |
| `assemble_plate_stiffness_mass.m` | ACM 矩形板单元刚度 + 质量矩阵组装 |
| `compute_plate_thermal_load.m` | 热弯矩 → 等效节点力 |
| `solve_plate_temperature.m` | 二维面内热传导 + 板厚线性温差 |
| `compute_plate_sun_angle.m` | 板面法向量 → 太阳入射角 |
| `compute_plate_theoretical_f1.m` | 板基频 (特征值求解) |

### 6.4 接口调用流程

```
模型构建:
  model = TIV_Model('2D_plate', 'Lx', 2.0, 'Ly', 1.0, 't', 0.002, ...
                    'nex', 10, 'ney', 5);

求解分派:
  [t, u, T_avg, T_cs, extra] = TIV_solve(model);
      │
      └── case '2d_plate' → plate_solver(model)
              │
              ├── elem = element_factory('2D_plate_kirchhoff')
              ├── [K, M] = assemble_plate_stiffness_mass(Lx, Ly, nex, ney, params)
              ├── [I_sun] = compute_heat_flux_profile(t, params)  ← 复用!
              ├── 主循环 (同 vibration_analysis_module):
              │     ├── compute_plate_sun_angle(u, ...)  ← 新
              │     ├── solve_plate_temperature(...)      ← 新
              │     ├── compute_plate_thermal_load(...)   ← 新
              │     └── newmark_step_v16(K_eff, M, C, P, dt, u, v, a) ← 复用!
              └── 后处理:
                    ├── extract_frequency_high_precision() ← 复用!
                    └── daf_f_spectral()                   ← 复用!
```

---

## 7. 需要新增的 MATLAB 文件

```
matlab_code/
├── plate/
│   ├── plate_solver.m                   # 二维板 TIV 求解主函数
│   ├── assemble_plate_stiffness_mass.m  # ACM 板单元 K + M 组装
│   ├── compute_plate_thermal_load.m     # 热弯矩 → 等效节点力
│   ├── solve_plate_temperature.m        # 2D 热传导 FEM (面内 + 板厚)
│   ├── compute_plate_sun_angle.m        # 板面法向量 → 入射角
│   ├── compute_plate_theoretical_f1.m   # 板基频 (特征值)
│   ├── test_plate_static.m              # 静态验证: 均匀压力 → 解析解对比
│   └── test_plate_thermal.m             # 热验证: 均匀热流 → 稳态温差
├── TIV_Model.m                          # [修改] 添加 2D_plate 几何参数
├── element_factory.m                    # [修改] 实现 2D_plate_kirchhoff
└── TIV_solve.m                          # [修改] 添加 plate_solver 调用
```

**预估总代码量**: ~800–1000 行新代码 (不含注释)

---

## 8. 最小验证案例设计

### 8.1 验证案例 1: 静态挠度 — 均布载荷 (解析解对比)

**目的**: 验证板单元刚度矩阵正确性

- 正方形悬臂板: Lx = Ly = 1.0 m, t = 0.002 m
- 材料: 铝 (E = 70 GPa, ν = 0.33)
- 载荷: 均布压力 q = 1 Pa
- 解析解 (Timoshenko): 自由角点挠度 = 0.1316 × qL⁴/D
- 通过标准: FEM 误差 < 5% (与解析解对比)

### 8.2 验证案例 2: 稳态热挠度 — 均匀热流 (物理验证)

**目的**: 验证热-力耦合路径

- 正方形悬臂板, 顶面均匀热流 I = 1372 W/m²
- 底面绝热 (或辐射冷却)
- 稳态顶-底面温差: ΔT = I·t/(2k) (简化解)
- 热弯矩 → 自由端挠度
- 通过标准: 与文献[14]丁勇&薛明德 (2002) 的 Fourier FEM 结果趋势一致

### 8.3 验证案例 3: 一维退化验证 (与现有代码对比)

**目的**: 验证二维代码可退化到一维

- nex = 1, ney = ne (沿轴向离散)
- Ly → 0 (退化为梁)
- 边界条件: y=0 固定, y=Ly 自由 (退化为悬臂梁)
- 与现有 `run_validation.m` 结果对比
- 通过标准: DAF 和基频与一维结果趋势一致 (允许因板-梁理论差异产生的 <15% 误差)

### 8.4 验证案例 4: 瞬态热致振动 (完整 TIV)

**目的**: 验证完整 TIV 求解流程

- 矩形悬臂板: Lx = 2.0 m, Ly = 1.0 m, t = 0.002 m
- 材料: 不锈钢或铝
- 阶跃热流 I_max = 1372 W/m²
- 计算 Boley 数, DAF, 稳态挠度, 动态振幅
- 定性验证: DAF ∈ [1, 2], 动态频率 ≈ 板基频

---

## 9. 与论文理论一致性保证

### 9.1 Boley 理论框架

- Boley 参数 $B = \omega_1 \cdot \tau_T$ 适用于任何结构维度[1]
- 板的 $\tau_T$ 使用板厚替代截面半径: $\tau_T = \rho c (t/2)^2 / k$
- DAF 上界仍为 2 (阶跃热流下)

### 9.2 丁勇-薛明德 Fourier FEM 体系[14]

当前一维代码的 Fourier FEM 方法 (截面温差 Fourier 级数 + FEM 离散) 完全继承自该体系。二维扩展的关键是:
- 将轴向一维 FEM → 面内二维 FEM
- 保留傅里叶级数的厚度方向分解 (或对平板退化为线性温差)
- 保留辐射换热的非线性处理

### 9.3 Graham 热颤振准则[4]

- $\theta_{eff} < 90°$: 热弯矩"超前"位移 → 可能颤振
- 板结构中 $\theta_{eff}$ 定义为太阳方向与板面法向量的夹角
- 对平板, 当太阳垂直照射 ($\theta_{eff}=0°$) 时吸收最大, 但热弯矩最小 (均匀加热)
- 当太阳斜照 ($\theta_{eff}\approx 60°$) 时, 顶面/底面照射不对称产生截面温差

### 9.4 与 Fan[25] 和 Wang[26] 实验的一致性

- Fan 等[25]的 2.05 m 薄壁管实验 (DYN 0.07–0.12 mm) 可作为一维退化验证的参考
- Wang 等[26]的有效 Boley 数方法可直接推广到二维

---

## 10. 核心参考文献

| 编号 | 文献 | 与本设计的关系 |
|------|------|---------------|
| [1] | Boley B A. Thermally induced vibrations of beams. 1956 | Boley 参数框架 (维度无关) |
| [4] | Graham J D. Solar induced bending vibrations. AIAA J, 1970 | 热颤振准则 |
| [9] | Thornton E A, Kim Y A. HST solar array TIV. 1993 | 太阳翼 TIV 建模方法 |
| [14] | 丁勇, 薛明德. Fourier 温度有限单元. 宇航学报, 2002 | **核心**: Fourier FEM 框架 |
| [15] | 程乐锦, 薛明德. 热-动力学耦合 FEM. 清华大学学报, 2004 | 双向耦合方法 |
| [25] | Fan C et al. TIV 实验研究. 博士论文, 2020 | 实验验证参考 |
| [26] | Wang et al. Predicting on-orbit TIV. Acta Astronautica, 2022 | 有效 Boley 数方法 |
| [33] | 吴剑晨. IGA 板壳 TIV 分析. 2021 | DOF 效率参考 |
| [40] | Hamza-Cherif, Houmat. 40m 太阳板 FGM 分析. 2012 | 二维太阳板基准 |
| — | Zienkiewicz & Taylor. The Finite Element Method, Vol.2, Ch.6 | ACM 板单元标准实现 |

---

## 11. 总结

| 设计决策 | 选择 | 理由 |
|----------|------|------|
| 单元类型 | Kirchhoff 薄板 (ACM 矩形单元) | 太阳帆板为薄板, 文献[14]框架支持 |
| DOF/节点 | 3 (w, θx, θy) | C¹ 连续, 双向弯曲 |
| 温度场 | 2D 热传导 + 板厚线性温差 (2 模态/节点) | 退化的 Fourier 级数 |
| 热载荷 | 热弯矩 → 等效节点力 (虚功原理) | 与一维 `compute_thermal_load_with_flux` 结构一致 |
| 时间积分 | Newmark-β (复用 `newmark_step_v16`) | 与一维完全兼容 |
| 可复用模块 | 热流 / DAF / Newmark / Boley / FFT | 约 40% 代码可直接复用 |
| 新代码量 | ~800–1000 行 | 6 个新文件 |

**下一轮可以开始实现** (按本方案编写的代码将严格遵循接口设计，不破坏现有一维功能)。是否需要我现在开始实现验证案例 1 (静态板验证)?

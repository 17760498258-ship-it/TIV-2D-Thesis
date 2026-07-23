# 统一物理模型规范 v3.0

**制定日期**: 2026-07-11
**基于**: 12 专题文献学习 + 13 条公式证据 + 15 条代码追踪
**状态**: 规范文件，尚未实施到代码

---

## 1. 统一结构模型

### 1.1 梁理论
- **采用**: Euler-Bernoulli 梁理论（忽略剪切变形）
- **理由**: 细长比 L/D ≈ 271 >> 10，剪切变形可忽略；文献中（Wang 2022, Yuan 2018, Jiang 2025）均使用 Euler-Bernoulli
- **不采用**: Timoshenko 梁（当前细长比下差异 < 0.1%）

### 1.2 自由度
- **每个节点**: 2 DOF — 横向位移 w [m] + 转角 θ [rad]
- **总自由度**: n_dof = 2 × (ne + 1) - 2 = 2 × ne（悬臂梁约束根部 2 DOF）
- **弯曲平面**: x-y 平面（梁轴线沿 x，弯曲沿 y）

### 1.3 截面参数（精确圆环）

```matlab
% 输入：外径 D，壁厚 t
Di = D - 2*t;                        % 内径 [m]
A  = pi/4 * (D^2 - Di^2);           % 截面积 [m²]
Iy = pi/64 * (D^4 - Di^4);          % 惯性矩 [m⁴]
J  = pi/32 * (D^4 - Di^4);          % 扭转常数 [m⁴]

% 来源：标准材料力学圆环截面公式
% 旧代码的 A = pi*D*t 是薄壁近似，不应继续使用
```

### 1.4 末端质量与转动惯量
- **Mtip [kg]**: 点质量，附加于末端平动 DOF
- **Jtip [kg·m²]**: 绕弯曲轴的转动惯量，附加于末端转动 DOF
- **注意**: Jtip 仅一个标量，作用于二维弯曲平面内的转动自由度。如果未来需要三维分析，需拆分为 Jtip_x, Jtip_y, Jtip_z

### 1.5 边界条件
- **根部 (x=0)**: 固定端 — w=0, θ=0（删除前 2 个 DOF）
- **端部 (x=L)**: 自由端 — 附加 Mtip, Jtip

### 1.6 单元矩阵

**刚度矩阵（Euler-Bernoulli，4×4）**:
```
Ke = (E·Iy / Le³) ×
[ 12      6Le    -12     6Le  ]
[ 6Le    4Le²   -6Le    2Le² ]
[-12     -6Le    12     -6Le  ]
[ 6Le    2Le²   -6Le    4Le² ]
```

**一致质量矩阵（4×4）**:
```
Me = (ρ·A·Le / 420) ×
[ 156     22Le    54    -13Le ]
[ 22Le    4Le²   13Le  -3Le² ]
[ 54      13Le   156   -22Le ]
[-13Le   -3Le²  -22Le   4Le² ]
```

**来源**: 标准 FEM 教材（Cook et al., Przemieniecki）

---

## 2. 统一热模型

### 2.1 控制方程
```
ρ·c·A · ∂T/∂t = k·A · ∂²T/∂x² + Q_absorbed(x,t) - Q_radiated(x,T)

Q_radiated = ε·σ·P·(T⁴ - T_space⁴)   [W/m]
P = π·D  （周长）
σ = 5.67×10⁻⁸ W/(m²·K⁴)
T_space = 2.7 K
```

### 2.2 吸收热流
```
Q_absorbed = [α_s · S · sin(θ) + α_e · E_earth · Xe + α_a · a · S · Xa] × D_project
D_project = D × sin(θ)  （投影宽度）

α_s  = 太阳吸收率（默认 0.5）
α_e  = 地球红外吸收率（默认 0.5）
α_a  = 反照吸收率（默认 0.5）
```

### 2.3 温度相关属性
- **支持模式**: 分段/冻结属性（step-wise update），在每步开始时根据平均温度更新 k(T), c(T)
- **更新频率**: 每个时间步开始时（如启用）
- **外推**: 超出材料数据温度范围时输出 warning

### 2.4 离散化
- **轴向**: 1D 线性有限元（每节点 1 温度 DOF），共 ne+1 节点
- **周向**: 假设截面温度均匀（Fourier 0 阶项）。截面温度梯度仅通过解析公式估算，不进行周向 FEM 离散。
- **时间**: Backward Euler（θ=1.0），Newton 迭代处理 T⁴ 项

---

## 3. 统一动力模型

### 3.1 质量矩阵 M
```
M_global = assembly(Me_element)
+ Mtip 附加于末端平动 DOF
+ Jtip 附加于末端转动 DOF
```
来源: solve_structural_modes()

### 3.2 刚度矩阵 K
```
K_global = assembly(Ke_element)
```
来源: solve_structural_modes()

### 3.3 阻尼矩阵 C
```
C = aM · M + aK · K    （Rayleigh 阻尼）

给定目标模态阻尼比 ζ₁, ζ₂（针对前两阶弯曲模态）:
[1/ω₁  ω₁] [aM]   [2ζ₁]
[1/ω₂  ω₂] [aK] = [2ζ₂]

默认: ζ₁ = ζ₂ = params.mu（GUI 参数 μ 解释为模态阻尼比）
```

**重要**: GUI 参数 μ 是模态阻尼比 ζ（无量纲，默认 0.02），不是物理黏性阻尼系数 [N·s/m]。不应除以 ρ·A。

### 3.4 重力几何刚度（如启用）
```
K_eff = K + Kg

Kg 通过预应力 P_g = m_total·g 计算
P_cr = π²·E·Iy / (4·L²)  （Euler 临界载荷）

f_orbit / f_ground = √(1 + P_g/P_cr)  （近似，轴向预载）
```

**注意**: 仅 physics 模式使用几何刚度。calibration 模式使用文献实验因子（2.24 等），但仅适用于特定试件。

### 3.5 热载荷
```
F_thermal = ∫ Bᵀ · E·α·ΔT(x) · y dA

简化为等效热弯矩:
M_thermal(x) = E·Iy·α·ΔT_gradient(x) / R
其中 ΔT_gradient 是截面温差
```

### 3.6 时间积分
- **结构动力学**: Newmark-β 方法（β=0.25, γ=0.5，即平均加速度法，无条件稳定）
- **热传导**: Backward Euler（θ=1.0），Newton 迭代
- **耦合**: 交错求解（先热后力），每步 1 次热→力传递

---

## 4. 统一固有频率

### 4.1 唯一入口
```
modal = solve_structural_modes(params)
f1 = modal.frequencies(1)
```

**所有模块**（Boley、DAF、重力、灵敏度、Hub-Beam、FFT、逃逸时间）**只能**读取 `modal.frequencies(1)`。

### 4.2 禁止
- 使用独立的 Rayleigh 公式计算 f1
- 使用独立的 `assemble_stiffmass()` 计算 f1
- 在回调中内联 FEM 特征值求解

### 4.3 保留但不作为正式结果
- `compute_theoretical_f1()` 保留为验证函数
- 任何解析近似公式保留为 validation reference

### 4.4 收敛要求
- ne=10 时，f1 与 ne=40 参考值的误差 < 1%

---

## 5. 统一 Boley 参数

### 5.1 唯一正式定义
```
B = ω₁ · τ_th_classical

其中:
  ω₁ = 2π · f1 [rad/s]
  τ_th_classical = min(τ_cond, 1/(1/τ_cond + rad_coeff))
  τ_cond = ρ·c·R²/k
  rad_coeff = 4σ·ε·T_ss³/(ρ·c·t)
```

### 5.2 替代定义（保留但不作为正式指标）
```
B_effective_analytical = ω₁ · τ_eff_RSS
  τ_eff_RSS = √(τ_th² + τ_r²)  ← 工程近似，非 Wang 2022

B_effective_FEM = ω₁ · T_eff_FEM
  T_eff_FEM = 从 FEM 温度差数据中提取（63.2% 稳态时间）
  ← Wang 2022 方法
```

### 5.3 DAF 公式
```
DAF_analytical = 1 + 1/√(1 + B²)    （Boley 1956 理论）
DAF_FEM = u_max / |u_static_mean|    （时程提取）
```

### 5.4 阈值（过渡指标，非颤振判据）
```
B < 1:   强动态效应
1 < B < 10: 过渡区域
B > 10:  准静态主导
```

---

## 6. 统一结果指标

### 6.1 位移分量
| 符号 | 名称 | 定义 | 单位 |
|------|------|------|------|
| u_total | 总位移 | FEM 直接输出 | m |
| u_quasi_static | 准静态位移 | 静力平衡求解(含当前温度场) | m |
| u_dynamic | 动态位移 | u_total - u_quasi_static | m |
| u_dynamic_peak | 动态峰值 | max(abs(u_dynamic(稳态区间))) | m |
| u_dynamic_RMS | 动态 RMS | std(u_dynamic(稳态区间)) | m |

### 6.2 Boley/DAF 指标
| 符号 | 名称 | 来源 | 单位 |
|------|------|------|------|
| B_classical | 经典 Boley | ω₁·τ_th | 无量纲 |
| B_eff_analytical | 有效 Boley(RSS) | ω₁·τ_eff_RSS | 无量纲 |
| B_eff_FEM | 有效 Boley(FEM) | ω₁·T_eff_FEM | 无量纲 |
| DAF_analytical | 理论 DAF | 1+1/√(1+B²) | 无量纲 |
| DAF_FEM | FEM 提取 DAF | u_max/|u_static_mean| | 无量纲 |

### 6.3 其他指标
| 符号 | 名称 | 定义 | 单位 |
|------|------|------|------|
| τ_th | 经典 TCT | 传导+辐射组合 | s |
| T_eff_FEM | FEM 有效 TCT | 温度差达 63.2% 时间 | s |
| f1 | 一阶弯曲频率 | solve_structural_modes | Hz |
| η | RMS 分离比 | RMS_dyn/RMS_st | 无量纲 |
| t_esc | 逃逸时间 | 振幅包络超阈值 | s 或 NaN |
| γ_growth | 增长率 | log(amp) vs t 斜率 | 1/s |

---

## 7. 统一验证等级

| 等级 | 定义 | 示例 |
|------|------|------|
| **A** | 文献算例复现或独立实验验证 | f1 与 Wang 2022 Table 5 对比 |
| **B** | 独立数值方法验证或收敛性证明 | 网格收敛 + 时间步长收敛 |
| **C** | 解析趋势一致性 | DAF 随 B 单调递减 |
| **D** | 未验证，仅工程假设 | RSS τ_eff, 逃逸阈值 3σ |

---

## 8. 关键区分

### 8.1 不允许混淆
- 总位移 ≠ 动态振幅
- 稳态热挠度 ≠ 振动振幅
- 角频率(rad/s) ≠ 频率(Hz)
- 标准差 ≠ 机械能
- B=1 ≠ 热颤振阈值
- OAT 局部灵敏度 ≠ Sobol 全局灵敏度
- 等效各向同性近似 ≠ CLT 层合板理论

### 8.2 结果来源必须标注
每一项输出必须标注来源类型:
- `FEM` — 有限元直接输出
- `Analytical` — 解析公式
- `Experimental calibration` — 实验标定
- `Database preset` — 数据库预设
- `Engineering approximation` — 工程近似

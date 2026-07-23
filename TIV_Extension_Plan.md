# TIV 二维/三维结构扩展方案

> 版本: v1.0 | 日期: 2026-06-27 | 状态: 设计方案，尚未实现

---

## 1. 当前架构概览

### 已实现的模块化组件

| 模块 | 文件 | 功能 | 可复用性 |
|------|------|------|----------|
| 模型定义 | `TIV_Model.m` | 统一参数接口 | ✅ 2D/3D 直接复用 |
| 模型转换 | `model_to_params.m` | model → params | ✅ 需扩展映射 |
| 求解入口 | `TIV_solve.m` | 类型分派 | ✅ 添加 case 即可 |
| 单元工厂 | `element_factory.m` | 单元类型注册 | ✅ 添加 case 即可 |
| 热流模型 | `compute_heat_flux_profile()` | 太阳热流时间历程 | ✅ **完全复用** |
| 频谱因子 | `daf_f_spectral.m` | f(α) 频域衰减 | ✅ **完全复用** |
| 基频计算 | `compute_theoretical_f1.m` | 特征值基频 | ⚠️ 需重写 (2D/3D) |
| 核心求解器 | `performThermalAnalysis_Enhanced.m` | FEM + Newmark + 热传导 | ⚠️ 需大幅重构 |
| 验证脚本 | `run_validation.m` | 自动化回归测试 | ✅ 扩展测试用例 |

### 代码调用流程

```
TIV_Model('1D_beam')  →  model (结构化)
        │
TIV_solve(model)      →  分派
        │
        ├── '1D_beam'  →  model_to_params()  →  performThermalAnalysis_Enhanced()
        ├── '2D_plate' →  [TODO] plate_solver()
        ├── '3D_truss' →  [TODO] truss_solver()
        └── '3D_frame' →  [TODO] frame_solver()
```

---

## 2. 二维板/壳结构扩展

### 2.1 单元类型

| 理论 | 节点 DOF | 适用场景 |
|------|----------|----------|
| Kirchhoff 薄板 | 3 (w, θx, θy) | 厚度/跨度 < 1/20 |
| Mindlin-Reissner 厚板 | 5 (w, θx, θy, γxz, γyz) | 厚度/跨度 > 1/20 |
| 退化壳单元 | 5 或 6 | 曲壳 + 热载荷 |

### 2.2 需要新增的矩阵

**刚度矩阵 (4 节点四边形):**
- 弯曲刚度 K_b (12×12): 与 $D = Et^3/[12(1-\nu^2)]$ 成正比
- 剪切刚度 K_s (12×12): 与 $\kappa G t$ 成正比 (仅 Mindlin)
- 膜刚度 K_m (8×8): 与 $Et/(1-\nu^2)$ 成正比 (壳需要)
- 膜-弯曲耦合 K_mb (8×12): 曲壳特有

**质量矩阵:**
- 一致质量矩阵 M (12×12): $\rho t \int N^T N \,dA$
- 集中质量矩阵 (对角): 对角线元素求和

**热载荷向量:**
- 热弯矩: $M_{th} = \int_{-t/2}^{t/2} E\alpha \Delta T(z) \cdot z \,dz$ → 等效节点力
- 热膜力: $N_{th} = \int_{-t/2}^{t/2} E\alpha \Delta T(z) \,dz$ → 等效节点力

### 2.3 热-结构耦合扩展

```
一维:  T0(x), T_cs(x,θ) = T_c1·cos(θ) + T_s1·sin(θ) + T_c2·cos(2θ) + T_s2·sin(2θ)
       ├── 沿轴向一维热传导 + 截面 Fourier 级数
       └── 4 模态 × (ne+1) 节点 = 4*(ne+1) 未知数

二维:  T(x,y,z) 或 T(x,y) + 厚度积分
       ├── 二维面内热传导 (FEM 热单元)
       ├── 厚度方向 Fourier 级数 (保留)
       └── 4 模态 × (nex+1)(ney+1) 节点 → 4 倍节点数
```

### 2.4 可复用的函数

| 函数 | 复用方式 |
|------|----------|
| `compute_heat_flux_profile()` | **直接复用** (热流只依赖时间，与结构维度无关) |
| `daf_f_spectral()` | **直接复用** (频域分析不依赖空间维度) |
| `compute_boley_parameters()` | **需修改** (τ_T 公式对板不同) |
| `newmark_step_v16()` | **直接复用** (时间积分与空间维度无关) |
| `extract_frequency_high_precision()` | **需修改** (FFT 仍适用，理论频率需用板公式) |

### 2.5 必须重写的函数

| 函数 | 原因 |
|------|------|
| `assemble_stiffmass()` | 需要板/壳单元矩阵 |
| `compute_thermal_load_with_flux()` | 热弯矩在 2D 中的等效节点力不同 |
| `compute_angle()` | 入射角需考虑板面法向量 |
| `solve_coupled_temp_with_flux_v16()` | 热传导方程需 2D FEM 离散 |
| `solve_uncoupled_temp_with_flux_v16()` | 同上 |
| `compute_theoretical_f1()` | 需要用板壳特征值求解 |

---

## 3. 三维桁架结构扩展

### 3.1 单元类型

**3D 杆单元 (2 节点):**
- 每个节点 3 DOF: ux, uy, uz (仅轴向位移)
- 局部坐标系 2×2 刚度: $K_e = \frac{EA}{L} \begin{bmatrix}1&-1\\-1&1\end{bmatrix}$
- 变换到全局坐标 (6×6): $K_{global} = T^T K_e T$, T 为方向余弦变换矩阵
- 质量矩阵: 一致质量或集中质量

### 3.2 热-结构耦合 (桁架特有挑战)

桁架由细长杆件组成，热分析需考虑：
- **自遮蔽**: 杆件互相遮挡太阳辐射
- **阴影计算**: 基于太阳方向向量 + 杆件几何的射线追踪
- **热膨胀**: $\Delta L = \alpha L \Delta T_{avg}$ → 等效热载荷

截面温差对桁架的影响通常可忽略 (杆件太细，ΔT_across_section ≈ 0)。

### 3.3 可复用的函数

| 函数 | 复用方式 |
|------|----------|
| `compute_heat_flux_profile()` | **直接复用** |
| `daf_f_spectral()` | **复用** (需重算 B₀) |
| `newmark_step_v16()` | **直接复用** |
| `stable_solve()` | **直接复用** |

### 3.4 必须重写的函数

| 函数 | 原因 |
|------|------|
| `assemble_stiffmass()` | 3D 杆单元矩阵 |
| `compute_thermal_load_with_flux()` | 仅轴向热膨胀力 |
| `compute_angle()` | 杆件表面法向量按圆周平均 |
| 温度求解器 | 需加入自遮蔽算法 |
| `compute_theoretical_f1()` | 3D 桁架特征值 |

---

## 4. 三维框架结构扩展

### 4.1 单元类型

**3D 框架单元 (2 节点, 12 DOF):**
- 每个节点 6 DOF: ux, uy, uz, θx, θy, θz
- 与 1D_beam 相同的节点自由度！这是最容易扩展的路径
- 但需要**全 3D 旋转矩阵** (不再是简化的平面弯曲)
- 单元矩阵: 12×12 的 3D Euler-Bernoulli/Timoshenko 梁

### 4.2 与 1D_beam 的关键差异

| 特性 | 1D_beam | 3D_frame |
|------|---------|----------|
| 弯曲 | y-z 平面 | 任意 3D 方向 |
| 扭转 | Timoshenko 扭转 | 3D 扭转刚度 |
| 轴向 | 有 | 有 |
| 坐标变换 | 局部→全局 (2D) | 局部→全局 (3D 旋转矩阵) |
| 温度 | 截面 Fourier 级数 | 同，但需在 3D 局部坐标中计算 |

### 4.3 热流吸收 (3D 特有)

在 3D 中，每个杆件表面的实际热流吸收取决于：
- 杆件轴线方向
- 太阳方向
- 杆件间的遮挡关系

$I_{absorbed} = \alpha_s \cdot I_{sun} \cdot \max(0, \sin\theta_{eff})$

其中 $\theta_{eff}$ 是太阳方向与杆件表面法向量的夹角 (沿圆周平均)。

### 4.4 可复用的函数

**这是复用度最高的扩展路径**，因为大部分 1D 逻辑可直接推广：

| 函数 | 复用程度 |
|------|----------|
| `compute_heat_flux_profile()` | 100% |
| `daf_f_spectral()` | 100% |
| `newmark_step_v16()` | 100% |
| `build_damping_matrix_unified()` | 80% (需添加 3D 分量) |
| `compute_radiation_heat_with_flux_v16()` | 60% (需 3D 旋转) |
| `extract_frequency_high_precision()` | 90% |

---

## 5. 推荐的实现顺序

1. **3D_frame** (复用度最高, ~60% 代码可复用)
2. **2D_plate** (应用需求最广 — 太阳帆板、反射面天线)
3. **3D_truss** (需要最多的新算法 — 阴影/辐射)

---

## 6. 新增文件清单 (预估)

```
matlab_code/
├── plate/
│   ├── plate_solver.m              # 板求解器
│   ├── assemble_plate_stiffness.m  # 板刚度矩阵 (K_b + K_s + K_m)
│   ├── compute_plate_thermal.m     # 板热载荷
│   └── plate_heat_conduction.m     # 2D 热传导 FEM
├── truss/
│   ├── truss_solver.m              # 桁架求解器
│   ├── assemble_truss_stiffness.m  # 3D 杆单元刚度
│   └── compute_shadow_mask.m       # 自遮蔽计算
├── frame/
│   ├── frame_solver.m             # 框架求解器
│   ├── assemble_frame_stiffness.m # 3D 梁单元刚度 (12×12)
│   └── frame_3d_rotation.m        # 3D 坐标变换矩阵
└── shared/                         # (现有文件位置不变)
    ├── compute_heat_flux_profile.m  # [已存在] 热流模型
    ├── daf_f_spectral.m            # [已存在] 频谱因子
    ├── newmark_step_v16.m          # [需提取] Newmark 积分
    └── stable_solve.m              # [需提取] 线性求解
```

---

## 7. 当前接口验证

新接口已通过以下测试：

```
✅ TIV_Model('1D_beam')         — 模型构建成功
✅ TIV_solve(model)             — tip displacement = 249.73 mm (与旧接口一致)
✅ TIV_solve(old_params)        — 向后兼容 (自动检测旧版 params)
✅ run_validation.m             — 所有 4 模型通过
❌ TIV_Model('2D_plate')        — 抛出描述性错误 (预期行为)
❌ TIV_Model('3D_truss')        — 抛出描述性错误 (预期行为)
❌ TIV_Model('3D_frame')        — 抛出描述性错误 (预期行为)
```

# 三维桁架/框架结构热致振动分析模块 — 架构设计

> 版本: v1.0 | 日期: 2026-06-27 | 状态: 架构设计 (本轮不实现)
> 文献依据: Su X M (空间桁架 TIV 实验), Yin Z W (Bennett 桁架 TIV), Han R Y (环形天线热-结构), Shi Z Q (遮挡+地影), Hu G L (索网天线), Shen Z X (环状索网天线 TIV), Thornton & Kim (HST 太阳翼), Johnston & Thornton (航天器 TIV 姿态耦合)

---

## 1. 三维桁架与三维框架的本质区别

### 1.1 力学模型差异

| 特性 | 三维桁架 (3D Truss) | 三维框架 (3D Frame) |
|------|---------------------|---------------------|
| 节点连接 | **铰接** (pin-jointed): 仅传递轴向力，不传递弯矩 | **刚接** (rigid-jointed): 传递全部 6 个内力分量 |
| 节点 DOF | **3** (ux, uy, uz) — 无转动自由度 | **6** (ux, uy, uz, θx, θy, θz) |
| 单元类型 | 2 节点空间杆单元 (bar/rod) | 2 节点空间梁单元 (3D beam) |
| 单元矩阵 | 6×6 (局部 2×2 轴向 × 3D 旋转变换) | 12×12 (轴向+弯曲+扭转, Timoshenko 或 Euler-Bernoulli) |
| 内力分量 | 仅轴力 N | 轴力 N + 剪力 Vy,Vz + 扭矩 T + 弯矩 My,Mz |
| 典型航天结构 | 可展开桁架天线支撑结构、ISS 桁架、环形天线桁架 | 卫星平台框架、太阳翼支撑臂、HST 桅杆 |
| 热致响应主导机制 | 杆件轴向热膨胀 → 节点累积位移 | 杆件弯曲热弯矩 + 轴向热膨胀 |
| 截面温差效应 | **可忽略** (杆件太细, ΔT_cross-section ≈ 0) | **必须考虑** (与 1D_beam 相同的 Fourier 截面温差) |

### 1.2 关键航天工程案例

| 结构 | 类型 | 文献 | 关键发现 |
|------|------|------|----------|
| Bennett 环形可展天线桁架 | 3D Truss | 尹振巍[2022] | Z 向动态振幅 0.043 mm (Bennett) vs 0.200 mm (对角线式) — 构型优化可抑制 TIV 达 78% |
| 空间桁架臂段 | 3D Truss | 苏新明[2015] | 中国首次 TIV 地面实验; 扭转 TIV 模式 (0.08–0.12 Hz) |
| 16m 环形天线 | 3D Truss | 韩若宇[2022] | 动态 RMS 1.99 mm vs 准静态 RMS 0.91 mm — 明确区分 |
| 10–50m 索网天线 | 3D Truss | 胡国龙[2022] | 50m 天线振动幅值达 10⁻² m 量级 |
| 环状索网天线 | 3D Truss + cable | 沈振兴[2013] | ANCF 热-结构耦合框架 |
| HST 太阳翼桅杆 | 3D Frame | Thornton & Kim[1993] | 弯曲-扭转耦合热颤振, 尖端挠度 254 mm |
| 空间桁架热辐射遮挡 | 3D Truss | 时志奇[2022] | 自遮挡显著改变温度场分布; 地影效应 |
| 环形桁架地影热分析 | 3D Truss | 朱浩[2022] | 轨道热分析 + 遮挡 |

### 1.3 推荐实现顺序

```
Phase A: 3D Truss (铰接, 3 DOF/node) — 更简单, 先实现
Phase B: 3D Frame (刚接, 6 DOF/node) — 在 Truss 基础上扩展
```

**理由**: 桁架只需轴向刚度 EA/L, 矩阵小 (6×6), 温度耦合仅需轴向热膨胀。框架需要完整的 12×12 梁单元 + 3D 旋转矩阵 + 截面温差 Fourier 模态, 但大部分逻辑可从 1D_beam 继承。

---

## 2. 节点自由度设计

### 2.1 3D Truss — 3 DOF/节点

```
Node i: [ux_i, uy_i, uz_i]^T   (全局笛卡尔坐标)

杆单元 (2 节点) 局部坐标系:
  u_local = [u₁, u₂]^T  (沿杆轴方向)

坐标变换 (6×6):
  K_global = T^T · K_local · T
  T = [  lx ly lz   0  0  0  ]
      [   0  0  0  lx ly lz  ]

  其中 (lx, ly, lz) 为杆轴方向余弦
```

### 2.2 3D Frame — 6 DOF/节点

```
Node i: [ux_i, uy_i, uz_i, θx_i, θy_i, θz_i]^T

梁单元 (2 节点) 局部坐标系:
  u_local = [u₁,...,u₁₂]^T
  顺序: ux₁,uy₁,uz₁,θx₁,θy₁,θz₁, ux₂,uy₂,uz₂,θx₂,θy₂,θz₂

坐标变换 (12×12):
  T_12 = blkdiag(R, R, R, R)
  R 为 3×3 旋转矩阵: [ex; ey; ez] (局部坐标轴在全局坐标中的方向余弦)
```

### 2.3 与一维/二维的对比

| | 1D_beam | 2D_plate (grillage) | 3D Truss | 3D Frame |
|---|---|---|---|---|
| DOF/节点 | 6 | 3 | 3 | 6 |
| 弯曲 | y-z 平面 | x-z + y-z 平面 | 无 | 任意 3D 方向 |
| 轴向 | ✓ | 无 (留给壳) | ✓ (唯一机制) | ✓ |
| 扭转 | ✓ | 无 | 无 | ✓ |
| 坐标变换 | 局部→全局 (2D) | 全局 | 局部→全局 (3D) | 局部→全局 (3D) |

---

## 3. 矩阵组织

### 3.1 3D Truss — 杆单元 (2 节点, 6×6 全局)

**局部刚度 (2×2)**:
```
K_local = (EA/L) * [ 1  -1 ]
                   [ -1  1 ]
```

**全局刚度 (6×6)**: $K_{global} = T^T K_{local} T$

**局部一致质量 (2×2)**:
```
M_local = (ρAL/6) * [ 2  1 ]
                     [ 1  2 ]
```

**阻尼**: Rayleigh 阻尼 $C = a_0 M + a_1 K$, 其中 $a_0 = 2\xi\omega_1$, $a_1 = 0$ (质量比例阻尼, 与一维一致)

### 3.2 3D Frame — 梁单元 (2 节点, 12×12 全局)

**局部刚度 (12×12)** — 与一维 `assemble_stiffmass` 完全相同的结构:
```
轴向:    EA/L × [1 -1; -1 1]
扭转:    GJ/L × [1 -1; -1 1]
弯曲 yz: (E·Iz/L³) × [12, 6L, -12, 6L; ...]
弯曲 xz: (E·Iy/L³) × [12, -6L, -12, -6L; ...]  ← 注意符号!
```

**关键差异**: 在 3D 中, xz 平面的弯曲会引起节点 DOF 3 (uz) 和 DOF 5 (θy), 且弯曲刚度的**符号方向**与 yz 平面不同。这已在 1D_beam 的 `assemble_stiffmass` 中实现 (ek(3,3) 和 ek(2,2) 块), 可直接复用其逻辑。

**坐标旋转**: 
- 一维: 梁轴线始终沿全局 x 轴 → 无需旋转
- 三维: 每根梁有自己的轴线方向 → 需要 12×12 旋转矩阵 $T_{12} = \text{blkdiag}(R,R,R,R)$

其中 R(θx,θy,θz) 包含梁截面的**主轴方向** (对圆管, 任意正交方向均可, 但对非圆形截面必须正确对齐主轴)。

### 3.3 全局组装

与一维完全相同:
```
for each element:
    K_global(elemDOF, elemDOF) += K_elem
    M_global(elemDOF, elemDOF) += M_elem
end
```

### 3.4 稀疏性

桁架/框架的刚度矩阵高度稀疏 (每节点仅连接少数相邻节点), 必须使用 `sparse` 存储:
```matlab
K = sparse(nDOF, nDOF);
M = sparse(nDOF, nDOF);
```

---

## 4. 热载荷等效

### 4.1 3D Truss — 仅轴向热膨胀

每个杆单元的热等效节点力 (在局部坐标系中):

$$F_{th,local} = EA\alpha\Delta T_{avg} \cdot \begin{bmatrix} -1 \\ +1 \end{bmatrix}$$

其中 $\Delta T_{avg}$ 是杆件平均温度与参考温度之差。

**无截面温差效应** — 桁架杆件通常非常细 (d < 5 mm), 截面内温差可忽略, 不需要 Fourier 级数展开。

变换到全局坐标 (6×1):
$$F_{th,global} = T^T \cdot F_{th,local}$$

### 4.2 3D Frame — 轴向 + 弯曲热载荷

与一维 `compute_thermal_load_with_flux` 完全相同的逻辑, 但需推广到 3D:

**轴向热膨胀力** (同 Truss):
$$F_{th,axial} = EA\alpha \Delta T_{avg}$$

**热弯矩** (需截面温差):
$$M_{th,y} = E\alpha \cdot I_y \cdot T_{c1} / (d/2)$$
$$M_{th,z} = -E\alpha \cdot I_z \cdot T_{s1} / (d/2)$$

其中 T_c1, T_s1 为截面温差 Fourier 分量的 cos 和 sin 模态 (继承自一维的 4 模态系统)。

**12 分量等效节点力** (在局部坐标系中, 同一维格式):
```
F_th = [−F_th_axial, 0, 0, 0, M_th_y, M_th_z,   ← 节点 1
         F_th_axial, 0, 0, 0, −M_th_y, −M_th_z]  ← 节点 2
```

### 4.3 与一维热载荷的对应关系

| | 1D_beam | 3D Truss | 3D Frame |
|---|---|---|---|
| 截面温差 Fourier | 4 模态 (cos,sin,cos2θ,sin2θ) | **0 模态** (无截面温差) | 4 模态 (同一维) |
| 热弯矩 | My (单一平面) | 无 | My, Mz (两个平面) |
| 轴向热膨胀 | ✓ | ✓ | ✓ |
| 温度求解 | 1D 轴向传导 + 辐射 | **每个杆件独立 1D 传导** | 每个杆件独立 1D 传导 + 截面 Fourier |
| 单元间温度连续性 | C⁰ 连续 | **无连续性要求** (铰接不传热) | C⁰ 连续 (同一维) |

---

## 5. 温度场与结构耦合

### 5.1 3D Truss — 杆件独立热传导

每个杆件拥有独立的 1D 热传导方程 (沿杆轴):

$$\rho c A \frac{\partial T}{\partial t} = kA \frac{\partial^2 T}{\partial x^2} + Q_{sun} - Q_{rad}$$

其中:
- $Q_{sun} = \alpha_s \cdot I_{sun} \cdot d \cdot f_{shadow}$ — 太阳辐射吸收 (W/m)
- $Q_{rad} = \varepsilon\sigma \cdot \pi d \cdot (T^4 - T_{space}^4)$ — 辐射散热 (W/m)
- $f_{shadow}$ — 自遮挡因子 ∈ [0,1] (见 §6)

**关键简化**: 桁架杆件间铰接 → 杆件间无热传导 → 每个杆件的温度场可**独立求解** (并行化天然优势)。

### 5.2 3D Frame — 含截面温差的梁单元热传导

与一维 `solve_coupled_temp_with_flux_v16` 相同的 Fourier FEM 框架:
- 每个梁单元: 2 个节点平均温度 + 8 个截面温差 Fourier 模态
- 单元间 C⁰ 连续 (框架节点为刚性连接 → 热也连续)
- 辐射项使用与一维相同的非线性 Newton 迭代

### 5.3 接口设计

温度求解器作为独立模块, 通过统一接口调用:

```matlab
% 桁架
[T_axial, Q_absorbed] = solve_truss_temperature(nodes, elements, sun_vector, I_sun, dt, params);

% 框架
[T_avg, T_cs] = solve_frame_temperature(nodes, elements, sun_vector, I_sun, dt, params);
```

---

## 6. 太阳热流方向与自遮蔽

### 6.1 太阳方向向量 (3D)

太阳方向在 ECI (Earth-Centered Inertial) 坐标系中定义:
$$\mathbf{v}_{sun} = [\cos\beta_{sun}, \sin\beta_{sun}\cos\gamma_{sun}, \sin\beta_{sun}\sin\gamma_{sun}]^T$$

其中 $\beta_{sun}$ 为太阳高度角, $\gamma_{sun}$ 为方位角。

### 6.2 杆件表面热流吸收 (3D Truss)

对于圆形截面杆件, 绕圆周积分得到有效吸收热流:

$$I_{absorbed} = \frac{\alpha_s I_{sun} d}{2} \int_{-\pi/2}^{\pi/2} \sin\phi \cos\phi \, d\phi = \frac{\alpha_s I_{sun} d}{2}$$

其中 $\phi$ 为杆件表面法向量与太阳方向的夹角。对于圆柱杆件, 沿圆周平均后吸收截面为 $d/2$。

**实际吸收还取决于自遮蔽** (见 §6.3)。

### 6.3 自遮蔽算法 (3D Truss/Frame 特有)

这是三维桁架**最关键的新增算法**。多根杆件在空间中互相遮挡太阳辐射:

**简化射线追踪法** (推荐用于第一版):
```
For each element i:
    f_shadow = 1.0  (初始假设无遮挡)
    For each element j ≠ i:
        计算杆件 j 在太阳方向上的投影是否与杆件 i 相交
        If 相交:
            f_shadow = max(f_shadow - occlusion_ratio, 0)
    End
    I_effective(i) = I_sun * f_shadow
End
```

**更高效的替代方案** (第二版): 投影法 — 将所有杆件投影到垂直于太阳方向的平面上, 计算 2D 重叠面积。

**参考文献**: 时志奇[2022] "考虑热辐射遮挡的空间桁架天线热结构耦合非线性动力学分析", 朱浩[2022] "考虑结构遮挡和地影效应的环形桁架天线轨道热分析"

### 6.4 杆件表面有效入射角

对于圆柱杆件, 实际接收的热流还取决于杆轴与太阳方向的夹角 $\psi$:

$$I_{eff} = I_{sun} \cdot \sin\psi \cdot f_{shadow}$$

当杆轴平行于太阳方向 ($\psi = 0$) 时, 杆件仅端面接收辐射, 侧面热流为零 — 这是一个重要的物理约束。

---

## 7. 地影过渡 (时变热流)

### 7.1 轨道模型

使用简化的圆形轨道 + 圆柱地影模型:

```
轨道参数:
  h_orbit   — 轨道高度 (km)
  beta_sun  — 太阳 β 角 (轨道面与太阳方向的夹角)
  T_orbit   — 轨道周期 (s)

地影判断:
  航天器在轨位置 → 计算是否在地球阴影锥内
  
半影过渡时间 (LEO):
  τ_penumbra ≈ d_earth / v_orbit · (R_sun/D_sun) ≈ 8–12 s (LEO)
```

### 7.2 与现有时变热流模型的接口

`compute_heat_flux_profile()` 已支持:
- 阶跃 (constant)
- 线性渐变 (linear) — 模拟半影过渡
- 正弦渐变 (sinusoidal)
- 指数渐变 (exponential)
- 周期循环 (cyclic) — 模拟轨道周期

**三维扩展**: 在现有函数中加入**空间依赖**参数:

```matlab
function [I_sun_t, shadow_info] = compute_heat_flux_profile_3D(t, orbit_params, structure_nodes)
    % 现有逻辑: 时间依赖 (不变)
    % 新增逻辑: 
    %   1. 计算每个时刻的航天器轨道位置
    %   2. 判断是否在地影中 (umbra/penumbra/sunlight)
    %   3. 输出每个杆件的有效热流 I_eff(i,t)
end
```

**复用度**: 现有 `compute_heat_flux_profile` 的时间依赖部分可**直接复用**, 只需在外部包一层空间依赖逻辑。

---

## 8. 与现有一维/二维接口统一

### 8.1 模型构建 (TIV_Model 扩展)

```matlab
% 3D Truss
model = TIV_Model('3D_truss', ...
    'nodes',     [x1 y1 z1; x2 y2 z2; ...], ...  % 节点坐标 (nNodes×3)
    'elements',  [1 2; 2 3; 3 4; ...], ...        % 单元连接 (nElem×2)
    'd',         0.005, ...                        % 杆件直径 (m)
    't',         0.001, ...                        % 杆件壁厚 (m)
    'boundary_nodes', [1, 2, 3, 4], ...            % 固定节点编号
    'E', 193e9, ...);

% 3D Frame
model = TIV_Model('3D_frame', ...
    'nodes',     [...], ...
    'elements',  [...], ...
    'sections',  [d1 t1; d2 t2; ...], ...          % 每根杆件的截面 (可变截面!)
    'boundary_nodes', [...], ...);
```

### 8.2 求解分派 (TIV_solve 扩展)

```matlab
case '3d_truss'
    [t, u, T_avg, extra] = truss_solver(model);

case '3d_frame'
    [t, u, T_avg, T_cs, extra] = frame_solver(model);
```

### 8.3 单元工厂 (element_factory 扩展)

```matlab
case '3d_truss'
    elem.nDOF_per_node = 3;
    elem.assemble_stiffness = @assemble_truss_3D;
    elem.compute_thermal_load = @compute_truss_thermal_load;

case '3d_frame'
    elem.nDOF_per_node = 6;
    elem.assemble_stiffness = @assemble_frame_3D;
    elem.compute_thermal_load = @compute_frame_thermal_load;
```

### 8.4 后处理接口

后处理保持与一维/二维**完全相同的结构**:

```matlab
extra.displacement_info  % 位移分解 (qs / dyn / total)
extra.frequency_info     % FFT 频谱分析
extra.heat_flux_info     % 热流时间历程
extra.temperature_info   % 温度场 (新增: 含自遮蔽信息)
```

---

## 9. 最小验证算例

### 9.1 验证案例 1: 3D Truss — 悬臂桁架静力

**目的**: 验证刚度矩阵和热膨胀载荷

- 4 根杆组成的四面体悬臂桁架
- 3 个底部节点固定, 1 个顶部节点自由
- 均匀温升 ΔT = 100 K
- 解析解: 自由节点位移 = α·L·ΔT (简单热膨胀)
- 通过标准: 误差 < 1%

### 9.2 验证案例 2: 3D Truss — 自遮蔽

**目的**: 验证遮挡算法

- 3 根平行杆 (前后排列)
- 太阳从前方照射
- 预期: 最前方杆接收全部热流, 第二根部分遮挡, 第三根完全遮挡
- 通过标准: 遮挡因子与几何计算一致

### 9.3 验证案例 3: 3D Frame — 单根梁退化

**目的**: 验证框架退化到一维梁

- 单根悬臂梁沿 x 轴 (与 1D_beam 相同的几何)
- 固定端: 6 DOF 全部约束
- 阶跃热流
- 通过标准: 结果与 `run_validation.m` 的阶跃模型完全一致

### 9.4 验证案例 4: 3D Frame — L 形框架

**目的**: 验证 3D 旋转 + 多杆耦合

- 两根梁呈 L 形连接: 杆 1 沿 x 轴 (悬臂), 杆 2 沿 y 轴 (连接于杆 1 末端)
- 均布热流
- 定性验证: 杆 2 的弯曲由杆 1 的扭转和弯曲共同引起
- 与商业 FEM (ABAQUS/ANSYS) 对比

### 9.5 验证案例 5: 3D Truss — Bennett 桁架

**目的**: 复现文献结果

- 尹振巍[2022] 的 Bennett 环形桁架模型
- 对比 Z 向动态振幅 (0.043 mm) 和对角线式桁架 (0.200 mm)
- 通过标准: 趋势一致 (Bennett 优于对角线式), 振幅数量级一致

---

## 10. 代码复用与重构分析

### 10.1 可直接复用的模块 (0 修改)

| 模块 | 文件 | 复用方式 |
|------|------|----------|
| 热流时间历程 | `compute_heat_flux_profile()` | **直接复用** (时间依赖部分) |
| 频域衰减因子 | `daf_f_spectral()` | **直接复用** (x = ω₁·τ_r 无量纲) |
| Newmark 积分 | `newmark_step_v16()` | **直接复用** (时间积分与空间维度无关) |
| 稳定求解器 | `stable_solve()` | **直接复用** |
| FFT 频谱提取 | `extract_frequency_high_precision()` | **直接复用** (仅需确保 tip_disp 正确传入) |
| Boley 参数 | `compute_boley_parameters()` | **复用** (τ_T 需用对应公式) |
| 模型接口 | `TIV_Model()`, `TIV_solve()`, `element_factory()` | **已预留接口**, 仅需添加 case |
| 验证框架 | `run_validation.m` | **扩展测试用例** |

### 10.2 需要修改的模块

| 模块 | 修改内容 | 工作量 |
|------|----------|--------|
| `TIV_Model` | 添加 3D 节点/单元输入参数 | 小 |
| `model_to_params` | 3D 参数映射 (或新建 `model_to_truss_params`) | 小 |
| `compute_heat_flux_profile` | 添加 3D 遮挡因子入口 (可选, 也可在外层包装) | 小 |

### 10.3 必须全新编写的模块

#### 3D Truss (Phase A — ~600 行)

```
matlab_code/truss/
├── truss_solver.m              # 桁架 TIV 求解主函数 (~150 行)
├── assemble_truss_3D.m         # 3D 杆单元刚度+质量组装 (~80 行)
├── compute_truss_thermal.m     # 轴向热膨胀 → 等效节点力 (~50 行)
├── solve_truss_temperature.m   # 杆件独立热传导 + 辐射 (~120 行)
├── compute_self_shadow.m       # 自遮蔽射线追踪 (~100 行)
├── compute_sun_angle_3D.m      # 3D 太阳入射角 (含杆轴夹角) (~40 行)
└── test_truss_static.m         # 验证案例 1 (~60 行)
```

#### 3D Frame (Phase B — ~500 行新代码 + 大量复用 1D)

```
matlab_code/frame/
├── frame_solver.m              # 框架 TIV 求解主函数 (~120 行)
├── assemble_frame_3D.m         # 3D 梁单元 12×12 组装 + 坐标旋转 (~100 行)
├── frame_3d_rotation.m         # 3D 旋转矩阵 R(θx,θy,θz) + T12 构造 (~60 行)
├── compute_frame_thermal.m     # 3D 热弯矩+轴向力 → 12 分量节点力 (~80 行)
├── solve_frame_temperature.m   # 复用 1D Fourier FEM + 3D 角度计算 (~100 行)
└── test_frame_L_shape.m        # 验证案例 4 (~80 行)
```

### 10.4 可复用度估算

| 模块 | 总代码量 | 可复用 | 需重写 | 复用率 |
|------|----------|--------|--------|--------|
| 3D Truss 求解器 | ~600 行 | ~150 行 | ~450 行 | 25% |
| 3D Frame 求解器 | ~540 行 | ~250 行 | ~290 行 | 46% |
| 后处理/验证 | ~200 行 | ~150 行 | ~50 行 | 75% |
| **总计** | **~1340 行** | **~550 行** | **~790 行** | **41%** |

**框架比桁架复用度更高** — 因为框架的梁单元与一维 `assemble_stiffmass` 几乎完全相同, 只需添加 3D 坐标旋转。桁架虽然单元更简单, 但自遮蔽算法是全新的。

---

## 11. 总结

| 设计决策 | 选择 | 理由 |
|----------|------|------|
| 实现顺序 | Truss → Frame | 桁架更简单 (3 DOF, 无弯矩) |
| 杆件温度 | 独立 1D 传导 (Truss) / Fourier FEM (Frame) | Truss 铰接不传热, Frame 与一维一致 |
| 自遮蔽 | 简化射线追踪 (Phase A) → 投影法 (Phase B) | 参考文献[时志奇2022] |
| 太阳方向 | 3D ECI 向量 | 航天工程标准 |
| 地影 | 在 `compute_heat_flux_profile` 外包装轨道模型 | 保持模块独立 |
| 矩阵存储 | sparse | 大自由度系统的必要条件 |
| 验证 | 5 个递进案例 (简单→复杂) | 从单杆→L 形→Bennett 桁架 |
| 总新代码量 | ~1340 行 (Truss ~600 + Frame ~540 + 共享 ~200) | — |
| 可复用率 | ~41% | 热流/Newmark/DAF/FFT/Boley 全复用 |

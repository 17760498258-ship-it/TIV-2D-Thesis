# CLAUDE.md — TIV 大型空间结构热致振动分析项目

## 项目概述

本项目是 **大型空间结构热致振动（Thermally Induced Vibration, TIV）分析** MATLAB 项目，研究太阳热流作用下柔性空间杆件/梁结构的热-动力学耦合响应。核心物理问题：太阳辐射加热产生截面温差→热弯矩→激发结构振动。

**参考文献：**
- 沈振兴, 胡更开. 大型航天器结构的热致振动研究. 载人航天, 2016
- 范超. 大型空间结构热致动态响应机理及试验方法研究. 博士论文, 2020
- Boley B A. Approximate analyses of thermally induced vibrations. J Appl Mech, 1972
- Graham J D. Solar induced bending vibrations. AIAA J, 1970
- Wang et al. (2022) Acta Astronautica 192:341
- 张军徽. 空间结构热致响应主动控制. 清华大学, 2013

---

## 项目结构

```
TIV_manuscript_Code/
├── matlab_code/                                    # 核心 MATLAB 代码
│   ├── ThermalResponseAnalysisSystem_v20.m         # 主程序（GUI + 全部回调，~4225 行）
│   ├── performThermalAnalysis_Enhanced.m           # 核心 FEM 求解器（热-结构耦合/非耦合）
│   ├── daf_alpha_improved_v20.m                    # DAF-α 工程准则解析计算模块（独立可调用）
│   ├── displayDAFAlphaResults_v201.m               # DAF-α 结果显示（旧版，已被主程序内嵌版替代）
│   ├── displayFrequencyDomainAnalysis.m            # 频域能量分析独立显示模块
│   └── untitled.m                                  # 占位空文件
├── run_validation.m                                # 手稿 Table 10 数值验证脚本（命令行）
├── run_validation_v2.m                             # 深度诊断脚本（耦合vs非耦合、τ_r 影响）
├── manuscript/                                     # 手稿 .docx 文件
├── data/                                           # 数据目录
├── figure/                                         # 图目录
├── manuscript_text.txt / manuscript_text5.txt       # 提取的手稿文本
└── tmp_docx/                                       # 手稿 .docx 解压的 XML 内容
```

## 核心架构

### 求解器模块化分层

```
ThermalResponseAnalysisSystem_v20 (GUI 层)
  └─ performThermalAnalysis_Enhanced (调度层)
       ├─ vibration_analysis_module()    # 热致振动分析
       ├─ deformation_analysis_module()  # 热变形分析（准静态）
       └─ flutter_analysis_module()      # 热颤振分析
```

### 关键物理概念（必须严格区分）

| 概念 | 英文 | 定义 |
|------|------|------|
| 稳态热挠度 | Steady thermal deflection / Quasi-static displacement | $u_{qs} = K^{-1} \cdot P_{thermal}(t)$，每个时刻静力平衡解 |
| 动态振动振幅 | Dynamic vibration amplitude | 总位移减去准静态位移后的峰-峰值/2 |
| 最大总位移 | Max total displacement | $\max|u_{total}(t)|$ |
| DAF | Dynamic Amplification Factor | $DAF = u_{max} / u_{static}$（分母定义需与手稿一致） |
| Boley 数 | Boley number | $B = \omega_1 \cdot \tau_T$，衡量热响应相对振动周期的快慢 |
| 热特征时间 | Thermal characteristic time | $\tau_{th} = \rho c R^2 / k$（经典定义） |

---

## 项目规则（必须遵守）

### 1. 范围限定
- **当前阶段只优化已有的一维/梁结构热致振动代码**，不直接实现二维/三维完整功能。
- 所有现有代码均基于 Euler-Bernoulli 梁单元（6 DOF/节点）的一维杆件模型。
- 默认几何参数（L=5.91m, d=0.02184m, t=0.000235m）和材料参数（不锈钢: E=193GPa, ρ=7010kg/m³）来自手稿，不可随意修改。

### 2. 核心物理模型保护
- **不允许随意改变核心物理模型、公式和默认参数**，除非发现明确的公式、单位或实现错误。
- 核心物理公式包括但不限于：
  - 截面温差控制方程（Boley 理论）
  - 热弯矩计算 $M_{th} = E A \alpha \cdot T_c \cdot d/2$
  - 热特征时间 $\tau_{th} = \rho c R^2 / k$
  - DAF 公式 $DAF = 1 + 1/\sqrt{1 + B^2}$
  - 频谱衰减因子 f(α) 公式（线性 sinc、正弦共振、指数零阶近似）
  - Boley 准则和 Graham 准则
- 如果确实发现错误，必须先引用文献或推导过程证明，经确认后再修改。

### 3. 修改流程
- **所有修改必须先说明原因，再修改文件。**
- 修改原因应包括：(a) 当前问题是什么 (b) 为什么是错误的 (c) 修正依据（文献/公式/逻辑）。
- 修改后必须更新相关注释，标注修改日期和版本号。

### 4. 验证要求
- **每次代码修改后，必须通过 MATLAB MCP 运行验证脚本。**
- 首选运行 `run_validation.m`（手稿 Table 10 复现），必要时运行 `run_validation_v2.m`（深度诊断）。
- 验证通过标准：
  - `run_validation.m` 无错误运行完成
  - 四类模型（阶跃/线性/正弦/指数）均正常输出
  - 准静态位移 ≈ 223—224 mm，DAF 数量级正确
  - 基频 f₁ ≈ 0.0567 Hz

### 5. 开发优先级
1. **最高优先级**：核心计算函数可运行（`performThermalAnalysis_Enhanced` 及子模块）
2. **中等优先级**：GUI 优化（界面布局、交互体验）
3. **最低优先级**：绘图美化与数据导出

### 6. 位移概念规范
- 代码中必须明确区分三种位移概念，变量命名遵循：
  - `qs_*` → 准静态/稳态热挠度
  - `dyn_*` / `vib_*` → 动态振动振幅
  - `total_*` / `max_disp` → 总位移
- 日志输出和图表标题中必须标注位移类型，不可混用。
- DAF 计算的分母定义必须明确（是 $u_{static}$ 还是 $u_{qs}$），与手稿定义保持一致。

### 7. 图表单位规范
所有图像坐标轴标签必须统一使用标准单位制：

| 物理量 | 单位 | 标签格式 |
|--------|------|----------|
| 时间 | s | `Time (s)` 或 `Time $t$ (s)` |
| 位移 | mm | `Displacement (mm)` 或 `Tip Displacement $u$ (mm)` |
| 热流 | W/m² | `Heat Flux (W/m²)` 或 `Solar Heat Flux $I$ (W/m²)` |
| 温度 | K | `Temperature (K)` |
| 频率 | Hz | `Frequency (Hz)` 或 `Frequency $f$ (Hz)` |
| 入射角 | ° | `θ (°)` |

- 坐标系内部计算使用 SI 单位（m, Pa, kg, W, K），显示时转换为 mm。
- 不允许混用 m 和 mm——显示给用户的图表必须统一为 mm。

### 8. 二维/三维扩展架构约束
- 后续扩展二维/三维结构（板、壳、膜反射面等）时，**必须采用模块化架构**：
  - 新增独立的单元类型模块（如 `ShellElement.m`、`MembraneElement.m`）
  - 新增独立的求解器模块（如 `ThermalAnalysis2D.m`）
  - 通过统一的参数结构体 `params` 传递，保持接口兼容
- **禁止把二维/三维代码硬塞进现有主程序**（`ThermalResponseAnalysisSystem_v20.m` 或 `performThermalAnalysis_Enhanced.m`）。
- 一维代码应保持独立可运行，不受高维扩展影响。

---

## MATLAB 环境说明

- 验证脚本通过 MATLAB MCP（Model Context Protocol）调用
- 所有 `.m` 文件在 `matlab_code/` 子目录下
- 运行验证前需 `addpath(fullfile(pwd, 'matlab_code'))`
- GUI 模式运行：`ThermalResponseAnalysisSystem_v20`
- 命令行模式运行：`run_validation` 或 `run_validation_v2`

## 常用参数速查

| 参数 | 符号 | 默认值 | 单位 |
|------|------|--------|------|
| 管长 | L | 5.91 | m |
| 截面直径 | d | 0.02184 | m |
| 壁厚 | t | 0.000235 | m |
| 单元数 | ne | 10 | — |
| 末端质量 | Mt | 5 | kg |
| 转动惯量 | Jt | 200 | kg·m² |
| 弹性模量 | E | 193 | GPa |
| 密度 | ρ | 7010 | kg/m³ |
| 泊松比 | ν | 0.3 | — |
| 阻尼系数 | μ | 0.02 | — |
| 比热容 | c | 502 | J/(kg·K) |
| 导热系数 | k | 16.61 | W/(m·K) |
| 热膨胀系数 | α | 1.613×10⁻⁵ | /K |
| 发射率 | ε | 0.13 | — |
| 初始温度 | T₀ | 173 | K |
| 太阳常数 | I_max | 1372 | W/m² |
| 时间步长 | dt | 0.1 | s |
| 总时间 | t_end | 1000 | s |
| 基频 | f₁ | ≈0.0567 | Hz |

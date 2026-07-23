# ThermalResponseAnalysisSystem v26 reviewed

这是基于所提供完整 GUI 主程序重构的 **v26 修订补丁包**。包内包含完整修改后的主代码、11 个重点分析板块的 v26 内核、SCI 图导出器、兼容接口、静态测试和 MATLAB 验收脚本。

## 1. 重要边界

本包不伪造缺失参数，也不把筛查结果冒充瞬态 FEM 或文献复现结果：

- Boley 的 `tau_RSS = sqrt(tau_th^2 + tau_r^2)` 明确标记为工程筛查；
- CFRP 未提供可追溯单层卡时，复合材料结果保持 `NaN / NOT_MODELED`；
- Be-Cu 未提供核验材料卡时保持 `NaN`；
- 水平重力、悬丝补偿缺少支承参数时保持 `NOT_MODELED`；
- 阈值事件只有在用户启用并输入正阈值后才评价；
- 多辐射源板块报告环境入射参考值，不在缺少吸收率时声称为结构吸收热流；
- Hub–Beam 是平面被动模态筛查，不等同于完整六自由度姿态—热—结构时域模型。

**本包未包含原项目的瞬态求解器** `performThermalAnalysis_Enhanced.m` 或 `performThermalAnalysis_Enhanced_v25.m`。原因是当前交付环境没有一份能够确认是用户最新、完整且已验证的瞬态主内核。请将本包合并到原项目根目录，使原瞬态求解器继续被调用。缺少该求解器时，模态/Boley/轨道/重力/灵敏度/CLT/Hub–Beam等静态筛查可运行，分离度量、性能实测、增长率和四热流瞬态对比不能运行。

## 2. 安装

### 方法 A：自动复制并备份

先解压本包，然后在 MATLAB 中执行：

```matlab
cd('<解压后的 TIV_v26_reviewed_patch>')
apply_v26_patch('D:\CC——matlab\TIV_manuscript_Code\matlab_code')
```

安装脚本会在目标项目下建立 `backup_before_v26_时间戳`，不会删除 v21–v25 文件。

### 方法 B：手动合并

把以下内容复制到原项目根目录：

```text
ThermalResponseAnalysisSystem_v26_reviewed.m
run_v26.m
tiv_startup_v26.m
apply_v26_patch.m
src_v26/
tests_v26/
docs/
```

不要删除原来的瞬态求解器和原始数据文件。

## 3. 启动和测试

在干净 MATLAB 会话中：

```matlab
restoredefaultpath
rehash toolboxcache
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code')

audit = tiv_startup_v26;
R = run_v26('tests');
C = run_v26('code-analyzer');
run_v26('gui');
```

也可直接运行：

```matlab
ThermalResponseAnalysisSystem_v26_reviewed
```

## 4. 已重构板块

| 板块 | v26 主内核 | 结果级别 |
|---|---|---|
| Boley 参数 | `compute_boley_scan_v26` | 时间尺度筛查；FEM DAF 保持 NaN |
| 材料属性 | `compute_material_analysis_v26` | 可追溯属性审计 |
| 轨道对比 | `compute_orbit_comparison_v26` | Source 与有限太阳 beta=0 几何审计分离 |
| 重力修正 | `compute_gravity_correction_v26` | 轴向预应力模态筛查 |
| 分离度量 | `compute_separation_comparison_v26` | 严格 `u=u_qs+u_dyn` 与有符号交叉项 |
| 参数灵敏度 | `compute_boley_sensitivity_v26` | 对数中心灵敏度与多扰动收敛 |
| 计算性能 | `compute_performance_benchmark_v26` | 实际墙钟时间与求解器返回步长 |
| 增长率/事件 | `compute_growth_event_v26` | 物理动态包络拟合与右删失语义 |
| 多辐射源 | `compute_multi_radiation_v26` | 环境入射源审计；不重复吸收 |
| 复合材料 | `compute_composite_clt_v26` | 完整 ABD；缺单层卡不计算 |
| Hub–Beam | `compute_hub_beam_sweep_v26` | MAC 连续跟踪、能量闭合、残差检查 |

## 5. SCI 图输出

每个 v26 板块调用对应 `plot_*_sci_v26.m`，输出到：

```text
results_v26/<module>/
```

每张图同时导出：

- 矢量 PDF；
- 600 dpi TIFF；
- 600 dpi PNG；
- 原始结果 CSV。

统一使用 Times New Roman、白底、内向刻度和紧凑布局。类别数据以点图显示，避免不适当的柱状图或把离散类别连接成连续曲线。

## 6. 关键输入要求

### 复合材料

科学计算必须提供：

```matlab
ply = struct( ...
    'E1', ..., 'E2', ..., 'G12', ..., 'nu12', ..., ...
    'alpha1', ..., 'alpha2', ..., 'alpha12', ..., ...
    'source', '文献或试验来源', ...
    'verified', true);
result = compute_composite_clt_v26(struct('ply',ply));
```

### 多辐射源瞬态边界

若调用 `compute_heat_flux_profile` 并启用多辐射源，应提供已吸收的边界热流：

```matlab
params.use_multi_radiation = true;
params.earth_ir_boundary_flux = ...;
params.albedo_boundary_flux = ...;
```

或者提供轨道预设及吸收率：

```matlab
params.orbit_preset = 'LEO';
params.alpha_ir = ...;
params.alpha_albedo = ...;
```

### 事件阈值

```matlab
options.event_enabled = true;
options.Acrit_mm = 5.0;  % 必须来自工程容限、试验定义或文献
```

## 7. 发表前必须完成

请按 `docs/MATLAB_VALIDATION_REQUIRED_v26.md` 依次完成依赖审计、Code Analyzer、模态残差、时间步收敛、网格收敛、文献算例复现和 SCI 图人工核验。当前交付只完成源码静态解析和独立公式复核，不能替代 MATLAB 实机执行。

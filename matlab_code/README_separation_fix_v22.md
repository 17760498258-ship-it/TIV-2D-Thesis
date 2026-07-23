# v22 动静态分离模块修正版

## 提供的文件

1. `compute_separation_metrics.m`  
   完整、自包含的分离度量函数，不再依赖缺失的 `compute_separation_metrics_v21`。

2. `separationMetricsCallback_v22.m`  
   用于替换主 GUI 中原有 `separationMetricsCallback` 的完整代码块。

3. `patch_separation_module_v22.m`  
   自动读取当前主程序，替换回调、修正图题和表头，并生成新的完整主程序：
   `ThermalResponseAnalysisSystem_v22_separation_fixed.m`。

4. `test_compute_separation_metrics.m`  
   合成信号测试，验证：混合响应、纯静态、纯动态及异常数据处理。

## 安装步骤

将上述四个 `.m` 文件复制到当前 MATLAB 主程序所在目录。把补充文件原来的
`compute_separation_metrics(1).m` 移出 MATLAB 路径，避免同名冲突。

在 MATLAB 命令窗口执行：

```matlab
clear functions
rehash
which compute_separation_metrics -all
```

确认只加载新的：

```text
...\compute_separation_metrics.m
```

先运行单元测试：

```matlab
results = test_compute_separation_metrics();
```

然后生成完整的修正版主程序：

```matlab
patch_separation_module_v22('ThermalResponseAnalysisSystem_v21_verified.m');
```

启动新版本：

```matlab
ThermalResponseAnalysisSystem_v22_separation_fixed
```

## 修复逻辑

- 原补充函数在 `disp_sq_dynamic_fraction` 为 NaN 时，强制输出 `0%动态、100%静态`，会把无效结果伪装成静态结果。
- 新函数遇到无效结果返回 NaN 和 `metric_valid=false`。
- GUI 回调捕获真实错误并显示“计算失败/指标无效”。
- 图(c)改称“位移均方贡献”，不再误称机械能。
- 主图使用瞬态窗口，同时在表格中给出稳态动态占比。
- 瞬态窗口覆盖热流上升过程及其后5个结构周期；稳态窗口使用记录末端最后5个结构周期。

## 重要限制

这次交付针对“图(c)四种热流全为静态”的直接故障及分离指标定义进行修复。
它没有同时重构重力修正、全局灵敏度、真实自适应步长、完整CLT或Hub-Beam模型。
这些模块仍应按此前审查结论分阶段整改。

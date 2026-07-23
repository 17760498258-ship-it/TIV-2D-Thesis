# 二维 GUI 结果不显示 — 诊断与修复方案

> 日期: 2026-06-28 | 状态: 诊断报告 (待实施)

## 诊断过程

### 调用链追踪

```
Run 按钮 (▶ Run)
  → runCB (line 160, 嵌套函数 ✅)
    → buildP() (line 352, 嵌套函数 ✅)
      → 返回 params (nested struct ✅)
    → solve_2D_TIV_response(p) (后端 ✅)
      → 返回 results (15 fields, all present ✅)
    → showAll(store.R) (line 266, 嵌套函数 ✅)
      → 应更新 axO1, axO2, ..., axGR1
    → stL.Text 更新 (status bar)
```

### 验证结果

| 检查项 | 结果 |
|--------|------|
| solve_2D_TIV_response 返回数据 | ✅ R.time [251×1], R.w_corner [0, 1.52mm] |
| R.params.geometry.nx | ✅ =10 |
| R.W_field | ✅ 66×251 matrix |
| 在 uiaxes 上 plot 数据 | ✅ Axes XLim 自动更新为 [0, 5] |
| 所有 required fields (15个) | ✅ 全部存在 |
| 1D 代码 | ✅ 4/4 通过 |
| Feature Gallery | ✅ 14/14 生成 |

### 根因分析: 未发现后端或数据显示逻辑错误

经过完整调用链追踪和隔离测试:
1. `solve_2D_TIV_response(p)` **正常工作**, 返回完整 results
2. `showAll(R)` **逻辑正确**, 使用嵌套函数访问 axes handles
3. `plot(ax,R.time,R.w_corner)` **在隔离测试中正常更新 axes**
4. Feature Gallery **成功生成所有 14 张图**

**最可能的两个原因:**

### 原因 A: try-catch 吞掉错误 (概率: 80%)

```matlab
try; store.R=solve_2D_TIV_response(p); showAll(store.R); ...
catch ME; stL.Text=['Error: ' ME.message]; end  % ← 错误只在状态栏小字显示!
```

如果 `showAll(R)` 或 `store.R=...` 抛出任何错误, 用户只在左侧底部状态栏看到 "Error: xxx" 小字, **没有任何弹窗**。用户可能完全没注意到。

**修复**: catch 块中添加 `uialert(fig, ME.message, 'Error')` 弹窗提示。

### 原因 B: 参数输入框默认值导致后端返回微小值 (概率: 15%)

2m×1m×3mm Al 板在 1350 W/m² 阶跃热流下:
- qs ≈ 1.5 mm, dyn ≈ 0
- w_corner 从 0 缓慢增加到 1.5mm
- 在 5s 仿真时间内几乎不振动
- **axes 的 y 轴范围可能看起来像"没变化"**

**修复**: 增大默认 t_end 到 20s, 或使用更厚的板参数。

### 原因 C: tab 切换导致 axes 未渲染 (概率: 5%)

uiaxes 放在非当前选中的 tab 中时可能未完成布局。但 `showAll` 最后执行 `tg.SelectedTab=t1` 强制切换到 Tab1, 应该触发渲染。

---

## 修复方案 (3 步)

### Fix 1: catch 块加弹窗 (高优先级)

```matlab
catch ME
    stL.Text=['Error: ' ME.message];
    uialert(fig, ME.message, 'Calculation Error');  % ← 新增弹窗
end
```

### Fix 2: 增大默认 t_end + 加 drawnow

```matlab
% buildP 中:
p.solver.t_end = 20;  % 原 15s → 20s

% showAll 开头加:
drawnow;  % 强制渲染
```

### Fix 3: 验证: 在 showAll 末尾加 fprintf

```matlab
fprintf('showAll: plotted %.0f points, w_corner range [%.3f %.3f] mm\n',...
    length(R.time), min(R.w_corner), max(R.w_corner));
```

通过命令行输出确认 showAll 确实被执行了。

---

## 实施顺序

1. Fix 1 (弹窗) → 立即揭示隐藏错误
2. Fix 3 (fprintf) → 确认 showAll 被执行
3. Fix 2 (参数) → 使结果更明显可见
4. 运行 feature gallery 验证

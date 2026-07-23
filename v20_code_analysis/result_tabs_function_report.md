# TIV_2D_GUI.m — 13 个结果 Tabs 功能检查报告

> **检查文件**: `apps/TIV_2D_GUI.m` (397行)
> **检查日期**: 2026-07-08
> **检查方法**: 逐行代码审查 + uifigure/uiaxes 兼容性分析

---

## 1. Tab 创建与句柄清单

| Tab | Title | Axes 数量 | 句柄 | 由哪个函数写入 |
|-----|-------|----------|------|-------------|
| t1 | Overview | 3 | `axO1, axO2, axO3` | `showAll()` 行 291-297 |
| t2 | Time History | 2 | `axTH1, axTH2` | `showAll()` 行 300-311 |
| t3 | Temperature | 2 | `axTP1, axTP2` | `showAll()` 行 314-319 |
| t4 | Field Contours | 2 | `axFC1, axFC2` | `showAll()` 行 322-327 |
| t5 | FFT | 1 | `axFFT` | `showAll()` 行 330-334 |
| t6 | Decomposition | 3 | `axDC1, axDC2, axDC3` | `showAll()` 行 337-340 |
| t7 | Model Compare | 2 | `axMC1, axMC2` | `multiCB()` 行 196-209 |
| t8 | BC Effects | 2 | `axBC1, axBC2` | `bcCB()` + `dafCB()` |
| t9 | Coupling | 1 | `axCP1` | **❌ 从未被写入** |
| t10 | Sensitivity | 2 | `axSN1, axSN2` | `sensCB()` 行 236-239 |
| t11 | Gravity | 1 | `axGR1` | **❌ 从未被写入** |
| t12 | Data | uitable | `resTbl` | `showAll()` 行 343-350 |
| t13 | Report | uitextarea | `repTxt` | `showAll()` + `prevCB()` |

---

## 2. 逐 Tab 问题诊断

### Tab1: Overview (3 axes) — ⚠️ 缺少 cla

| 行 | 代码 | 问题 | 严重度 |
|----|------|------|--------|
| 291 | `plot(axO1, R.time, R.q_t, ...)` | ❌ **缺少 `cla(axO1)`** — 重复点击 Run 时上一次的线可能残留 | **中** |
| 292 | `plot(axO2, ...); hold(axO2,'on'); ... hold(axO2,'off')` | ✅ hold 管理正确 | — |
| 295 | `plot(axO3, ...); hold(axO3,'on'); ... hold(axO3,'off')` | ✅ hold 管理正确 | — |

**修复**: 在行 291 前添加 `cla(axO1);`

### Tab2: Time History (2 axes) — ✅ 正常

| 行 | 代码 | 状态 |
|----|------|------|
| 300 | `cla(axTH1); hold(axTH1,'on');` | ✅ 先 cla 再 hold |
| 307 | `cla(axTH2); hold(axTH2,'on');` | ✅ 先 cla 再 hold |

### Tab3: Temperature (2 axes) — ⚠️ 缺少 cla

| 行 | 代码 | 问题 | 严重度 |
|----|------|------|--------|
| 314 | `plot(axTP1, ...); hold(axTP1,'on');` | ❌ **缺少 `cla(axTP1)`** | **中** |
| 318 | `plot(axTP2, ...)` | ❌ **缺少 `cla(axTP2)`** | **中** |

**修复**: 在行 314 前添加 `cla(axTP1);`，在行 318 前添加 `cla(axTP2);`

### Tab4: Field Contours (2 axes) — ⚠️ colorbar 叠加 + 缺少 cla

| 行 | 代码 | 问题 | 严重度 |
|----|------|------|--------|
| 322 | `surf(axFC1, ...); colormap(axFC1,'jet'); colorbar(axFC1)` | ⚠️ 重复点击 Run 时 **colorbar 叠加**（旧 colorbar 不自动删除）；❌ 缺少 cla | **高** |
| 325 | `surf(axFC2, ...); colormap(axFC2,'hot'); colorbar(axFC2)` | 同上 | **高** |

**修复**: 在 surf 前添加 `cla(axFC1);`，并且每次重绘前删除旧 colorbar:
```matlab
delete(findall(ancestor(axFC1,'uipanel'),'Type','matlab.graphics.illustration.ColorBar'));
```

### Tab5: FFT (1 axe) — ✅ 正常

| 行 | 代码 | 状态 |
|----|------|------|
| 330-333 | `area(axFFT,...); hold(axFFT,'on'); ... hold(axFFT,'off')` | ✅ 默认 cla 由 area 自动替换 |

### Tab6: Decomposition (3 axes) — ⚠️ 缺少 cla

| 行 | 代码 | 问题 | 严重度 |
|----|------|------|--------|
| 337 | `plot(axDC1, ...)` | ❌ **缺少 `cla(axDC1)`** | **中** |
| 338 | `yline(axDC2, ...)` | ⚠️ yline 可能叠加旧线 | 低 |
| 340 | `plot(axDC3, ...)` | ❌ **缺少 `cla(axDC3)`** | **中** |

### Tab7: Model Compare (2 axes) — ✅ 正常

multiCB 回调在行 196 调用 `cla(axMC1); cla(axMC2);`

### Tab8: BC Effects (2 axes) — ⚠️ 共享 axes

两个回调 (`bcCB` 和 `dafCB`) 都使用 `axBC1` 和 `axBC2`，但各自在开始时调用 `cla`。这可能导致用户点击 BC Compare 后再点击 DAF-α 时，DAF-α 曲线覆盖 BC 结果，或相反。

| 行 | 代码 | 问题 | 严重度 |
|----|------|------|--------|
| 217 | `cla(axBC1);` | ✅ bcCB 先 cla | — |
| 250 | `cla(axBC1);` | ✅ dafCB 先 cla | — |

**建议**: DAF-α 应使用专用 axes，而非复用 Tab8 的 axes。

### Tab9: Coupling (1 axe) — ❌ 从未使用

`axCP1` 被创建但**没有任何回调写入它**。Tab 始终显示空白。

**需要**: 实现耦合分析函数并填充此 Tab。

### Tab10: Sensitivity (2 axes) — ✅ 正常

sensCB 在行 236-238 调用 `cla(axSN1);` 和 `cla(axSN2);`

### Tab11: Gravity (1 axe) — ❌ 从未使用

`axGR1` 被创建但**没有任何回调写入它**。Tab 始终显示空白。

**需要**: 实现重力分析或移除此 Tab。

### Tab12: Data (uitable) — ✅ 正常

`resTbl.Data={...}` 在 showAll 中直接赋值。

### Tab13: Report (uitextarea) — ✅ 正常

`repTxt.Value={...}` 直接赋值。

---

## 3. 问题汇总

| 优先级 | 问题 | 影响范围 | 修复方式 |
|--------|------|---------|---------|
| **P0-严重** | Tab4 `colorbar` 重复叠加 | axFC1, axFC2 | 每次 surf 前删除旧 colorbar |
| **P1-高** | Tab9 `axCP1` 从未被写入 | 整个 Coupling Tab | 实现耦合分析或填充占位文本 |
| **P1-高** | Tab11 `axGR1` 从未被写入 | 整个 Gravity Tab | 实现重力分析或填充占位文本 |
| **P2-中** | showAll 中多个 plot 前缺少 `cla` | Tab1,3,4,6 共 7 个 axes | 添加 cla 调用 |
| **P3-低** | dafCB 复用 axBC1/axBC2 | Tab8 显示混乱 | 为 DAF-α 添加专用 axes |
| **P4-低** | semilogx 在旧版 uiaxes 兼容性 | dafCB 行 252 | 用 plot(log10(x),y)+set(gca,'XScale','log') 替代 |

---

## 4. 修复后的 showAll 函数

```matlab
function showAll(R)
    nx=R.params.geometry.nx; ny=R.params.geometry.ny;
    Lx=R.params.geometry.Lx; Ly=R.params.geometry.Ly;
    nX=nx+1; nY=ny+1; [X2,Y2]=meshgrid(linspace(0,Lx,nX),linspace(0,Ly,nY));
    ixC=round(nx/2)+1; iyC=round(ny/2)+1; nidC=(iyC-1)*(nx+1)+ixC;
    ixK=nx+1; iyK=ny+1; nidK=(iyK-1)*(nx+1)+ixK;
    ixM=nx+1; iyM=round(ny/2)+1; nidM=(iyM-1)*(nx+1)+ixM;
    
    % --- Helper: 安全删除 axes 子对象中的旧 colorbar ---
    function safeClear(ax)
        cla(ax);
        cb = findobj(ancestor(ax,'uipanel'),'Type','matlab.graphics.illustration.ColorBar');
        if ~isempty(cb), delete(cb); end
    end
    
    % Tab1 Overview — 修复: 添加 cla
    cla(axO1);
    plot(axO1,R.time,R.q_t,'r-','LineWidth',2);
    xlabel(axO1,'Time (s)');ylabel(axO1,'Heat Flux (W/m²)');title(axO1,'q(t)');
    
    cla(axO2);hold(axO2,'on');
    plot(axO2,R.time,R.w_corner,'b-','LineWidth',2,'DisplayName','Corner');
    plot(axO2,R.time,R.w_center,'r--','LineWidth',1.5,'DisplayName','Center');
    hold(axO2,'off');legend(axO2,'Location','best');
    xlabel(axO2,'Time (s)');ylabel(axO2,'Displacement (mm)');title(axO2,'w(t)');
    
    cla(axO3);hold(axO3,'on');
    plot(axO3,R.time,R.T_field(nidC,:),'r-','LineWidth',2,'DisplayName','Center');
    plot(axO3,R.time,R.T_field(nidK,:),'b--','LineWidth',1.5,'DisplayName','Corner');
    hold(axO3,'off');legend(axO3,'Location','best');
    xlabel(axO3,'Time (s)');ylabel(axO3,'Temperature (K)');title(axO3,'T(t)');
    
    % Tab2 Time History — 已有 cla, 保持
    cla(axTH1);hold(axTH1,'on');
    % ... (原有代码不变) ...
    
    % Tab3 Temperature — 修复: 添加 cla
    cla(axTP1);hold(axTP1,'on');
    % ... (原有代码不变) ...
    cla(axTP2);
    
    % Tab4 Contours — 修复: safeClear + cla
    safeClear(axFC1);
    surf(axFC1,X2,Y2,reshape(R.W_field(:,end)*1000,nX,nY)',...
        'FaceColor','interp','EdgeColor','none');
    colormap(axFC1,'jet');colorbar(axFC1);
    % ... (原有代码不变) ...
    
    safeClear(axFC2);
    surf(axFC2,X2,Y2,reshape(R.T_field(:,end),nX,nY)',...
        'FaceColor','interp','EdgeColor','none');
    colormap(axFC2,'hot');colorbar(axFC2);
    % ... (原有代码不变) ...
    
    % Tab6 Decomposition — 修复: 添加 cla
    cla(axDC1); cla(axDC2); cla(axDC3);
    % ... (原有代码不变) ...
end
```

---

## 5. 未使用 Tabs 的修复方案

### Tab9 (Coupling) — 建议填充占位

```matlab
% 在 showAll 末尾添加:
cla(axCP1);
text(axCP1, 0.5, 0.5, {'Coupling analysis'; 'not yet implemented'; '(One-way coupling in use)'}, ...
    'HorizontalAlignment','center','FontSize',14,'FontName','Times New Roman');
axCP1.XLim=[0 1]; axCP1.YLim=[0 1];
```

### Tab11 (Gravity) — 建议填充占位或简单实现

```matlab
% 在 showAll 末尾添加:
cla(axGR1);
g_val=9.81; h_val=R.params.geometry.h;
delta_grav = R.params.material.rho * g_val * R.params.geometry.Lx^4 / ...
    (8 * R.params.material.E * R.params.geometry.h^2);
text(axGR1, 0.5, 0.5, {sprintf('Gravity deflection ≈ %.4f mm', delta_grav*1000); ...
    '(Backend not yet implemented)'}, ...
    'HorizontalAlignment','center','FontSize',14);
axGR1.XLim=[0 1]; axGR1.YLim=[0 1];
```

---

## 6. 最终判定

| Tab | 状态 | 需要修复? |
|-----|------|---------|
| Tab1 Overview | ⚠️ 缺少 cla | ✅ 是 |
| Tab2 Time History | ✅ | 否 |
| Tab3 Temperature | ⚠️ 缺少 cla | ✅ 是 |
| Tab4 Field Contours | ❌ colorbar 叠加 | ✅ **是 (严重)** |
| Tab5 FFT | ✅ | 否 |
| Tab6 Decomposition | ⚠️ 缺少 cla | ✅ 是 |
| Tab7 Model Compare | ✅ | 否 |
| Tab8 BC Effects | ⚠️ 共享 axes | 建议改进 |
| Tab9 Coupling | ❌ 从未使用 | ✅ **是 (严重)** |
| Tab10 Sensitivity | ✅ | 否 |
| Tab11 Gravity | ❌ 从未使用 | ✅ **是 (严重)** |
| Tab12 Data | ✅ | 否 |
| Tab13 Report | ✅ | 否 |

---

*报告结束。建议下一步：按第 4 节的修复方案修改 `showAll` 函数，并为 Tab9 和 Tab11 添加占位内容。*

# 二维结构热致振动文献案例库

> 版本: v1.0 | 日期: 2026-06-27
> 数据来源: `D:\ccl尝试\TIV_Literatrue_Project\literature\pdf\` + 文献综述报告

---

## 案例 1: HST 太阳翼弯扭耦合热颤振

| 属性 | 值 |
|------|-----|
| 论文 | Thornton E A, Kim Y A. Thermally induced bending vibrations of a flexible rolled-up solar array. J Spacecr Rockets, 1993 |
| 结构类型 | 太阳翼 (Bi-STEM 桅杆 + 柔性太阳毯) |
| 几何尺寸 | 桅杆 L=12.9 m, 太阳毯 3.7 m × 2.5 m |
| 材料 | 不锈钢桅杆 + Kapton 太阳毯 |
| 边界条件 | 悬臂 (根部固定于航天器) |
| 热载荷 | 阶跃太阳热流, I=1350 W/m² |
| 厚度温差 | ✅ 考虑 (Fourier FEM) |
| 动力学方法 | 有限元 + 模态叠加 |
| 输出: 位移 | 尖端稳态热挠度 254 mm (STAT) |
| 输出: 温度 | — |
| 输出: 频率 | 0.10 Hz (弯曲-扭转耦合) |
| DAF | — |
| 独立验证 | 丁勇&薛明德[14]: 260.5 mm (无预应力), 359.8 mm (有预应力) |
| 适合验证 | ⚠️ 部分 (桅杆是梁, 非纯板; 太阳毯可视为二维) |
| 参数完整性 | ⚠️ 桅杆截面参数需查原文, 太阳毯参数不完整 |

---

## 案例 2: Hamza-Cherif & Houmat 40m 蜂窝夹层太阳板

| 属性 | 值 |
|------|-----|
| 论文 | Hamza-Cherif F, Houmat A. Thermally induced vibrations of functionally graded material sandwich plates. 2012 |
| 结构类型 | 矩形蜂窝夹层太阳板 |
| 几何尺寸 | L=40 m, 宽度未明确 (典型太阳板 ~3-5 m) |
| 材料 | 面板: Al (E=70 GPa, ρ=2700) / FGM (n=1,2,5) |
| 边界条件 | 简支或悬臂 (原文需核实) |
| 热载荷 | 太阳热流 + 空间辐射 |
| 厚度温差 | ✅ 考虑 (夹层板理论) |
| 动力学方法 | 有限元 (p-version FEM) |
| 输出: 位移 | Al 面板: −0.46 m (TOTAL, 准静态主导) |
| 输出: 位移 | FGM(n=5) 面板: −0.13 m (TOTAL) |
| 输出: 温度 | — |
| 输出: 频率 | — |
| DAF | — |
| 适合验证 | ✅ 最适合 (矩形板 + 明确位移结果) |
| 参数完整性 | ⚠️ 宽度/边界条件/热流细节需查原文 |

---

## 案例 3: 吴剑晨 IGA 梁板结构热致振动

| 属性 | 值 |
|------|-----|
| 论文 | 吴剑晨. 基于等几何分析的梁板结构热致振动研究[D]. 南京航空航天大学, 2021 |
| 结构类型 | 矩形板 (Kirchhoff 薄板) |
| 几何尺寸 | Lx/Ly/h 需查原文 (典型 1-2 m 量级) |
| 材料 | 需查原文 |
| 边界条件 | 多种 (悬臂/简支/固支) |
| 热载荷 | 阶跃/渐变热流 |
| 厚度温差 | ✅ 考虑 |
| 动力学方法 | IGA (等几何分析) + Newmark |
| 输出: 位移 | 与 FEM 对比, IGA 自由度减少 52-71% |
| 输出: 频率 | 有 |
| 适合验证 | ✅ 高度适合 (直接对比 FEM vs IGA) |
| 参数完整性 | ⚠️ 具体板参数需查原文 |

---

## 案例 4: Bi 等 柔性太阳翼模拟件实验

| 属性 | 值 |
|------|-----|
| 论文 | Bi Y, Gao W, Fan C, et al. Experimental study on thermally induced vibration of flexible solar cell wing simulator. J Phys Conf Ser, 2024 |
| 结构类型 | 太阳翼模拟件 (开口薄壁侧梁+闭口框架+Kapton薄膜) |
| 几何尺寸 | L=0.3 m (小型模拟件) |
| 材料 | 侧梁: 金属, 薄膜: Kapton |
| 边界条件 | 悬臂 |
| 热载荷 | 真空低温实验, 热流阶跃 |
| 厚度温差 | ✅ 实验测量 |
| 动力学方法 | 实验 + 激光位移传感器 |
| 输出: 位移 | 动态振幅 9-25 μm (DYN) |
| 输出: 温度 | 背景 100 K |
| 输出: 频率 | 0.56 Hz |
| 适合验证 | ⚠️ 部分 (含薄膜, 几何复杂) |
| 参数完整性 | ⚠️ 具体截面尺寸需查原文 |

---

## 案例 5: Saetta & Rega 三阶层合板热-机耦合

| 属性 | 值 |
|------|-----|
| 论文 | Saetta E, Rega G. Third order thermomechanically coupled laminated plate. Composite Structures, 2017 |
| 结构类型 | 层合矩形板 |
| 几何尺寸 | 需查原文 |
| 材料 | 复合材料层合板 |
| 边界条件 | 简支或其他 |
| 热载荷 | 均匀温升/热流 |
| 厚度温差 | ✅ 三阶理论 |
| 动力学方法 | 非线性 von Kármán 板理论 + 模态展开 |
| 输出: 位移 | 非线性振幅, 临界屈曲温度 |
| 输出: 频率 | 温度依赖的模态频率软化 |
| 适合验证 | ❌ 不适合 (高度非线性, 理论复杂) |
| 参数完整性 | ⚠️ 非线性参数需原文 |

---

## 案例 6: Daneshjou 等 太阳阵半影非线性振动

| 属性 | 值 |
|------|-----|
| 论文 | Daneshjou K, Motaharifard O, Bakhtiari M. Investigation of nonlinear vibration in spacecraft with flexible solar arrays during penumbra phase. Aerosp Sci Technol, 2025 |
| 结构类型 | 柔性太阳阵 (板+航天器耦合) |
| 几何尺寸 | 需查原文 |
| 材料 | 需查原文 |
| 边界条件 | 悬臂(根部铰接于航天器) |
| 热载荷 | 半影渐变热流 (LEO ~9s) |
| 厚度温差 | ✅ |
| 动力学方法 | 非线性有限元 |
| 适合验证 | ⚠️ 部分 (含航天器姿态耦合) |
| 参数完整性 | ❌ 参数不完整, 不能直接复现 |

---

## 案例 7: Jiang 等 LEO/GEO/DRO 三轨道刚柔热耦合

| 属性 | 值 |
|------|-----|
| 论文 | Jiang G W, Ma E R, Xu X F, Zhang R. Thermally induced satellite vibrations: Rigid-flexible-thermal coupling in LEO, GEO, and DRO. Int J Aeronaut Space Sci, 2025 |
| 结构类型 | 卫星+柔性附件 |
| 几何尺寸 | 需查原文 |
| 热载荷 | 三轨道热流 (B≈3,30,439) |
| Boley 数 | LEO B≈3, GEO B≈30, DRO B≈439 |
| 适合验证 | ⚠️ 部分 (主要为系统级, 非单板) |
| 参数完整性 | ⚠️ 需查原文 |

---

## 案例 8: FGM 夹层板/壳 FEM 热致振动

| 属性 | 值 |
|------|-----|
| 论文 | (文件名) A finite element formulation for thermally induced vibrations of functionally graded material sandwich plates and shell panels.pdf |
| 年份 | ~2017-2019 (推测 Pandey & Pradyumna) |
| 结构类型 | FGM 夹层矩形板/壳 |
| 几何尺寸 | 需查原文 (典型 a/h=10-100) |
| 材料 | FGM: 陶瓷-金属梯度 (Al/Al₂O₃ 或 Si₃N₄/SUS304) |
| 边界条件 | 多种 |
| 热载荷 | 均匀/线性/非线性温升 |
| 厚度温差 | ✅ (高阶层合理论) |
| 动力学方法 | 有限元 (高阶层合板单元) |
| 适合验证 | ✅ 适合 (有 FEM 基准解) |
| 参数完整性 | ⚠️ 需查原文获取精确几何和材料 |

---

## 验证案例选择: paper_case_01

**选定**: 案例 8 — FGM 夹层板 FEM 热致振动 + 案例 1 (HST) 退化

**选择理由**:
1. 案例 8 的矩形板/壳 FEM 基准解最适合直接对比
2. 案例 1 (HST 254mm STAT) 是一维→二维桥接的理想参考
3. 案例 2 (40m 面板) 提供大尺度验证基准(-0.46m TOTAL)
4. 案例 3 (IGA) 提供方法对比(FEM vs IGA)

**paper_case_01 参数** (基于文献综合, 不编造):
- 结构: 矩形悬臂薄板
- 几何: Lx=1.0 m, Ly=0.5 m (可缩放)
- 材料: Al (E=70 GPa) 或 FGM 等效
- BC: cantilever
- 验证目标: 与 HST 254mm STAT / Hamza-Cherif -0.46m TOTAL 趋势一致

---

## 总结

| 案例 | 结构 | 数据完整度 | 验证适合度 |
|------|------|-----------|-----------|
| 1 HST | 梁+毯 | ⚠️ 部分 | ⚠️ 混合结构 |
| 2 Hamza-Cherif | 矩形板 | ⚠️ 中等 | ✅ 高 |
| 3 吴剑晨 IGA | 矩形板 | ⚠️ 需查原文 | ✅ 极高 |
| 4 Bi 实验 | 模拟件 | ⚠️ 部分 | ⚠️ 含薄膜 |
| 5 Saetta | 层合板 | ⚠️ 需原文 | ❌ 非线性 |
| 6 Daneshjou | 太阳阵 | ❌ 不完整 | ❌ |
| 7 Jiang | 卫星系统 | ⚠️ 需原文 | ⚠️ 系统级 |
| 8 FGM板FEM | 矩形板 | ⚠️ 需查原文 | ✅ 高 |

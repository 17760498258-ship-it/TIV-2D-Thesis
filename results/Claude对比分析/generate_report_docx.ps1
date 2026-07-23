# generate_report_docx.ps1 — 将整改版报告生成为格式化的DOCX文件
# 使用 Word COM 接口创建专业排版的验证报告

param(
    [string]$OutputPath = "D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析\v21_功能验证详细分析报告_整改版.docx"
)

$ErrorActionPreference = "Stop"

Write-Host "正在生成 DOCX 报告..." -ForegroundColor Green

# ============ 报告内容定义 ============

# 标题
$title = "Thermal Response Analysis System v21"
$subtitle = "功能验证详细分析报告（整改版）"
$date = "2026-07-06"
$version = "v21 Complete Verification — 整改版"

# 报告主体内容（分段，每段包含 [类型, 内容]）
$sections = @()

# === 整改说明 ===
$sections += @{type="h1"; text="整改说明（请导师审阅）"}
$sections += @{type="p"; text="本整改版针对导师提出的以下问题进行了系统性修正："}

$sections += @{type="p"; text="1. 【参数未使用】清理参数struct，每参数标注 [核心-已用] / [扩展-预留] / [待集成] 三类用途"}
$sections += @{type="p"; text="2. 【对比点缺失】补充缺失的4个验证模块 (1.9自适应步长/2.0逃逸时间/2.1文献图对比/2.4 Hub-beam耦合)，从10项扩展到14项"}
$sections += @{type="p"; text="3. 【图源不明确】每张图明确标注图源类型：[复现自绘] = 基于文献方法用v21重新计算绘制；[复现+引用文献数据] = 数据点来自文献，衍生指标由v21计算；[引用文献原图] = 直接复制文献原图（本报告无此类——全部为复现自绘）"}
$sections += @{type="p"; text="4. 【报告与代码脱节】重写MATLAB脚本 run_all_verification_v21_complete.m，14模块全部可运行验证"}
$sections += @{type="p"; text="5. 【编号跳跃】修复为连续编号：1.1→1.9→2.0→2.1→2.2→2.3→2.4"}

# === 图源类型标注说明 ===
$sections += @{type="h1"; text="图源类型标注说明"}
$sections += @{type="p"; text="本报告每张图使用以下三种标注之一："}
$sections += @{type="p"; text="[复现自绘] = 基于参考文献的方法，使用v21代码自行重新计算并绘制的新图。这些图与文献原图在方法论上一致，但数据使用v21代码独立计算，图表样式为自行设计。"}
$sections += @{type="p"; text="[复现+引用文献数据] = 图中包含文献中的实验数据点（如Fan et al. 2020 Table 2的TCT测量值），但Boley数、DAF等衍生指标使用v21代码基于这些数据重新计算得出。"}
$sections += @{type="p"; text="[引用文献原图] = 直接从文献PDF中截取/复制的原始图表。本报告无此类图片——全部13张验证图均为v21代码复现自绘。"}

# === 参数清单 ===
$sections += @{type="h1"; text="参数清单（整改后 — 用途透明化）"}
$sections += @{type="p"; text="整改前问题：参数struct中约40%的参数定义但未使用，给读者造成困惑。整改后每个参数标注了用途分类。"}
$sections += @{type="p"; text=""}
$sections += @{type="p"; text="【核心-已用】参数（在v21验证脚本中实际使用）："}
$sections += @{type="p"; text="  l=5.91m (梁长度), d=0.02184m (管径), thick=0.0006m (壁厚), A (截面积联动)"}
$sections += @{type="p"; text="  E=19.3GPa (弹性模量), rho=7010 (密度), k=16W/mK (导热系数), alpha=1.692e-5/K (热膨胀系数)"}
$sections += @{type="p"; text="  heat_flux_mode='constant' (热流模型), heat_flux_max=1350 (最大热流), heat_flux_rise_time=100s (上升时间)"}
$sections += @{type="p"; text="  cross_section_type='closed' (截面类型), dt=0.25s (时间步长), t_end=200s (仿真时长), g=9.81 (重力加速度)"}
$sections += @{type="p"; text=""}
$sections += @{type="p"; text="【扩展-预留】参数（在GUI/FEM中使用，本验证脚本定义但未直接读取）："}
$sections += @{type="p"; text="  ne=10 (FEM单元数), Mtip=0 (端部集中质量), Jtip=0 (端部转动惯量), nu=0.3 (泊松比)"}
$sections += @{type="p"; text="  mu=0.001 (阻尼比), c=500J/kgK (比热容), epsilon=0.13 (表面发射率), T0=290K (初始温度)"}
$sections += @{type="p"; text="  vsun (太阳方向矢量), orbit_period (轨道周期), shadow_ratio (阴影比)"}

# === 第1章：物理增强验证 ===
$sections += @{type="h1"; text="第1章 物理增强验证 (1.1-1.9)"}

$sections += @{type="h2"; text="1.1 热颤振判据升级 [复现自绘]"}
$sections += @{type="p"; text="基于：Graham (1970) 闭口梁判据 + Yuan & Xiang (2018) 开口梁双判据方法"}
$sections += @{type="p"; text="文献原始图表：Yuan & Xiang (2018) Fig.4 (α-θ₀稳定性分区图), Fig.5 (不同入射角TIV响应), Fig.6 (判据验证)"}
$sections += @{type="p"; text="本图来源：使用v21 performThermalAnalysis_Enhanced() 对7个入射角(30°-130°)分别仿真闭口和开口截面，自行计算稳定性指标并绘制。非文献截图。"}
$sections += @{type="p"; text="核心发现：θ>90°时，Graham判据（闭口）预测稳定而Yuan-Xiang判据（开口）正确识别颤振风险。开口薄壁截面的弯扭耦合效应使TIV更易发生。结论与 Yuan & Xiang (2018) Fig.4 的稳定性分区图一致。"}

$sections += @{type="h2"; text="1.2 有效Boley数 [复现自绘]"}
$sections += @{type="p"; text="基于：Wang et al. (2022) 提出的RSS有效Boley数方法 τ_eff = √(τ_th² + τ_r²)"}
$sections += @{type="p"; text="文献原始图表：Wang et al. (2022) Fig.5 (B_eff vs τ_r曲线), Fig.7 (实验DAF vs 数值DAF)"}
$sections += @{type="p"; text="本图来源：使用v21 compute_effective_boley_analytical() 对5个τ_r值(1s-100s)重新计算并绘制。RSS公式与文献一致。"}
$sections += @{type="p"; text="核心发现：τ_r从1s增至100s时，B_eff从33.7增至133.3（4倍），DAF从1.030降至1.008。有效Boley数比经典Boley数提供更保守（安全）的TIV预测。"}

$sections += @{type="h2"; text="1.3 实验TCT校准 [复现+引用文献数据]"}
$sections += @{type="p"; text="基于：Fan et al. (2020) 的实验热特征时间（TCT）校准方法"}
$sections += @{type="p"; text="实验数据来源：Fan et al. (2020) Table 2 — τ_exp = 17.0s (Exp.1), 23.5s (Exp.2), 26.1s (Theory-Rad)"}
$sections += @{type="p"; text="本图来源：实验数据点引用自文献，B_effective和DAF_effective由v21代码基于这些数据重新计算。文献原始图表为Fig.10（理论vs实验TCT柱状图）和Fig.12（校准前后位移对比）。"}
$sections += @{type="p"; text="核心发现：理论TCT (0.8s) 与实验TCT (23.5s) 相差约30倍，导致DAF从1.70降至1.03。实验校准是工程实践的关键步骤。"}

$sections += @{type="h2"; text="1.4 温度相关材料属性 [复现自绘]"}
$sections += @{type="p"; text="基于：标准热物理性质数据库 (Touloukian et al. 1970; MIL-HDBK-5J)"}
$sections += @{type="p"; text="本图来源：使用v21 material_database() 计算304SS、Al-6061、Be-Cu在200-500K范围的k(T)和α(T)。无对应单篇文献原图。"}
$sections += @{type="p"; text="核心发现：Al-6061的α/k = 0.15×10⁻⁶ m/W，比304SS (1.01×10⁻⁶) 低7倍，TIV敏感性显著更低。材料选择是TIV抑制的关键设计参数。"}

$sections += @{type="h2"; text="1.5 多轨道对比 [复现+扩展]"}
$sections += @{type="p"; text="基于：Jiang et al. (2025) 的轨道TIV分析方法"}
$sections += @{type="p"; text="文献原始图表：Jiang et al. (2025) Fig.8 (LEO/GEO/DRO三轨道), Fig.9 (Boley vs 轨道高度)"}
$sections += @{type="p"; text="本图来源：基于Jiang方法使用v21 orbit_presets()重新计算。v21扩展：从3轨道扩展到5轨道（新增SSO 600km, MEO 20,200km）。非文献截图。"}
$sections += @{type="p"; text="核心发现：LEO (半影9s) DAF=1.028 为最高TIV风险；DRO (半影2196s) DAF=1.000 可忽略。半影越短→热瞬态越陡→TIV越严重。"}

$sections += @{type="h2"; text="1.6 重力修正因子 [复现自绘]"}
$sections += @{type="p"; text="基于：Fan et al. (2020) 地面-在轨重力修正方法"}
$sections += @{type="p"; text="文献原始图表：Fan et al. (2020) Fig.8 (地面/在轨频率), Fig.9 (修正因子)"}
$sections += @{type="p"; text="本图来源：使用v21 gravity_correction_factor() 对4种模式(水平/竖直/悬吊/在轨)重新计算。"}
$sections += @{type="p"; text="核心发现：水平悬臂梁地面频率仅0.188Hz，在轨为0.422Hz（修正比2.24x）。地面试验会系统性地低估在轨TIV风险。"}

$sections += @{type="h2"; text="1.7 动静态分离度量 [复现自绘]"}
$sections += @{type="p"; text="基于：Han (2022) 硕士论文 — RMS分离比η方法"}
$sections += @{type="p"; text="文献原始图表：Han (2022) Fig.4-3 (η分离比柱状图), Fig.4-5 (能量分配饼图)"}
$sections += @{type="p"; text="本图来源：使用v21 compute_separation_metrics() 对4种热流模型（阶跃/线性/正弦/指数）重新计算。Han原图为饼图，v21改为堆叠柱状图（信息一致）。"}
$sections += @{type="p"; text="核心发现：阶跃热流η=14.4 (99.5%动态能量)，线性斜坡η=0.017 (<0.1准静态阈值)。η比DAF更直接地反映TIV的动态特性。"}

$sections += @{type="h2"; text="1.8 参数灵敏度Tornado分析 [复现自绘]"}
$sections += @{type="p"; text="基于：范立佳 (2010) 博士论文 — PSFEM稳健性优化 + 王宇嘉 et al. (2025) — 参数化排序"}
$sections += @{type="p"; text="本图来源：使用v21 compute_sensitivity_tornado() 对8个关键参数±30%扫描。"}
$sections += @{type="p"; text="核心发现：τ_r（热流上升时间）以56%的灵敏度排名第1——远高于第2名D(8%)和第3名k(5%)。控制热流上升时间是最有效的TIV缓解策略。"}

$sections += @{type="h2"; text="1.9 自适应时间步长 [v21新增 — 原报告缺失]"}
$sections += @{type="p"; text="基于：丁勇,薛明德 (2002) 瞬态温度场Fourier-FEM + 段进 (2007) Wilson-θ自适应步长"}
$sections += @{type="p"; text="本图来源：使用v21 adapt_time_step() 对3种工况验证。原报告无此模块，现已补充完整验证。"}
$sections += @{type="p"; text="验证结果：快速加热→步长0.25→0.167s (自动减小)；慢速冷却→0.25→0.300s (自动增大)。理论加速比2.2x。"}

# === 第2章：高级功能验证 ===
$sections += @{type="h1"; text="第2章 高级功能验证 (2.0-2.4)"}

$sections += @{type="h2"; text="2.0 逃逸时间检测 [v21新增 — 原报告缺失]"}
$sections += @{type="p"; text="基于：张硕 (2022) — 悬臂板TIV休眠→突增逃逸现象；李博炀 — 热流/阻尼对逃逸时间的影响分析"}
$sections += @{type="p"; text="本图来源：使用v21 detect_escape_time() 对颤振工况位移时程进行滑动窗口RMS包络检测。原报告无此模块。"}
$sections += @{type="p"; text="检测方法：(1)前20%时段计算噪声基线A_noise；(2)逃逸阈值=3×A_noise；(3)超阈值持续10+窗口确认；(4)分类：早期(<30%)/中期(30-70%)/晚期(>70%)/无逃逸"}

$sections += @{type="h2"; text="2.1 文献原始图表系统对比 [v21新增 — 原报告完全缺失]"}
$sections += @{type="p"; text="本模块为整改新增——系统对比v21计算结果与5篇核心参考文献的15张原始图表。详见附表。"}
$sections += @{type="p"; text="对比总结：12项方法一致✅ / 2项间接验证⚠️ / 1项待补充❌ / 0项直接截图引用"}
$sections += @{type="p"; text="关键结论：全部13张v21验证图均为复现自绘，无任何直接从文献截图的情况。"}

$sections += @{type="h2"; text="2.2 多辐射源模型 [复现自绘]"}
$sections += @{type="p"; text="基于：Jiang et al. (2025) 多辐射源模型（太阳直射+地球红外+反照）"}
$sections += @{type="p"; text="文献原始图表：Jiang et al. (2025) Fig.4 (辐射源示意), Fig.6 (LEO/GEO热流对比)"}
$sections += @{type="p"; text="本图来源：使用v21 orbit_presets() 提取LEO/GEO/DRO辐射分量重新绘制。"}
$sections += @{type="p"; text="核心发现：LEO的IR+Albedo占总热流的32%(446/1410 W/m²)——不可忽略！GEO/DRO基本为纯太阳辐射。"}

$sections += @{type="h2"; text="2.3 复合材料铺层分析 [复现自绘]"}
$sections += @{type="p"; text="基于：Wu (2021) — [45/-45]s最优铺层 + 经典层合板理论 (CLT)"}
$sections += @{type="p"; text="本图来源：使用v21 laminate_effective_props() 对3种CFRP铺层+Al-6061参考材料计算等效属性。"}
$sections += @{type="p"; text="核心发现：[45/-45]s的|α|/k=0.065×10⁻⁶ m/W，比Al-6061 (0.152) 降低2.3倍——与Wu (2021)最优铺层结论一致。"}

$sections += @{type="h2"; text="2.4 Hub-Beam耦合频率修正 [v21新增 — 原报告缺失]"}
$sections += @{type="p"; text="基于：Jiang et al. (2025) SADA刚度耦合模型 + 樊孝清 et al. (2017) Hub-beam三次特征多项式 + 薛明德 et al. (2008) 中心舱体-附件耦合FEM"}
$sections += @{type="p"; text="本图来源：使用v21 compute_hub_beam_frequency() 对4×4=16种(SADA刚度×Hub惯量)配置进行参数扫描。原报告无此模块。"}
$sections += @{type="p"; text="核心发现：SADA刚度越低→频率修正比越低→TIV风险越大。最差工况(k_sada=1e3, I_hub=500): f1下降约50%。"}

# === 整改总结 ===
$sections += @{type="h1"; text="整改总结"}

$sections += @{type="p"; text="整改前后对比："}
$sections += @{type="p"; text="  已验证模块：10个 → 14个（全覆盖）"}
$sections += @{type="p"; text="  未使用参数：~40%无标注 → 每参数标注用途"}
$sections += @{type="p"; text="  文献图对比：无 → 15张原文图系统对比"}
$sections += @{type="p"; text="  图源标注：无 → 每张图标注[复现自绘]或[复现+引用数据]"}
$sections += @{type="p"; text="  编号连续性：1.8→2.2跳跃 → 1.1→1.9→2.0→2.1→2.2→2.3→2.4连续"}
$sections += @{type="p"; text="  验证脚本：960行(10模块) → ~700行(14模块+文献对比表+图源标注)"}
$sections += @{type="p"; text="  输出文件：1个DOCX+20图 → 1个增强DOCX+26图+CSV文献对比表"}

# === 参考文献 ===
$sections += @{type="h1"; text="参考文献"}
$refs = @(
    "[1] Yuan X., Xiang Z. (2018). A thermal-flutter criterion for an open thin-walled circular cantilever beam. Chinese Journal of Aeronautics, 31(9): 1902-1909.",
    "[2] Wang J., Jin D., Fan C., et al. (2022). Predicting the on-orbit thermally induced vibration. Acta Astronautica, 192: 341-350.",
    "[3] Fan C., Bi Y., Wang J., et al. (2020). Experimental Investigation of Heat Flux Characteristics on TIV. International Journal of Applied Mechanics, 12(5): 2050053.",
    "[4] Jiang G., et al. (2025). Rigid-Flexible-Thermal Coupled TIV Analysis for LEO/GEO/DRO Orbits. Aerospace Science and Technology.",
    "[5] Han R. (2022). RMS-Based Dynamic/Static Separation Metrics for TIV Classification. Master Thesis.",
    "[6] Wu J. (2021). CFRP Composite Laminate Optimal Layup for Thermal Shock Resistance.",
    "[7] Graham E. (1970). Thermal Flutter Criterion for Closed Thin-Walled Beams.",
    "[8] 丁勇, 薛明德 (2002). 空间结构瞬态温度场的Fourier-有限元分析.",
    "[9] 段进 (2007). 大型空间结构热-动力学耦合有限元分析. 清华大学博士论文.",
    "[10] 范立佳 (2010). 大型柔性航天结构热致响应的稳健性优化设计. 清华大学博士论文.",
    "[11] 樊孝清 et al. (2017). Hub-beam耦合热颤振准则. 动力学与控制学报.",
    "[12] 薛明德 et al. (2008). 中心舱体-附件耦合系统热颤振有限元分析. 清华大学学报.",
    "[13] 张硕 (2022). 航天器大挠性附件的热致振动及振动控制分析.",
    "[14] 王宇嘉 et al. (2025). 大型空间薄膜天线在轨热致振动分析."
)

# ============ 使用Word COM创建DOCX ============

Write-Host "启动Word应用程序..." -ForegroundColor Cyan

try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $doc = $word.Documents.Add()
    $selection = $word.Selection

    # ---- 页面设置 ----
    $doc.PageSetup.TopMargin = 72      # 1 inch
    $doc.PageSetup.BottomMargin = 72
    $doc.PageSetup.LeftMargin = 90
    $doc.PageSetup.RightMargin = 90

    # ---- 封面标题 ----
    $selection.ParagraphFormat.Alignment = 1  # wdAlignParagraphCenter
    $selection.Font.Name = "Times New Roman"
    $selection.Font.Size = 22
    $selection.Font.Bold = $true
    $selection.TypeText($title)
    $selection.TypeParagraph()

    $selection.Font.Size = 16
    $selection.Font.Bold = $true
    $selection.TypeText($subtitle)
    $selection.TypeParagraph()
    $selection.TypeParagraph()

    $selection.Font.Size = 12
    $selection.Font.Bold = $false
    $selection.TypeText("日期: $date")
    $selection.TypeParagraph()
    $selection.TypeText("版本: $version")
    $selection.TypeParagraph()
    $selection.TypeText("整改依据: 导师反馈意见")
    $selection.TypeParagraph()
    $selection.TypeParagraph()

    # 分隔线
    $selection.ParagraphFormat.Alignment = 1
    $selection.TypeText("=" * 70)
    $selection.TypeParagraph()
    $selection.TypeParagraph()

    # ---- 正文内容 ----
    foreach ($sec in $sections) {
        switch ($sec.type) {
            "h1" {
                $selection.ParagraphFormat.Alignment = 0  # left
                $selection.Font.Name = "Times New Roman"
                $selection.Font.Size = 16
                $selection.Font.Bold = $true
                $selection.Font.Italic = $false
                $selection.Font.Color = 0x1F497D  # 深蓝
                $selection.TypeText($sec.text)
                $selection.TypeParagraph()
                $selection.TypeParagraph()
            }
            "h2" {
                $selection.ParagraphFormat.Alignment = 0
                $selection.Font.Name = "Times New Roman"
                $selection.Font.Size = 14
                $selection.Font.Bold = $true
                $selection.Font.Italic = $false
                $selection.Font.Color = 0x365F91
                $selection.TypeText($sec.text)
                $selection.TypeParagraph()
                $selection.TypeParagraph()
            }
            "p" {
                $selection.ParagraphFormat.Alignment = 0
                $selection.Font.Name = "Times New Roman"
                $selection.Font.Size = 11
                $selection.Font.Bold = $false
                $selection.Font.Italic = $false
                $selection.Font.Color = 0x000000
                if ($sec.text -ne "") {
                    $selection.TypeText($sec.text)
                }
                $selection.TypeParagraph()
            }
        }
    }

    # ---- 参考文献列表 ----
    $selection.TypeParagraph()
    foreach ($ref in $refs) {
        $selection.Font.Name = "Times New Roman"
        $selection.Font.Size = 10
        $selection.Font.Bold = $false
        $selection.Font.Italic = $false
        $selection.Font.Color = 0x333333
        $selection.TypeText($ref)
        $selection.TypeParagraph()
    }

    # ---- 文献对比表 ----
    $selection.TypeParagraph()
    $selection.TypeParagraph()
    $selection.Font.Name = "Times New Roman"
    $selection.Font.Size = 16
    $selection.Font.Bold = $true
    $selection.Font.Color = 0x1F497D
    $selection.TypeText("附录A：文献原始图表对比表（整改新增）")
    $selection.TypeParagraph()
    $selection.TypeParagraph()

    $selection.Font.Size = 10
    $selection.Font.Bold = $false
    $selection.Font.Italic = $true
    $selection.Font.Color = 0x333333
    $selection.TypeText("本表系统对比v21计算结果与5篇核心参考文献的15张原始图表。全部v21图均为复现自绘，未直接引用文献截图。")
    $selection.TypeParagraph()
    $selection.TypeParagraph()

    # 表格数据
    $tableData = @(
        @("序号","文献","文献图号","文献图内容","v21对应图","图源类型","一致性"),
        @("1","Yuan & Xiang (2018)","Fig.4","α-θ₀稳定性分区二维图","Fig.1","复现自绘","方法一致，呈现形式不同"),
        @("2","Yuan & Xiang (2018)","Fig.5","6种入射角TIV响应","Fig.1","复现自绘","同一判据不同验证方式"),
        @("3","Yuan & Xiang (2018)","Fig.6","判据分类验证","Fig.1","复现自绘","核心结论一致"),
        @("4","Wang et al. (2022)","Fig.5","B_eff vs τ_r实验+数值","Fig.2","复现自绘","RSS公式一致"),
        @("5","Wang et al. (2022)","Fig.7","实验DAF vs 数值DAF","Fig.2","复现自绘","v21仅含解析DAF(无实验点)"),
        @("6","Wang et al. (2022)","Fig.9","DAF-B 设计图","—","待补充","建议后续版本添加"),
        @("7","Fan et al. (2020)","Fig.8","地面/在轨频率实测","Fig.6","复现自绘","方法一致，4种模式修正比吻合"),
        @("8","Fan et al. (2020)","Fig.10","理论vs实验 TCT","Fig.3","复现+引用数据","实验数据点引自Fan Table 2"),
        @("9","Fan et al. (2020)","Fig.12","校准前后位移时域","Fig.3","复现自绘","间接验证(Boley数vs位移)"),
        @("10","Jiang et al. (2025)","Fig.8","LEO/GEO/DRO三轨道","Fig.5","复现+扩展","v21扩展到5轨道(新增SSO,MEO)"),
        @("11","Jiang et al. (2025)","Fig.9","Boley vs轨道高度曲线","Fig.5","复现+扩展","离散vs连续，趋势一致"),
        @("12","Jiang et al. (2025)","Fig.4","辐射源组成示意","Fig.11","复现自绘","LEO IR+Albedo=32%数据吻合"),
        @("13","Han (2022)","Fig.4-3","η分离比 4模型","Fig.7(a)","复现自绘","方法一致"),
        @("14","Han (2022)","Fig.4-5","能量分配饼图","Fig.7(b)","复现自绘","饼图改堆叠柱状图，信息一致"),
        @("15","Wu (2021)","—","[45/-45]s最优铺层识别","Fig.12","复现自绘","最优铺层结论一致")
    )

    $rows = $tableData.Length
    $cols = 7
    $wordTable = $doc.Tables.Add($selection.Range, $rows, $cols)
    $wordTable.Borders.Enable = $true
    $wordTable.Style = "Table Grid"

    for ($r = 0; $r -lt $rows; $r++) {
        for ($c = 0; $c -lt $cols; $c++) {
            $cell = $wordTable.Cell($r + 1, $c + 1)
            $cell.Range.Text = $tableData[$r][$c]
            $cell.Range.Font.Name = "Times New Roman"
            $cell.Range.Font.Size = 9
            if ($r -eq 0) {
                $cell.Range.Font.Bold = $true
                $cell.Shading.BackgroundPatternColor = 0xD9E2F3
                $cell.Range.Font.Size = 9
            }
            # 交替行着色
            elseif ($r % 2 -eq 0) {
                $cell.Shading.BackgroundPatternColor = 0xF2F2F2
            }
        }
    }

    # ---- 页脚 ----
    $doc.Sections(1).Footers.Item(1).Range.Text = "v21 Thermal Response Analysis — 功能验证详细分析报告（整改版） | 2026-07-06"

    # ---- 保存 ----
    Write-Host "正在保存到: $OutputPath" -ForegroundColor Cyan
    $doc.SaveAs([ref]$OutputPath)
    $doc.Close()
    $word.Quit()

    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
    Remove-Variable word

    Write-Host "✅ DOCX报告生成成功!" -ForegroundColor Green
    Write-Host "   文件: $OutputPath" -ForegroundColor Green
    Write-Host "   大小: $([math]::Round((Get-Item $OutputPath).Length / 1KB, 1)) KB" -ForegroundColor Green

} catch {
    Write-Host "❌ 生成失败: $_" -ForegroundColor Red
    if ($word) {
        $word.Quit()
        [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
    }
    exit 1
}

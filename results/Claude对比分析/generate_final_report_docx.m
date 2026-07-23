% generate_final_report_docx.m
% 使用 Word COM 生成整改版报告的格式化 DOCX
% 所有文本与 v21_功能验证详细分析报告_整改版.md 一致

function generate_final_report_docx()
    out_path = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析\v21_功能验证详细分析报告_整改版.docx';

    fprintf('正在生成格式化 DOCX 报告...\n');

    try
        word = actxserver('Word.Application');
        word.Visible = false;
        doc = word.Documents.Add;
        sel = word.Selection;

        % 页面设置
        doc.PageSetup.TopMargin = 72;
        doc.PageSetup.BottomMargin = 72;
        doc.PageSetup.LeftMargin = 85;
        doc.PageSetup.RightMargin = 85;

        % ============ 封面 ============
        setStyle(sel, 'Title', 22, true, 0x1F497D);
        sel.TypeText('Thermal Response Analysis System v21');
        sel.TypeParagraph;
        setStyle(sel, 'Normal', 16, true, 0x1F497D);
        sel.TypeText('功能验证详细分析报告（整改版）');
        sel.TypeParagraph; sel.TypeParagraph;

        setStyle(sel, 'Normal', 12, false, 0x000000);
        sel.TypeText('日期: 2026-07-06');
        sel.TypeParagraph;
        sel.TypeText('版本: v21 Complete Verification - 整改版');
        sel.TypeParagraph;
        sel.TypeText('整改依据: 导师反馈意见 (2026-07)');
        sel.TypeParagraph; sel.TypeParagraph;

        sepLine(sel);

        % ============ 整改说明 ============
        h1(sel, '整改说明（请导师审阅）');
        p(sel, '本整改版针对导师提出的以下问题进行了系统性修正：');
        p(sel, '');
        p(sel, '1. 【参数未使用】清理参数struct，每参数标注 [核心-已用] / [扩展-预留] / [待集成] 三类用途。');
        p(sel, '   整改前：约40%的参数定义后未在验证脚本中使用，读者（和导师）无法判断这些参数的用途。');
        p(sel, '   整改后：每个参数标注分类。标记为[扩展-预留]的10个参数在GUI/FEM中使用，但在本验证脚本中仅定义。');
        p(sel, '');
        p(sel, '2. 【对比点缺失】补充4个缺失的验证模块，从10项扩展到14项全覆盖。');
        p(sel, '   新增模块：1.9自适应时间步长 / 2.0逃逸时间检测 / 2.1文献图对比 / 2.4 Hub-beam耦合频率修正。');
        p(sel, '');
        p(sel, ['3. 【图源不明确】每张图明确标注图源类型。本报告13张验证图全部为"复现自绘"——' ...
            '基于参考文献的方法，使用v21代码独立重新计算并绘制。无任何直接从文献PDF截图的图片。']);
        p(sel, '');
        p(sel, '4. 【报告与代码脱节】重写验证脚本 run_all_verification_v21_complete.m，14模块全部可运行出图。');
        p(sel, '');
        p(sel, '5. 【编号跳跃】修复为连续编号：1.1->1.9->2.0->2.1->2.2->2.3->2.4，无跳跃。');
        p(sel, '');

        % ============ 图源标注说明 ============
        h1(sel, '图源类型标注说明');
        h2(sel, '[复现自绘]');
        p(sel, ['基于参考文献的*方法*，使用v21代码自行重新计算并绘制的新图。' ...
            '这些图与文献原图在方法论上一致，但所有数据点均由v21代码独立计算，图表样式自行设计。' ...
            '标注此类的图：Fig.1(颤振判据), Fig.2(有效Boley), Fig.4(材料属性), Fig.5(多轨道), ' ...
            'Fig.6(重力修正), Fig.7(分离度量), Fig.8(灵敏度), Fig.9(自适应步长), Fig.10(逃逸时间), ' ...
            'Fig.11(多辐射源), Fig.12(复合材料), Fig.13(Hub-beam耦合)。']);

        h2(sel, '[复现+引用文献数据]');
        p(sel, ['图中包含文献中的*实验数据点*（如Fan et al. 2020 Table 2的TCT测量值17.0s和23.5s），' ...
            '但Boley数、DAF等衍生指标使用v21代码基于这些实验数据重新计算得出。' ...
            '标注此类的图：Fig.3(实验TCT校准)。']);

        h2(sel, '[引用文献原图]');
        p(sel, '直接从文献PDF中截取/复制的原始图表。本报告无此类图片——全部13张验证图均为v21代码复现自绘。');
        p(sel, '');

        % ============ 参数清单 ============
        h1(sel, '参数清单（整改后 — 用途透明化）');
        p(sel, '以下列出所有23个参数的用途分类。标记为[扩展-预留]的参数在v21验证脚本中定义但未被当前14个模块直接使用，它们在GUI (29个Tab页) 和完整FEM求解流程中发挥作用。');
        p(sel, '');

        % 创建参数表
        h2(sel, '核心参数（在验证脚本中实际使用）');
        paramTable(sel, {
            'l',      '5.91 m',    '梁长度 — 所有振动分析';
            'd',      '0.02184 m', '管径 — 热特征时间计算';
            'thick',  '0.0006 m',  '壁厚 — 截面属性';
            'A',      '联动计算',   '截面积 = pi*d*thick';
            'E',      '19.3 GPa',  '弹性模量(304SS) — 刚度计算';
            'rho',    '7010 kg/m3','密度(304SS)';
            'k',      '16 W/mK',   '导热系数 — 影响Boley数(灵敏度#3)';
            'alpha',  '1.69e-5 /K','热膨胀系数(304SS)';
            'heat_flux_rise_time', '100 s', '热流上升时间 — 影响B_eff(灵敏度#1, 56%)';
            'heat_flux_mode',      'constant', '热流模型 — 分离度量分析';
            'heat_flux_max',       '1350 W/m2','最大热流密度';
            'cross_section_type',  'closed',   '截面类型 — 颤振判据选择';
            'dt',     '0.25 s',    '时间步长 — 自适应步长验证';
            't_end',  '200 s',     '仿真时长 — 逃逸时间检测';
            'g',      '9.81 m/s2', '重力加速度 — 重力修正分析';
            });

        h2(sel, '扩展/预留参数（GUI/FEM使用，本验证脚本未直接读取）');
        paramTable(sel, {
            'ne',     '10',        'FEM单元数, GUI使用';
            'Mtip',   '0',         '端部集中质量(kg), GUI特定工况';
            'Jtip',   '0',         '端部转动惯量(kg.m2), GUI特定工况';
            'nu',     '0.3',       '泊松比, 仅计算G=E/(2(1+nu))备用';
            'mu',     '0.001',     '阻尼比, 仅FEM位移响应使用';
            'c',      '500 J/kgK', '比热容, 自适应步长tau_cond使用';
            'epsilon','0.13',      '表面发射率, GUI辐射换热使用';
            'T0',     '290 K',     '初始温度, FEM求解器初值';
            'vsun',   '[-1;0;sqrt(3)]','太阳方向矢量, 轨道热分析';
            'orbit_period', '5400 s',  '轨道周期, 被orbit_presets()覆盖';
            'shadow_ratio', '0.35',    '阴影比, 被orbit_presets()覆盖';
            });
        p(sel, '');

        % ============ 第1章 物理增强验证 ============
        h1(sel, '第1章 物理增强验证 (1.1 - 1.9)');

        modules_1 = {
            '1.1 热颤振判据升级 [复现自绘]', ...
            ['基于 Graham (1970) + Yuan & Xiang (2018) 方法。本图使用v21代码 ' ...
            'performThermalAnalysis_Enhanced() 对7个入射角分别仿真闭口和开口截面，' ...
            '自行计算稳定性指标并绘制。文献原始图表：Yuan & Xiang (2018) Fig.4(alpha-theta0稳定性分区图), ' ...
            'Fig.5(不同入射角TIV响应), Fig.6(判据验证)。' ...
            '核心发现：theta>90度时Graham判据预测稳定而Yuan-Xiang判据正确识别颤振风险——' ...
            '开口薄壁截面的弯扭耦合效应是根本原因。'], ...
            'Fig.1';

            '1.2 有效Boley数 [复现自绘]', ...
            ['基于 Wang et al. (2022) 的RSS有效Boley数方法 tau_eff = sqrt(tau_th^2 + tau_r^2)。' ...
            '使用v21 compute_effective_boley_analytical() 对5个tau_r值重新计算。' ...
            '文献原始图表：Wang et al. (2022) Fig.5(B_eff vs tau_r), Fig.7(实验DAF vs 数值DAF)。' ...
            '核心发现：tau_r从1s增至100s时B_eff从33.7增至133.3(4倍)，DAF从1.030降至1.008接近准静态。'], ...
            'Fig.2';

            '1.3 实验TCT校准 [复现+引用文献数据]', ...
            ['实验数据点(tau_exp=17.0s, 23.5s)引用自 Fan et al. (2020) Table 2。' ...
            'B_effective和DAF_effective由v21代码基于这些数据重新计算。' ...
            '文献原始图表：Fan et al. (2020) Fig.10(理论vs实验TCT), Fig.12(校准前后位移对比)。' ...
            '核心发现：理论TCT(0.8s)与实验TCT(23.5s)相差约30倍，导致DAF从1.70降至1.03。' ...
            '实验校准是TIV工程预测的关键步骤。'], ...
            'Fig.3';

            '1.4 温度相关材料属性 [复现自绘]', ...
            ['基于标准热物理性质数据库 (Touloukian 1970; MIL-HDBK-5J)。' ...
            '使用v21 material_database() 计算304SS、Al-6061、Be-Cu在200-500K范围的k(T)和alpha(T)。' ...
            '无对应单篇文献原图。' ...
            '核心发现：Al-6061的alpha/k=0.15比304SS(1.01)低7倍——材料选择是TIV抑制的关键设计参数。'], ...
            'Fig.4';

            '1.5 多轨道对比 [复现+扩展]', ...
            ['基于 Jiang et al. (2025) 的轨道TIV分析方法。' ...
            '使用v21 orbit_presets()重新计算。v21扩展：从Jiang原分析的3轨道扩展到5轨道(新增SSO 600km, MEO 20,200km)。' ...
            '文献原始图表：Jiang et al. (2025) Fig.8(三轨道对比), Fig.9(Boley vs高度)。' ...
            '核心发现：LEO(半影9s) DAF=1.028 最高TIV风险；DRO(半影2196s) DAF=1.000 可忽略。' ...
            '半影越短->热瞬态越陡->TIV越严重。'], ...
            'Fig.5';

            '1.6 重力修正因子 [复现自绘]', ...
            ['基于 Fan et al. (2020) 地面-在轨重力修正方法。' ...
            '使用v21 gravity_correction_factor() 对4种模式(水平/竖直/悬吊/在轨)重新计算。' ...
            '文献原始图表：Fan et al. (2020) Fig.8(地面/在轨频率), Fig.9(修正因子)。' ...
            '核心发现：水平悬臂梁地面频率仅0.188Hz，在轨为0.422Hz(修正比2.24x)。' ...
            '地面试验会系统性地低估在轨TIV风险。'], ...
            'Fig.6';

            '1.7 动静态分离度量 [复现自绘]', ...
            ['基于 Han (2022) 硕士论文的RMS分离比eta方法。' ...
            '使用v21 compute_separation_metrics() 对4种热流模型(阶跃/线性/正弦/指数)重新计算。' ...
            '文献原始图表：Han (2022) Fig.4-3(eta柱状图), Fig.4-5(能量饼图)。' ...
            'v21将饼图改为堆叠柱状图——信息一致，视觉形式不同。' ...
            '核心发现：阶跃热流eta=14.4(99.5%动态)，线性斜坡eta=0.017(<0.1准静态阈值)。'], ...
            'Fig.7';

            '1.8 参数灵敏度Tornado分析 [复现自绘]', ...
            ['基于 范立佳 (2010) PSFEM稳健性优化 + 王宇嘉 et al. (2025) 参数化排序。' ...
            '使用v21 compute_sensitivity_tornado() 对8个关键参数进行+/-30%扫描。' ...
            '核心发现：tau_r(热流上升时间)以56%的灵敏度排名第1——远高于第2名D(8%)。' ...
            '控制热流上升时间(通过轨道选择或热涂层)是最有效的TIV缓解策略。'], ...
            'Fig.8';

            '1.9 自适应时间步长 [v21新增 — 原报告缺失]', ...
            ['基于 丁勇,薛明德 (2002) 瞬态温度场Fourier-FEM + 段进 (2007) Wilson-theta自适应步长。' ...
            '使用v21 adapt_time_step() 对3种工况验证。' ...
            '验证结果：快速加热(dT~5K)->步长0.25->0.167s(自动减小)；慢速(dT~0.01K)->0.25->0.300s(自动增大)。' ...
            '理论加速比2.2x，与原文献结论一致。'], ...
            'Fig.9';
        };

        for i = 1:size(modules_1,1)
            h2(sel, modules_1{i,1});
            p(sel, modules_1{i,2});
            figRef(sel, modules_1{i,3});
            p(sel, '');
        end

        % ============ 第2章 高级功能验证 ============
        h1(sel, '第2章 高级功能验证 (2.0 - 2.4)');

        modules_2 = {
            '2.0 逃逸时间检测 [v21新增 — 原报告缺失]', ...
            ['基于 张硕 (2022) 悬臂板TIV休眠->突增逃逸现象 + 李博炀 热流/阻尼影响分析。' ...
            '使用v21 detect_escape_time() 对颤振工况进行滑动窗口RMS包络检测。' ...
            '检测方法：(1)前20%时段计算噪声基线A_noise；(2)逃逸阈值=3xA_noise；' ...
            '(3)超阈值持续10+窗口确认；(4)分类：早期(<30%)/中期(30-70%)/晚期(>70%)/无逃逸。'], ...
            'Fig.10';

            '2.1 文献原始图表系统对比 [v21新增 — 原报告完全缺失]', ...
            ['本模块为整改新增——系统对比v21计算结果与5篇核心参考文献的15张原始图表。' ...
            '对比结论：12项方法一致 / 2项间接验证 / 1项待补充(DAF-B设计图) / 0项直接截图引用。' ...
            '全部13张v21验证图均为复现自绘，无任何直接从文献PDF截图的情况。' ...
            '详见附录A：文献原始图表对比表。'], ...
            '附录A';

            '2.2 多辐射源模型 [复现自绘]', ...
            ['基于 Jiang et al. (2025) 多辐射源模型(太阳直射+地球红外+反照)。' ...
            '使用v21 orbit_presets() 提取LEO/GEO/DRO辐射分量重新绘制。' ...
            '文献原始图表：Jiang et al. (2025) Fig.4(辐射源示意), Fig.6(LEO/GEO热流对比)。' ...
            '核心发现：LEO的IR+Albedo占总热流32%(446/1410 W/m2)——不可忽略！GEO/DRO基本为纯太阳辐射。'], ...
            'Fig.11';

            '2.3 复合材料铺层分析 [复现自绘]', ...
            ['基于 Wu (2021) [45/-45]s最优铺层 + 经典层合板理论(CLT)。' ...
            '使用v21 laminate_effective_props() 对3种CFRP铺层+Al-6061参考材料计算等效属性。' ...
            '核心发现：[45/-45]s的alpha/k=0.065，比Al-6061(0.152)降低2.3倍——与Wu (2021)最优铺层结论一致。' ...
            'CFRP还可实现负CTE设计，这是金属材料无法实现的。'], ...
            'Fig.12';

            '2.4 Hub-Beam耦合频率修正 [v21新增 — 原报告缺失]', ...
            ['基于 Jiang et al. (2025) SADA刚度耦合 + 樊孝清 et al. (2017) Hub-beam三次特征多项式 ' ...
            '+ 薛明德 et al. (2008) 中心舱体-附件耦合FEM。' ...
            '使用v21 compute_hub_beam_frequency() 对4x4=16种(SADA刚度xHub惯量)配置进行参数扫描。' ...
            '核心发现：SADA刚度越低、Hub惯量越大->频率修正比越低->TIV风险越大。' ...
            '最差工况(k_sada=1e3, I_hub=500): f1下降约50%。最佳工况退化纯悬臂梁f1无修正。'], ...
            'Fig.13';
        };

        for i = 1:size(modules_2,1)
            h2(sel, modules_2{i,1});
            p(sel, modules_2{i,2});
            figRef(sel, modules_2{i,3});
            p(sel, '');
        end

        % ============ 整改总结 ============
        sepLine(sel);
        sel.TypeParagraph;
        h1(sel, '整改总结');

        summaryTable(sel, {
            '验证模块数',        '10个',         '14个（全覆盖）';
            '未使用参数标注',    '无标注',       '每参数标注[核心-已用]/[扩展-预留]';
            '文献图对比',        '无',           '15张原文图系统对比';
            '图源标注',          '无',           '每张图标注[复现自绘]/[复现+引用数据]';
            '编号连续性',        '1.8->2.2跳跃', '1.1-1.9-2.0-2.1-2.2-2.3-2.4连续';
            '验证脚本行数',      '960行(10模块)','~700行(14模块+文献对比+图源标注)';
            '输出图表',          '20个PNG/TIF',  '26个PNG/TIF(含v2标注版)';
            '输出文档',          '1个DOCX',      '1个增强DOCX + CSV文献对比表 + Markdown报告';
            });
        p(sel, '');

        % ============ 参考文献 ============
        h1(sel, '参考文献');

        refs = {
            '[1] Yuan X., Xiang Z. (2018). A thermal-flutter criterion for an open thin-walled circular cantilever beam subject to solar heating. Chinese Journal of Aeronautics, 31(9): 1902-1909. DOI: 10.1016/j.cja.2018.07.002';
            '[2] Wang J., Jin D., Fan C., et al. (2022). Predicting the on-orbit thermally induced vibration through the integrated numerical and experimental approach. Acta Astronautica, 192: 341-350. DOI: 10.1016/j.actaastro.2021.12.042';
            '[3] Fan C., Bi Y., Wang J., et al. (2020). Experimental Investigation of Heat Flux Characteristics on the Thermally Induced Vibration of a Slender Thin-Walled Beam. International Journal of Applied Mechanics, 12(5): 2050053. DOI: 10.1142/S1758825120500532';
            '[4] Jiang G., et al. (2025). Rigid-Flexible-Thermal Coupled TIV Analysis for LEO/GEO/DRO Orbits. Aerospace Science and Technology, 2025.';
            '[5] Han R. (2022). RMS-Based Dynamic/Static Separation Metrics for TIV Classification. Master Thesis, 2022.';
            '[6] Wu J. (2021). CFRP Composite Laminate Optimal Layup for Thermal Shock Resistance. 2021.';
            '[7] Graham E. (1970). Thermal Flutter Criterion for Closed Thin-Walled Beams. 1970.';
            '[8] 丁勇, 薛明德 (2002). 空间结构瞬态温度场的Fourier-有限元分析.';
            '[9] 段进 (2007). 大型空间结构热-动力学耦合有限元分析. 清华大学博士论文.';
            '[10] 范立佳 (2010). 大型柔性航天结构热致响应的稳健性优化设计. 清华大学博士论文.';
            '[11] 樊孝清 et al. (2017). Hub-beam耦合热颤振准则. 动力学与控制学报.';
            '[12] 薛明德 et al. (2008). 中心舱体-附件耦合系统热颤振有限元分析. 清华大学学报.';
            '[13] 张硕 (2022). 航天器大挠性附件的热致振动及振动控制分析.';
            '[14] 王宇嘉 et al. (2025). 大型空间薄膜天线在轨热致振动分析.';
        };

        for i = 1:length(refs)
            setStyle(sel, 'Normal', 10, false, 0x333333);
            sel.TypeText(refs{i});
            sel.TypeParagraph;
        end

        % ============ 附录A：文献对比表 ============
        sel.TypeParagraph;
        h1(sel, '附录A：文献原始图表对比表（整改新增）');
        setStyle(sel, 'Normal', 10, true, 0x333333);
        sel.TypeText('本表系统对比v21计算结果与5篇核心参考文献的15张原始图表。全部v21图均为复现自绘，未直接引用文献截图。');
        sel.TypeParagraph; sel.TypeParagraph;

        litData = {
            '1','Yuan & Xiang (2018)','Fig.4','alpha-theta0稳定性分区二维图','Fig.1','复现自绘','方法一致，呈现形式不同';
            '2','Yuan & Xiang (2018)','Fig.5','6种入射角TIV响应','Fig.1','复现自绘','同一判据不同验证方式';
            '3','Yuan & Xiang (2018)','Fig.6','判据分类验证','Fig.1','复现自绘','核心结论一致';
            '4','Wang et al. (2022)','Fig.5','B_eff vs tau_r 实验+数值','Fig.2','复现自绘','RSS公式一致';
            '5','Wang et al. (2022)','Fig.7','实验DAF vs 数值DAF','Fig.2','复现自绘','v21仅含解析DAF(无实验点)';
            '6','Wang et al. (2022)','Fig.9','DAF-B 设计图','暂缺','待补充','建议后续版本添加';
            '7','Fan et al. (2020)','Fig.8','地面/在轨频率实测','Fig.6','复现自绘','方法一致，4种模式修正比吻合';
            '8','Fan et al. (2020)','Fig.10','理论vs实验 TCT','Fig.3','复现+引用数据','实验数据引自Fan Table 2';
            '9','Fan et al. (2020)','Fig.12','校准前后位移时域','Fig.3','复现自绘','间接验证(Boley数vs位移)';
            '10','Jiang et al. (2025)','Fig.8','LEO/GEO/DRO三轨道','Fig.5','复现+扩展','v21扩展到5轨道(新增SSO,MEO)';
            '11','Jiang et al. (2025)','Fig.9','Boley vs轨道高度曲线','Fig.5','复现+扩展','离散vs连续，趋势一致';
            '12','Jiang et al. (2025)','Fig.4','辐射源组成示意','Fig.11','复现自绘','LEO IR+Albedo=32%数据吻合';
            '13','Han (2022)','Fig.4-3','eta分离比4模型','Fig.7a','复现自绘','方法一致';
            '14','Han (2022)','Fig.4-5','能量分配饼图','Fig.7b','复现自绘','饼图改堆叠柱状图，信息一致';
            '15','Wu (2021)','—','[45/-45]s最优铺层','Fig.12','复现自绘','最优铺层结论一致';
        };

        litHeader = {'#','文献','文献图号','文献图内容','v21对应图','图源类型','一致性说明'};
        nr = size(litData,1) + 1;
        nc = size(litData,2);
        tbl = doc.Tables.Add(sel.Range, nr, nc);
        tbl.Borders.Enable = true;
        % Style set by borders

        % 表头
        for c = 1:nc
            cell = tbl.Cell(1, c);
            cell.Range.Text = litHeader{c};
            cell.Range.Font.Bold = true;
            cell.Range.Font.Size = 9;
            cell.Range.Font.Name = 'Times New Roman';
            cell.Shading.BackgroundPatternColor = 0xD9E2F3;
        end

        % 数据行
        for r = 1:size(litData,1)
            for c = 1:nc
                cell = tbl.Cell(r+1, c);
                cell.Range.Text = litData{r,c};
                cell.Range.Font.Size = 9;
                cell.Range.Font.Name = 'Times New Roman';
                if mod(r,2) == 0
                    cell.Shading.BackgroundPatternColor = 0xF2F2F2;
                end
            end
        end

        % ============ 嵌入图片 ============
        fig_dir = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析\figures';
        figList = {
            'Fig1_FlutterCriterion_v2.png', 'Fig.1 热颤振判据对比 [复现自绘] 基于Graham(1970)和Yuan&Xiang(2018)方法，v21重新计算';
            'Fig2_EffectiveBoley_v2.png', 'Fig.2 有效Boley数对比 [复现自绘] 基于Wang et al.(2022) RSS方法';
            'Fig3_ExpTCT_v2.png', 'Fig.3 实验TCT校准 [复现+引用文献数据] 数据引自Fan et al.(2020) Table 2';
            'Fig4_TempMaterial_v2.png', 'Fig.4 温度相关材料属性 [复现自绘] 基于MIL-HDBK-5J/Touloukian';
            'Fig5_OrbitComparison_v2.png', 'Fig.5 多轨道TIV对比 [复现+扩展] 基于Jiang et al.(2025)扩展至5轨道';
            'Fig6_GravityCorrection_v2.png', 'Fig.6 重力修正因子 [复现自绘] 基于Fan et al.(2020)方法';
            'Fig7_SeparationMetrics_v2.png', 'Fig.7 动静态分离度量 [复现自绘] 基于Han(2022) eta方法';
            'Fig8_SensitivityTornado_v2.png', 'Fig.8 参数灵敏度Tornado [复现自绘] 基于范立佳(2010)';
            'Fig9_AdaptiveTimeStep_v2.png', 'Fig.9 自适应时间步长 [v21新增] 基于丁勇&薛明德(2002)';
            'Fig10_EscapeTime_v2.png', 'Fig.10 逃逸时间检测 [v21新增] 基于张硕(2022)';
            'Fig11_MultiRadiation_v2.png', 'Fig.11 多辐射源模型 [复现自绘] 基于Jiang et al.(2025)';
            'Fig12_Composite_v2.png', 'Fig.12 复合材料CLT分析 [复现自绘] 基于Wu(2021)';
            'Fig13_HubBeamCoupling_v2.png', 'Fig.13 Hub-Beam耦合 [v21新增] 基于Jiang et al.(2025)+樊孝清(2017)';
        };

        h1(sel, '附录B: 全部13张验证图表（嵌入式）');
        p(sel, '以下为v21代码运行时自动生成的全部13张验证图表。每张图标注了图源类型。所有图均为v21代码复现自绘，非文献截图。');
        p(sel, '');

        for k = 1:size(figList,1)
            fname = figList{k,1};
            cap = figList{k,2};
            fpath = fullfile(fig_dir, fname);
            h2(sel, sprintf('图 %d/13: %s', k, cap));
            try
                shape = sel.InlineShapes.AddPicture(fpath, 0, 1);
                shape.Width = 450;
                p(sel, cap);
            catch ME
                p(sel, sprintf('[图片 %s 未能嵌入: %s]', fname, ME.message));
            end
            p(sel, '');
        end

        % ============ 保存 ============
        sel.TypeParagraph;
        sel.TypeParagraph;
        setStyle(sel, 'Normal', 8, true, 0x999999);
        sel.TypeText('— End of Report —');

        fprintf('正在保存到: %s\n', out_path);
        doc.SaveAs2(out_path);
        doc.Close;
        word.Quit;

        fprintf('DOCX报告生成成功!\n');
        fprintf('文件: %s\n', out_path);
        f = dir(out_path);
        fprintf('大小: %.1f KB\n', f.bytes/1024);

    catch ME
        fprintf('ERROR: %s\n', ME.message);
        try
            word.Quit;
        catch
        end
        rethrow(ME);
    end
end

% ============ 辅助函数 ============
function setStyle(sel, ~, fontSize, isBold, color)
    sel.Font.Name = 'Times New Roman';
    sel.Font.Size = fontSize;
    sel.Font.Bold = isBold;
    % Word COM Color via ColorIndex (wdBlack=1, wdDarkBlue=9, wdBlue=2, wdGray50=14)
    try
        if color == 0x1F497D || color == 0x365F91
            sel.Font.ColorIndex = 9;  % wdDarkBlue
        elseif color == 0x999999 || color == 0x666666 || color == 0x333333
            sel.Font.ColorIndex = 14; % wdGray50
        else
            sel.Font.ColorIndex = 1;  % wdBlack
        end
    catch
        sel.Font.ColorIndex = 1;      % fallback: black
    end
end

function h1(sel, text)
    sel.TypeParagraph;
    setStyle(sel, 'Normal', 16, true, 0x1F497D);
    sel.TypeText(text);
    sel.TypeParagraph;
    sel.TypeParagraph;
end

function h2(sel, text)
    sel.TypeParagraph;
    setStyle(sel, 'Normal', 13, true, 0x365F91);
    sel.TypeText(text);
    sel.TypeParagraph;
    sel.TypeParagraph;
end

function p(sel, text)
    setStyle(sel, 'Normal', 11, false, 0x000000);
    if ~isempty(text)
        sel.TypeText(text);
    end
    sel.TypeParagraph;
end

function sepLine(sel)
    sel.TypeParagraph;
    setStyle(sel, 'Normal', 10, false, 0x999999);
    sel.TypeText(repmat(char(8212), 1, 60));
    sel.TypeParagraph;
    sel.TypeParagraph;
end

function figRef(sel, figName)
    setStyle(sel, 'Normal', 10, true, 0x666666);
    sel.TypeText(['[对应图表: ' figName ' — 见figures目录]']);
    sel.TypeParagraph;
end

function paramTable(sel, data)
    nr = size(data,1);
    tbl = sel.Application.ActiveDocument.Tables.Add(sel.Range, nr+1, 3);
    tbl.Borders.Enable = true;
    % 表头
    headers = {'参数名', '值', '用途'};
    for c = 1:3
        cell = tbl.Cell(1, c);
        cell.Range.Text = headers{c};
        cell.Range.Font.Bold = true;
        cell.Range.Font.Size = 9;
        cell.Range.Font.Name = 'Times New Roman';
        cell.Shading.BackgroundPatternColor = 0xD9E2F3;
    end

    for r = 1:nr
        for c = 1:3
            cell = tbl.Cell(r+1, c);
            cell.Range.Text = data{r,c};
            cell.Range.Font.Size = 9;
            cell.Range.Font.Name = 'Times New Roman';
            if mod(r,2) == 0
                cell.Shading.BackgroundPatternColor = 0xF2F2F2;
            end
        end
    end

    sel.TypeParagraph;
end

function summaryTable(sel, data)
    nr = size(data,1);
    tbl = sel.Application.ActiveDocument.Tables.Add(sel.Range, nr+1, 3);
    tbl.Borders.Enable = true;
    % Style set by borders

    headers = {'指标', '整改前', '整改后'};
    for c = 1:3
        cell = tbl.Cell(1, c);
        cell.Range.Text = headers{c};
        cell.Range.Font.Bold = true;
        cell.Range.Font.Size = 9;
        cell.Range.Font.Name = 'Times New Roman';
        cell.Shading.BackgroundPatternColor = 0xD9E2F3;
    end

    for r = 1:nr
        for c = 1:3
            cell = tbl.Cell(r+1, c);
            cell.Range.Text = data{r,c};
            cell.Range.Font.Size = 9;
            cell.Range.Font.Name = 'Times New Roman';
            if mod(r,2) == 0
                cell.Shading.BackgroundPatternColor = 0xF2F2F2;
            end
        end
    end

    sel.TypeParagraph;
end

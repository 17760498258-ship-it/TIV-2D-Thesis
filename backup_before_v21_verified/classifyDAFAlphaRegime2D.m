function criterion = classifyDAFAlphaRegime2D(DAFResult, freqEnergyResult, criterionConfig, tauRiseActual)
% classifyDAFAlphaRegime2D — 二维板 DAF-α 三区间判据
%  基于 Boley (1956) DAF 理论和 v20 频谱衰减因子框架
%  将热致响应分为三个区间: 快速热激励/过渡敏感/准静态主导
%
% 输入:
%   DAFResult — 来自 computeDAFAlpha2D 或 performThermalAnalysis2D_Enhanced
%     .DAF_center, .DAF_corner, .DAF_max, .DAF_scan (可选)
%     .alpha_th, .alpha_dyn (可为数组或标量)
%   freqEnergyResult — 来自 computeFrequencyEnergy2D
%   criterionConfig — 可配置阈值 (可选)
%   tauRiseActual — 实际使用的 tauRise (s), 用于正确计算 α_dyn
%                   若未提供, 从 DAFResult.alpha_dyn 中取值 (可能不准)
%
% 输出 criterion:
%   .regimeID        — 1=快速热激励, 2=过渡敏感, 3=准静态主导
%   .regimeName      — 英文名
%   .regimeNameCN    — 中文名
%   .mainMechanism   — 主导物理机理
%   .isTIVDominated  — 是否为 TIV 动态主导
%   .isQuasiStaticDominated — 是否为准静态主导
%   .isTransitionSensitive  — 是否为过渡敏感区
%   .recommendedResponseForPaper — 论文推荐使用的响应量
%   .warningMessage  — 警告信息
%   .explanationText  — 完整文字解释

%% ── 默认阈值 ──────────────────────────────────────────────────
if nargin < 3, criterionConfig = struct(); end
if ~isfield(criterionConfig,'alphaFastLimit'),  criterionConfig.alphaFastLimit = 2.0; end
if ~isfield(criterionConfig,'alphaSlowLimit'),  criterionConfig.alphaSlowLimit = 10.0; end
if ~isfield(criterionConfig,'DAFHighLimit'),    criterionConfig.DAFHighLimit = 1.15; end
if ~isfield(criterionConfig,'energyHighLimit'), criterionConfig.energyHighLimit = 5.0; end

%% ── 提取指标 ──────────────────────────────────────────────────
% 使用实际 tauRise 计算 α_dyn (如果提供), 否则从 DAF 扫描中取值
if nargin >= 4 && ~isempty(tauRiseActual)
    % 使用实际 tauRise + T1 计算 α_dyn (最准确)
    T1_val = 1 / max(DAFResult.DAF_scan.f1_FEM, 1e-6);
    alpha_dyn_val = tauRiseActual / T1_val;
    alpha_th_val  = tauRiseActual / max(DAFResult.DAF_scan.tau_th, 1e-6);
    DAF_val = DAFResult.DAF_corner;
else
    % 回退: 从 DAF 扫描数组中取值
    alpha_dyn = DAFResult.alpha_dyn;
    if length(alpha_dyn) > 1
        mid_idx = round(length(alpha_dyn)/2);
        alpha_dyn_val = alpha_dyn(mid_idx);
        DAF_val = DAFResult.DAF_corner;
    else
        alpha_dyn_val = alpha_dyn;
        DAF_val = DAFResult.DAF_corner;
    end
    alpha_th_val = DAFResult.alpha_th;
    if length(alpha_th_val) > 1
        alpha_th_val = alpha_th_val(round(length(alpha_th_val)/2));
    end
end

if isfield(freqEnergyResult,'energyRatio_response_near_fi')
    eRatio_f1 = freqEnergyResult.energyRatio_response_near_fi(1);
else
    eRatio_f1 = NaN;
end

%% ── 三区间判定 ────────────────────────────────────────────────
cfg = criterionConfig;

if alpha_dyn_val < cfg.alphaFastLimit
    % ── 区间1: 快速热激励 / 动态显著区 ──
    regimeID = 1;
    regimeName = 'Fast Thermal Excitation (TIV-Dominant)';
    regimeNameCN = '快速热激励区 (TIV动态显著)';
    mainMechanism = '热流变化快于结构响应 → 惯性效应显著 → 热致振动';
    isTIVDominated = true;
    isQuasiStaticDominated = false;
    isTransitionSensitive = false;
    warningMessage = '';
    recommendedResponse = 'w_corner_dynamic / w_freeEdgeCenter_dynamic';
    explanation = sprintf([...
        '【区间1: 快速热激励区】\n'...
        '  α_dyn = %.2f < %.1f → 热流上升远快于结构一阶周期\n'...
        '  DAF = %.3f → 动态放大显著\n'...
        '  主导机理: 热弯矩快速变化激发结构惯性 → 热致振动(TIV)\n'...
        '  推荐响应量: %s\n'...
        '  论文标注: TIV dynamic amplitude'],...
        alpha_dyn_val, cfg.alphaFastLimit, DAF_val, recommendedResponse);

elseif alpha_dyn_val > cfg.alphaSlowLimit
    % ── 区间3: 慢变热输入 / 准静态主导区 ──
    regimeID = 3;
    regimeName = 'Slow Thermal Input (Quasi-Static Dominant)';
    regimeNameCN = '慢变热输入区 (准静态热弯曲主导)';
    mainMechanism = '热流变化慢于结构响应 → 准静态跟随 → 热变形主导';
    isTIVDominated = false;
    isQuasiStaticDominated = true;
    isTransitionSensitive = false;
    warningMessage = sprintf([...
        '当前工况属于准静态主导区。w_dyn=%.1fmm 为瞬态热弯曲超调,'...
        '不应标注为TIV共振幅值。建议增加tauRise或查阅过渡区工况。'],...
        DAFResult.DAF_corner);
    recommendedResponse = 'w_quasiStatic (quasi-static thermal bending)';
    explanation = sprintf([...
        '【区间3: 准静态主导区】\n'...
        '  α_dyn = %.2f > %.1f → 热流上升远慢于结构一阶周期\n'...
        '  DAF = %.3f → 动态放大微弱\n'...
        '  主导机理: 结构能跟随热载荷缓慢变形 → 准静态热弯曲\n'...
        '  ⚠️ w_dyn分量主要是瞬态超调, 不是TIV共振\n'...
        '  推荐响应量: %s\n'...
        '  论文标注: quasi-static thermal bending deflection'],...
        alpha_dyn_val, cfg.alphaSlowLimit, DAF_val, recommendedResponse);

else
    % ── 区间2: 过渡敏感区 ──
    regimeID = 2;
    regimeName = 'Transition Regime (Frequency-Matching Sensitive)';
    regimeNameCN = '过渡敏感区 (频率匹配敏感)';
    mainMechanism = '热流变化与结构周期同量级 → 响应对参数敏感 → 需精确建模';
    isTIVDominated = (DAF_val > cfg.DAFHighLimit);
    isQuasiStaticDominated = (DAF_val < 1.05);
    isTransitionSensitive = true;
    warningMessage = '';
    recommendedResponse = 'w_corner_dynamic + DAF-α curve + frequency energy';
    explanation = sprintf([...
        '【区间2: 过渡敏感区】\n'...
        '  %.1f ≤ α_dyn = %.2f ≤ %.1f → 热流变化与结构周期同量级\n'...
        '  DAF = %.3f → 响应对热流模型、阻尼、模态敏感\n'...
        '  主导机理: 热流变化率与模态频率匹配 → 参数敏感\n'...
        '  推荐响应量: %s\n'...
        '  论文标注: 需标注使用的热流模型和阻尼比'],...
        cfg.alphaFastLimit, alpha_dyn_val, cfg.alphaSlowLimit,...
        DAF_val, recommendedResponse);
end

%% ── 打包输出 ──────────────────────────────────────────────────
criterion = struct();
criterion.regimeID = regimeID;
criterion.regimeName = regimeName;
criterion.regimeNameCN = regimeNameCN;
criterion.mainMechanism = mainMechanism;
criterion.isTIVDominated = isTIVDominated;
criterion.isQuasiStaticDominated = isQuasiStaticDominated;
criterion.isTransitionSensitive = isTransitionSensitive;
criterion.recommendedResponseForPaper = recommendedResponse;
criterion.warningMessage = warningMessage;
criterion.explanationText = explanation;
criterion.alpha_dyn_val = alpha_dyn_val;
criterion.alpha_th_val = alpha_th_val;
criterion.DAF_val = DAF_val;
criterion.eRatio_f1 = eRatio_f1;
criterion.tauRiseUsed = tauRiseActual;
criterion.T1_used = 1/max(DAFResult.DAF_scan.f1_FEM, 1e-6);
criterion.config = cfg;
end

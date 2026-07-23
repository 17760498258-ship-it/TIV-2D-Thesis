function result = compute_multi_radiation_v23(params)
% compute_multi_radiation_v23 — Multi-source radiation audit + screening (v24 phase4 fix)
%
% FIXES:
%   - Table ColumnName aligned with Data columns
%   - "Total" → "Positive External Peak-Sum" (NOT simultaneous, NOT net)
%   - "TIV评估" → "Solar Peak-Input Fraction"
%   - Literature cases (LEO/GEO/DRO) vs Representative presets (SSO/MEO) separated
%   - 964/165/281 semantics explicitly labeled ABSORBED
%   - Peak surface and simultaneity audit added
%   - Figure titles corrected (no "Jiang" for SSO/MEO)

orbits  = {'LEO','GEO','DRO','SSO','MEO'};
labels  = {'LEO (508km)','GEO (35786km)','DRO (70000km)','SSO (600km)','MEO (20200km)'};
classes = {'LITERATURE_REPORTED','LITERATURE_REPORTED','LITERATURE_REPORTED',...
           'REPRESENTATIVE_PRESET','REPRESENTATIVE_PRESET'};
nO = length(orbits);

% ── Absorbed boundary fluxes (Jiang et al. literature values) ──
% These are ALREADY-ABSORBED values. Do NOT re-multiply by absorptivity.
sol_abs = zeros(1,nO); ir_abs = zeros(1,nO); alb_abs = zeros(1,nO);
is_literature = false(1,nO); is_preset = false(1,nO);
data_source = cell(1,nO); simultaneity = cell(1,nO);
surface_note = cell(1,nO); warnings = cell(1,nO);

for i = 1:nO
    switch orbits{i}
        case 'LEO'
            sol_abs(i)=964.4; ir_abs(i)=165.2; alb_abs(i)=280.7;
            is_literature(i)=true;
            data_source{i}='Jiang et al. (2025) — ABSORBED values';
            simultaneity{i}='Independent maxima — NOT verified simultaneous';
            surface_note{i}='Front surface (sun-facing at peak solar)';
        case 'GEO'
            sol_abs(i)=964.4; ir_abs(i)=1.0; alb_abs(i)=0.5;
            is_literature(i)=true;
            data_source{i}='Jiang et al. (2025) — ABSORBED values';
            simultaneity{i}='Independent maxima — NOT verified simultaneous';
            surface_note{i}='Front surface (sun-facing at peak solar)';
        case 'DRO'
            sol_abs(i)=964.4; ir_abs(i)=0.01; alb_abs(i)=0.01;
            is_literature(i)=true;
            data_source{i}='Jiang et al. (2025) CR3BP — ABSORBED values';
            simultaneity{i}='Independent maxima';
            surface_note{i}='Front surface';
            warnings{i}='DRO = Earth-Moon CR3BP orbit, NOT Earth-centered two-body.';
        case 'SSO'
            sol_abs(i)=1367*0.5*0.866; ir_abs(i)=150; alb_abs(i)=250;
            is_preset(i)=true;
            data_source{i}='REPRESENTATIVE PRESET (NOT Jiang) — geometry estimated';
            simultaneity{i}='Estimated maxima — unverified';
            surface_note{i}='Assumed front surface';
            warnings{i}='SSO values are representative presets, not literature-verified.';
        case 'MEO'
            sol_abs(i)=1367*0.5*0.6; ir_abs(i)=10; alb_abs(i)=5;
            is_preset(i)=true;
            data_source{i}='REPRESENTATIVE PRESET (NOT Jiang) — geometry estimated';
            simultaneity{i}='Estimated maxima — unverified';
            surface_note{i}='Assumed front surface';
            warnings{i}='MEO values are representative presets, not literature-verified.';
    end
end

% ── Derived screening quantities ──
peak_sum = sol_abs + ir_abs + alb_abs;  % Independent peak sum (NOT simultaneous)
sol_peak_frac = sol_abs ./ max(peak_sum, 1) * 100;  % Solar peak-input fraction

% Orbital energy fraction (approximate from peak * duty cycle)
sol_energy = sol_abs * 0.65; ir_energy = ir_abs; alb_energy = alb_abs * 0.65;
tot_energy = sol_energy + ir_energy + alb_energy;
sol_efrac = sol_energy ./ max(tot_energy, 1) * 100;
ir_efrac  = ir_energy ./ max(tot_energy, 1) * 100;
alb_efrac = alb_energy ./ max(tot_energy, 1) * 100;

% ── LEO time history (screening reconstruction with penumbra ramp) ──
t_leo = 0:50:11374;
Qs_leo = zeros(size(t_leo)); Qa_leo = zeros(size(t_leo));
orb_leo = orbit_presets('LEO');
for it = 1:length(t_leo)
    phase = mod(t_leo(it), orb_leo.period_s);
    if phase < orb_leo.penumbra_s
        frac = 1 - phase/orb_leo.penumbra_s;
        Qs_leo(it) = 964.4 * frac; Qa_leo(it) = 280.7 * frac;
    elseif phase < orb_leo.penumbra_s + orb_leo.umbra_s
        Qs_leo(it) = 0; Qa_leo(it) = 0;
    elseif phase < 2*orb_leo.penumbra_s + orb_leo.umbra_s
        frac = (phase - orb_leo.penumbra_s - orb_leo.umbra_s) / orb_leo.penumbra_s;
        Qs_leo(it) = 964.4 * frac; Qa_leo(it) = 280.7 * frac;
    else
        Qs_leo(it) = 964.4; Qa_leo(it) = 280.7;
    end
end
Qe_leo = 165.2 * 0.8 * ones(size(t_leo));  % constant IR approximation

% ── Table: aligned ColumnName count = data columns ──
% 14 columns
tbl = cell(nO, 14);
for i = 1:nO
    tbl{i,1}  = labels{i};                                    % Orbit
    tbl{i,2}  = classes{i};                                   % Source Type
    tbl{i,3}  = data_source{i};                               % Data Source
    tbl{i,4}  = sprintf('%.0f', sol_abs(i));                  % Solar Abs Peak
    tbl{i,5}  = sprintf('%.0f', ir_abs(i));                   % Earth IR Abs Peak
    tbl{i,6}  = sprintf('%.0f', alb_abs(i));                  % Albedo Abs Peak
    tbl{i,7}  = sprintf('%.0f', peak_sum(i));                 % Positive Ext Peak-Sum
    tbl{i,8}  = sprintf('%.0f%%', sol_peak_frac(i));          % Solar Peak-Input Frac
    tbl{i,9}  = sprintf('%.0f%%', sol_efrac(i));              % Solar Energy Frac
    tbl{i,10} = sprintf('%.0f%%', ir_efrac(i));               % IR Energy Frac
    tbl{i,11} = sprintf('%.0f%%', alb_efrac(i));               % Albedo Energy Frac
    tbl{i,12} = simultaneity{i};                              % Simultaneity
    tbl{i,13} = surface_note{i};                              % Surface
    if ~isempty(warnings{i})
        tbl{i,14} = warnings{i}(1:min(60,length(warnings{i}))); % Warning
    else
        tbl{i,14} = '';
    end
end

tbl_labels = {'Orbit','Source Type','Data Source',...
    'Solar Abs Peak (W/m^2)','Earth IR Abs Peak (W/m^2)','Albedo Abs Peak (W/m^2)',...
    'Positive Ext Peak-Sum (W/m^2)','Solar Peak-Input Fraction (%)',...
    'Solar Energy Fraction (%)','IR Energy Fraction (%)','Albedo Energy Fraction (%)',...
    'Peak Simultaneity','Surface','Warning'};

summary_cn = {
    '══════════════════════════════════════════════';
    '  多辐射源轨道热环境审计与筛查 (v24 phase4)';
    '══════════════════════════════════════════════'; '';
    '【1. 数据来源】';
    '  LEO/GEO/DRO: Jiang et al. (2025) 文献吸收值';
    '  SSO/MEO: 代表性预设 (非文献验证数据)';
    '  DRO: 地月CR3BP轨道, 非地心二体圆轨道'; '';
    '【2. 字段语义】';
    '  所有数值均为 ABSORBED (已乘表面吸收率)';
    '  禁止再次乘 alpha_s, alpha_IR 或视角因子';
    sprintf('  LEO: Qs_abs=%.0f, Qe_abs=%.0f, Qa_abs=%.0f W/m^2', sol_abs(1), ir_abs(1), alb_abs(1)); '';
    '【3. 峰值同时性】';
    '  三项峰值为独立最大值, 非同一时刻';
    sprintf('  Positive External Peak-Sum=%.0f W/m^2 (非瞬时总热流)', peak_sum(1));
    '  真实瞬时热流需轨道几何+姿态+时程计算'; '';
    '【4. 热流占比】';
    sprintf('  Solar Peak-Input Fraction = %.0f%% (峰值占比, 非TIV贡献)', sol_peak_frac(1));
    '  热流占比 ≠ TIV贡献占比';
    '  温度、热弯矩和位移需瞬态热—结构求解'; '';
    '【5. 未完成项】';
    '  双面热流 (front/back) — 未计算';
    '  向深空辐射散热 — 未计算';
    '  净热平衡 — 未计算';
    '  瞬态温度场 — 未运行';
    '  瞬态TIV — 未运行';
    '  源贡献分解 — 未运行';
    '══════════════════════════════════════════════';
};

result.orbits = orbits; result.labels = labels; result.classes = classes;
result.sol_abs = sol_abs; result.ir_abs = ir_abs; result.alb_abs = alb_abs;
result.peak_sum = peak_sum; result.sol_peak_frac = sol_peak_frac;
result.sol_efrac = sol_efrac; result.ir_efrac = ir_efrac; result.alb_efrac = alb_efrac;
result.is_literature = is_literature; result.is_preset = is_preset;
result.data_source = data_source; result.simultaneity = simultaneity;
result.t_leo = t_leo; result.Qs_leo = Qs_leo;
result.Qe_leo = Qe_leo; result.Qa_leo = Qa_leo;
result.table = tbl; result.table_labels = tbl_labels;
result.summary_cn = summary_cn;
end

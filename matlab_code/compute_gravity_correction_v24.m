function result = compute_gravity_correction_v24(params, modal)
% compute_gravity_correction_v24 — Gravity configuration audit + screening (v24 phase3)
%
% UNIFIED: Cf_ground_to_orbit = f_orbit / f_ground
%          Cf_orbit_to_ground = f_ground / f_orbit
%
% DATA LEVELS:
%   'definition'           — trivial identity (orbit=orbit)
%   'LEGACY_BEAM_COLUMN'   — analytical sqrt(1±P/Pcr) formula (no FEM)
%   'PRESTRESSED_FEM'      — geometric stiffness + eigenvalue solve (NOT YET)
%   'NONLINEAR_EQUILIBRIUM'— static solve on deformed config (NOT YET)
%   'LITERATURE_REFERENCE' — independent specimen data only
%   'NOT_MODELED'          — no valid model available
%
% FIXES (phase3):
%   - P_tip → P_eff_legacy + separate P_tip_weight and W_beam
%   - Cf always displayed as Cf_go and Cf_og pair
%   - All invalid states explicitly shown as 'N/A' or NaN (never 0)
%   - Fan ref stored separately as literature_reference

if nargin < 2, modal = solve_structural_modes(params); end
f_orbit = modal.frequencies(1); omega_o = modal.omega(1);
L = modal.L; E = modal.E; Iy = modal.Iy; A = modal.A; rho_mod = modal.rho;
beam_mass = modal.beam_mass; Mtip = modal.tip_mass;
g = 9.80665;
if isfield(params,'g'), g=params.g; end
validateattributes(g,{'numeric'},{'scalar','finite','nonnegative'});

% Explicit load decomposition
P_tip_weight = Mtip * g;
W_beam = beam_mass * g;
P_eff_legacy = Mtip*g + beam_mass/2*g;  % legacy effective axial load

bb = evaluate_boley(params, modal);
tau_th = bb.tau_th_classical;

P_cr_euler = pi^2 * E * Iy / (4 * L^2);

configs = {'Orbit reference','Vertical tension','Vertical compression',...
    'Horizontal cantilever','Suspended','Fan ref. (L=2.05m, independent)'};
cases = {'orbit','vert_tension','vert_compress','horizontal','suspended','fan_ref'};
nC = length(configs);

f_gr = nan(1,nC); f_orb_v = nan(1,nC);
f_gr_fem = nan(1,nC);  % prestressed FEM frequency (v22 phase4)
Cf_go = nan(1,nC); Cf_og = nan(1,nC);
Cf_go_fem = nan(1,nC); Cf_og_fem = nan(1,nC);
stab_s = cell(1,nC); valid_f = false(1,nC);
B_gr = nan(1,nC); B_orb = nan(1,nC); DAF_gr = nan(1,nC); DAF_orb = nan(1,nC);
P_rat = nan(1,nC); model_l = cell(1,nC); warn_c = cell(1,nC);
case_t = cell(1,nC); amp_gr = nan(1,nC); amp_orb = nan(1,nC); amp_rat = nan(1,nC);
data_src = cell(1,nC); val_status = cell(1,nC);
data_level = cell(1,nC);
legacy_fem_err = nan(1,nC);  % legacy vs FEM relative error [%]
has_prestressed_fem = false(1,nC);
static_deflection_m = nan(1,nC);
prestress_details = cell(1,nC);

for i = 1:nC
    case_t{i} = 'current_model';
    data_level{i} = 'SCREENING_ONLY';
    switch cases{i}
        case 'orbit'
            f_orb_v(i)=f_orbit; f_gr(i)=f_orbit; f_gr_fem(i)=f_orbit;
            Cf_go(i)=1; Cf_og(i)=1;
            Cf_go_fem(i)=1; Cf_og_fem(i)=1;
            valid_f(i)=true; stab_s{i}='stable'; model_l{i}='zero-gravity reference';
            data_src{i}='definition'; val_status{i}='VERIFIED';
            data_level{i}='definition';

        case 'vert_tension'
            % Legacy beam-column estimate
            P_rat(i)=P_eff_legacy/P_cr_euler;
            stiff_r=sqrt(1+P_eff_legacy/max(P_cr_euler,1e-15));
            f_gr(i)=stiff_r*f_orbit; f_orb_v(i)=f_orbit;
            Cf_go(i)=f_orbit/f_gr(i); Cf_og(i)=1/Cf_go(i);
            valid_f(i)=true; stab_s{i}='stable (tension)';
            model_l{i}='LEGACY_BEAM_COLUMN (uniform P_eff)';
            data_src{i}='Euler buckling analogy'; val_status{i}='PARTIALLY_VERIFIED';
            data_level{i}='LEGACY_BEAM_COLUMN';
            % Prestressed FEM with variable N(x)
            try
                N_tension = @(x) Mtip*g + rho_mod*A*g*(L - x);
                ps_result = solve_prestressed_modal(params, N_tension);
                if ps_result.valid && ps_result.f1_hz > 0
                    f_gr_fem(i) = ps_result.f1_hz;
                    has_prestressed_fem(i) = true;
                    legacy_fem_err(i) = abs(f_gr(i) - f_gr_fem(i)) / f_gr_fem(i) * 100;
                    Cf_go_fem(i)=f_orbit/f_gr_fem(i);
                    Cf_og_fem(i)=1/Cf_go_fem(i);
                    prestress_details{i}=ps_result;
                    data_level{i}='PRESTRESSED_FEM';
                    model_l{i}='VARIABLE_AXIAL_FORCE_PRESTRESSED_FEM';
                end
            catch ME_fem
                warn_c{i} = [warn_c{i} ' | FEM: ' ME_fem.message];
            end

        case 'vert_compress'
            P_rat(i)=P_eff_legacy/P_cr_euler;
            if P_eff_legacy>=0.95*P_cr_euler
                valid_f(i)=false; stab_s{i}='BUCKLED';
                model_l{i}='STRAIGHT_CONFIG_UNSTABLE';
                val_status{i}='INVALID';
                data_level{i}='POST_BUCKLING_NOT_RUN';
                warn_c{i}=sprintf('P_eff/Pcr=%.2f>=0.95: STRAIGHT STATE UNSTABLE. Post-buckling not run.',P_rat(i));
                continue;
            elseif P_eff_legacy>=0.8*P_cr_euler
                stab_s{i}='near_buckling'; val_status{i}='BUCKLED';
            else; stab_s{i}='stable (compression)'; val_status{i}='PARTIALLY_VERIFIED'; end
            soft_r=sqrt(max(0,1-P_eff_legacy/max(P_cr_euler,1e-15)));
            f_gr(i)=soft_r*f_orbit; f_orb_v(i)=f_orbit;
            Cf_go(i)=f_orbit/max(f_gr(i),1e-10); Cf_og(i)=1/max(Cf_go(i),1e-10);
            valid_f(i)=(soft_r>1e-10); model_l{i}='LEGACY_BEAM_COLUMN (compression softening)';
            data_src{i}='Euler buckling analogy'; data_level{i}='LEGACY_BEAM_COLUMN';
            try
                N_compression = @(x) -(Mtip*g + rho_mod*A*g*(L-x));
                ps_result = solve_prestressed_modal(params,N_compression);
                prestress_details{i}=ps_result;
                if ps_result.valid && ps_result.f1_hz>0
                    f_gr_fem(i)=ps_result.f1_hz;
                    has_prestressed_fem(i)=true;
                    legacy_fem_err(i)=abs(f_gr(i)-f_gr_fem(i))/f_gr_fem(i)*100;
                    Cf_go_fem(i)=f_orbit/f_gr_fem(i);
                    Cf_og_fem(i)=1/Cf_go_fem(i);
                    data_level{i}='PRESTRESSED_FEM';
                    model_l{i}='VARIABLE_AXIAL_FORCE_PRESTRESSED_FEM';
                else
                    valid_f(i)=false;
                    stab_s{i}='BUCKLED_OR_NONPOSITIVE_TANGENT_MODE';
                    warn_c{i}=ps_result.warning;
                end
            catch ME_fem
                warn_c{i}=[warn_c{i} ' | FEM: ' ME_fem.message];
            end

        case 'horizontal'
            valid_f(i)=false; stab_s{i}='not modeled';
            model_l{i}='UNVERIFIED — requires nonlinear static equilibrium';
            val_status{i}='SCREENING_ONLY'; data_level{i}='NOT_MODELED';
            warn_c{i}='Horizontal gravity needs nonlinear static solve + prestressed modal. Not implemented.';
            data_src{i}='NOT_APPLICABLE';
            static_deflection_m(i)=Mtip*g*L^3/(3*E*Iy)+rho_mod*A*g*L^4/(8*E*Iy);
            warn_c{i}=sprintf(['Linear small-deflection screening gives %.6g m, but ', ...
                'frequency/TIV correction requires nonlinear equilibrium.'],static_deflection_m(i));

        case 'suspended'
            valid_f(i)=false; stab_s{i}='not modeled';
            model_l{i}='NOT_MODELED — missing suspension parameters';
            val_status{i}='NOT_MODELED'; data_level{i}='PARAMETERS_REQUIRED';
            warn_c{i}='Suspension requires wire count, stiffness, positions. Not implemented.';
            data_src{i}='NOT_APPLICABLE';

        case 'fan_ref'
            case_t{i}='literature_reference';
            f_orb_v(i)=0.188; f_gr(i)=0.422;
            Cf_go(i)=0.188/0.422; Cf_og(i)=0.422/0.188;
            valid_f(i)=true; stab_s{i}='stable (tension)';
            model_l{i}='INDEPENDENT LITERATURE (L=2.05m, NOT current structure)';
            data_src{i}='Fan et al. (2020) doctoral dissertation';
            val_status{i}='INDEPENDENT_REFERENCE_ONLY'; data_level{i}='LITERATURE_REFERENCE';
            warn_c{i}='Fan ref: L=2.05m 304SS vertical hanging. Do NOT apply to current 5.91m structure.';
    end

    % Boley screening (analytical only, not FEM)
    if valid_f(i) && strcmp(case_t{i},'current_model') && f_gr(i)>1e-10 && f_orb_v(i)>1e-10
        B_gr(i)=2*pi*f_gr(i)*tau_th; B_orb(i)=2*pi*f_orb_v(i)*tau_th;
        DAF_gr(i)=1+1/sqrt(1+B_gr(i)^2); DAF_orb(i)=1+1/sqrt(1+B_orb(i)^2);
    end
end

% Table with explicit column names (no TeX in uitable headers)
tbl_labels = {'CaseType','Configuration','ModelLevel','Valid','Stability',...
    'g/g0','GravityDir','P_tip_weight_N','W_beam_N','P_eff_legacy_N',...
    'P_over_Pcr','f_ground_legacy_Hz','f_ground_FEM_Hz','f_orbit_Hz','Cf_go','Cf_og',...
    'Cf_go_FEM','Cf_og_FEM','Legacy-FEM_err_%','StaticDeflection_m', ...
    'B_ground_screen','B_orbit_screen','DAF_screen_ground','DAF_screen_orbit',...
    'PeakGroundTIV_mm','PeakOrbitTIV_mm','DataLevel','DataSource','Warning'};
tbl = cell(nC, length(tbl_labels));
for i = 1:nC
    tbl{i,1}=case_t{i}; tbl{i,2}=configs{i}; tbl{i,3}=model_l{i};
    tbl{i,4}=iif_g4(valid_f(i),'OK','INVALID'); tbl{i,5}=stab_s{i};
    tbl{i,6}=iif_g4(valid_f(i)||strcmp(case_t{i},'literature_reference'),'1.0','N/A');
    tbl{i,7}=cases{i};
    tbl{i,8}=iif_g4(isfinite(P_tip_weight),sprintf('%.2f',P_tip_weight),'N/A');
    tbl{i,9}=iif_g4(isfinite(W_beam),sprintf('%.4f',W_beam),'N/A');
    tbl{i,10}=iif_g4(isfinite(P_eff_legacy),sprintf('%.4f',P_eff_legacy),'N/A');
    tbl{i,11}=iif_g4(isfinite(P_rat(i)),sprintf('%.4f',P_rat(i)),'N/A');
    tbl{i,12}=iif_g4(isfinite(f_gr(i)),sprintf('%.6f',f_gr(i)),'N/A');
    tbl{i,13}=iif_g4(isfinite(f_gr_fem(i)),sprintf('%.6f',f_gr_fem(i)),'N/A');
    tbl{i,14}=iif_g4(isfinite(f_orb_v(i)),sprintf('%.6f',f_orb_v(i)),'N/A');
    tbl{i,15}=iif_g4(isfinite(Cf_go(i)),sprintf('%.4f',Cf_go(i)),'N/A');
    tbl{i,16}=iif_g4(isfinite(Cf_og(i)),sprintf('%.4f',Cf_og(i)),'N/A');
    tbl{i,17}=iif_g4(isfinite(Cf_go_fem(i)),sprintf('%.4f',Cf_go_fem(i)),'N/A');
    tbl{i,18}=iif_g4(isfinite(Cf_og_fem(i)),sprintf('%.4f',Cf_og_fem(i)),'N/A');
    tbl{i,19}=iif_g4(isfinite(legacy_fem_err(i)),sprintf('%.2f',legacy_fem_err(i)),'N/A');
    tbl{i,20}=iif_g4(isfinite(static_deflection_m(i)),sprintf('%.6g',static_deflection_m(i)),'N/A');
    tbl{i,21}=iif_g4(isfinite(B_gr(i)),sprintf('%.2f',B_gr(i)),'N/A');
    tbl{i,22}=iif_g4(isfinite(B_orb(i)),sprintf('%.2f',B_orb(i)),'N/A');
    tbl{i,23}=iif_g4(isfinite(DAF_gr(i)),sprintf('%.4f',DAF_gr(i)),'N/A');
    tbl{i,24}=iif_g4(isfinite(DAF_orb(i)),sprintf('%.4f',DAF_orb(i)),'N/A');
    tbl{i,25}='N/A'; tbl{i,26}='N/A';  % TIV amplitudes — not run
    tbl{i,27}=data_level{i}; tbl{i,28}=data_src{i};
    tbl{i,29}=iif_g4(~isempty(warn_c{i}),warn_c{i},'');
end

summary_cn = {
    '══════════════════════════════════════════════';
    '  重力构型审计与地面—在轨修正 — 自动总结';
    '══════════════════════════════════════════════'; '';
    '【1. 分析等级】';
    sprintf('  变轴力几何刚度FEM有效构型: %d/%d；瞬态TIV未运行。',sum(has_prestressed_fem),nC);
    '  水平构型尚未运行非线性静平衡；线性挠度仅作适用性报警。'; '';
    '【2. 当前结构基准】';
    sprintf('  f_orbit = %.6f Hz', f_orbit);
    sprintf('  P_cr(Euler, pinned-free) = %.2f N', P_cr_euler);
    sprintf('  梁质量 = %.4f kg, M_tip = %.1f kg', beam_mass, Mtip);
    sprintf('  P_tip_weight = %.2f N, W_beam = %.4f N', P_tip_weight, W_beam);
    sprintf('  P_eff_legacy = Mtip*g + 0.5*m_beam*g = %.4f N', P_eff_legacy); '';
    '【3. 频率修正定义】';
    '  Cf_ground_to_orbit = f_orbit / f_ground';
    '  Cf_orbit_to_ground = f_ground / f_orbit';
    '  Cf_go * Cf_og = 1 (identity audit)'; '';
    '【4. 各构型】';
    '  竖直受拉: LEGACY_BEAM_COLUMN, f=sqrt(1+P/Pcr)*f_orbit';
    '  竖直受压: P/Pcr>=0.95 → BUCKLED (直构型失稳)';
    '  水平悬臂: NOT_MODELED — 需要非线性静平衡';
    '  悬吊: PARAMETERS_REQUIRED — 需要悬丝参数';
    sprintf('  Fan参考: 独立文献 L=2.05m, Cf_go=%.4f', 0.188/0.422); '';
    '【5. 适用性与限制】';
    '  • 竖直构型组装了变轴力几何刚度；解析beam-column保留作交叉筛查';
    '  • B_ground/B_orbit/DAF为解析筛选，非FEM提取';
    '  • P/Pcr>=0.95为程序保守阈值，非精确临界';
    '  • 无时域TIV计算 → A_ground/A_orbit均为N/A';
    '  • Fan参考为独立试件，不适用于当前5.91m结构'; '';
    '【6. 工程建议】';
    '  → 当前可进行: 解析beam-column筛选';
    '  → 需要实现: 变轴力几何刚度FEM';
    '  → 需要实现: 水平悬臂非线性静平衡';
    '  → 不能进行: 地面—在轨位移修正 (需要瞬态TIV)';
    '══════════════════════════════════════════════';
};

result = struct();
result.configs = configs; result.cases = cases; result.case_type = case_t;
result.f_orbit_Hz = f_orbit;
result.P_cr_euler = P_cr_euler;
result.P_tip_weight = P_tip_weight;
result.W_beam = W_beam;
result.P_eff_legacy = P_eff_legacy;
result.tau_th = tau_th;
result.f_ground = f_gr; result.f_orbit = f_orb_v;
result.f_ground_fem = f_gr_fem;  % phase4: prestressed FEM frequencies
result.has_prestressed_fem = has_prestressed_fem;
result.prestress_details = prestress_details;
result.legacy_fem_error_pct = legacy_fem_err;
result.Cf_go = Cf_go; result.Cf_og = Cf_og; result.valid = valid_f;
result.Cf_go_fem = Cf_go_fem; result.Cf_og_fem = Cf_og_fem;
result.static_deflection_m = static_deflection_m;
result.stability_status = stab_s; result.P_ratio = P_rat;
result.B_ground = B_gr; result.B_orbit = B_orb;
result.DAF_ground = DAF_gr; result.DAF_orbit = DAF_orb;
result.model_level = model_l; result.data_level = data_level;
result.warnings = warn_c; result.data_source = data_src;
result.val_status = val_status;
result.table = tbl; result.table_labels = tbl_labels;
result.summary_cn = summary_cn;
result.has_FEM = any(has_prestressed_fem);
result.status = 'PRESTRESSED_MODAL_PARTIAL_NO_TRANSIENT_TIV';
result.units = tiv_units_schema();
end
function s=iif_g4(cond,t,f); if cond; s=t; else; s=f; end; end

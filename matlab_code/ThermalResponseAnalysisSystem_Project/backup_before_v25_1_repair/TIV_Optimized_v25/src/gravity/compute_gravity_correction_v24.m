function result = compute_gravity_correction_v24(params, modal)
% compute_gravity_correction_v24 — Gravity correction with proper models (v24)
% UNIFIED: Cf_ground_to_orbit = f_orbit / f_ground
% Fan reference: INDEPENDENT specimen — Cf NOT applied to current structure.
% Horizontal: UNVERIFIED without nonlinear static equilibrium.
% Suspended: NOT_MODELED without suspension parameters.

if nargin < 2, modal = solve_structural_modes(params); end
f_orbit = modal.frequencies(1); omega_o = modal.omega(1);
L = modal.L; E = modal.E; Iy = modal.Iy; A = modal.A; rho_mod = modal.rho;
beam_mass = modal.beam_mass; Mtip = modal.tip_mass; total_mass = modal.total_mass;
g = 9.81;

try; bb = evaluate_boley(params, modal); tau_th = bb.tau_th_classical;
catch; tau_th = NaN; end

P_cr = pi^2 * E * Iy / (4 * L^2);

configs = {'Orbit reference','Vertical tension','Vertical compression',...
    'Horizontal','Suspended','Fan ref. (L=2.05m)'};
cases = {'orbit','vert_tension','vert_compress','horizontal','suspended','fan_ref'};
nC = length(configs);

f_gr = nan(1,nC); f_orb_v = zeros(1,nC);
Cf_go = nan(1,nC); Cf_og = nan(1,nC);  % ground->orbit and orbit->ground
stab_s = cell(1,nC); valid_f = false(1,nC);
B_gr = nan(1,nC); B_orb = nan(1,nC); DAF_gr = nan(1,nC); DAF_orb = nan(1,nC);
P_rat = nan(1,nC); model_l = cell(1,nC); warn_c = cell(1,nC);
case_t = cell(1,nC); amp_gr = nan(1,nC); amp_orb = nan(1,nC); amp_rat = nan(1,nC);
data_src = cell(1,nC); val_status = cell(1,nC);

for i = 1:nC
    case_t{i} = 'current_model';
    switch cases{i}
        case 'orbit'
            f_orb_v(i)=f_orbit; f_gr(i)=f_orbit; Cf_go(i)=1; Cf_og(i)=1;
            valid_f(i)=true; stab_s{i}='stable'; model_l{i}='reference';
            data_src{i}='definition'; val_status{i}='VERIFIED';

        case 'vert_tension'
            P_avg=(Mtip+beam_mass/2)*g; P_rat(i)=P_avg/P_cr;
            stiff_r=sqrt(1+P_avg/max(P_cr,1e-15));
            f_gr(i)=stiff_r*f_orbit; f_orb_v(i)=f_orbit;
            Cf_go(i)=f_orbit/f_gr(i); Cf_og(i)=1/Cf_go(i);
            valid_f(i)=true; stab_s{i}='stable';
            model_l{i}='prestressed (tension stiffening)';
            data_src{i}='Euler buckling analogy'; val_status{i}='PARTIALLY_VERIFIED';

        case 'vert_compress'
            P_avg=(Mtip+beam_mass/2)*g; P_rat(i)=P_avg/P_cr;
            if P_avg>=0.95*P_cr
                valid_f(i)=false; stab_s{i}='BUCKLED';
                model_l{i}='failed'; val_status{i}='INVALID';
                warn_c{i}=sprintf('P/Pcr=%.2f>0.95: BUCKLED. No valid frequency.',P_rat(i));
                continue;
            elseif P_avg>=0.8*P_cr
                stab_s{i}='near_buckling'; val_status{i}='BUCKLED';
            else; stab_s{i}='stable'; val_status{i}='PARTIALLY_VERIFIED'; end
            soft_r=sqrt(max(0,1-P_avg/max(P_cr,1e-15)));
            f_gr(i)=soft_r*f_orbit; f_orb_v(i)=f_orbit;
            Cf_go(i)=f_orbit/max(f_gr(i),1e-10); Cf_og(i)=1/Cf_go(i);
            valid_f(i)=(soft_r>1e-10); model_l{i}='prestressed (compression softening)';
            data_src{i}='Euler buckling analogy';

        case 'horizontal'
            valid_f(i)=false; stab_s{i}='not modeled';
            model_l{i}='UNVERIFIED_HORIZONTAL_MODEL';
            val_status{i}='SCREENING_ONLY';
            warn_c{i}='Horizontal requires nonlinear static equilibrium. Not implemented.';
            data_src{i}='NOT_APPLICABLE';

        case 'suspended'
            valid_f(i)=false; stab_s{i}='not modeled';
            model_l{i}='NOT_MODELED (missing suspension parameters)';
            val_status{i}='NOT_MODELED';
            warn_c{i}='Suspension requires string count, stiffness, positions. Not implemented.';
            data_src{i}='NOT_APPLICABLE';

        case 'fan_ref'
            case_t{i}='literature_reference';
            f_orb_v(i)=0.188; f_gr(i)=0.422;
            Cf_go(i)=0.188/0.422; Cf_og(i)=0.422/0.188;
            valid_f(i)=true; stab_s{i}='stable';
            model_l{i}='independent literature (L=2.05m, NOT current geometry)';
            data_src{i}='Fan et al. (2020)'; val_status{i}='VERIFIED';
            warn_c{i}='Fan ref: L=2.05m. Do NOT apply Cf to current 5.91m structure.';
    end

    if valid_f(i) && strcmp(case_t{i},'current_model') && f_gr(i)>1e-10 && f_orb_v(i)>1e-10
        B_gr(i)=2*pi*f_gr(i)*tau_th; B_orb(i)=2*pi*f_orb_v(i)*tau_th;
        DAF_gr(i)=1+1/sqrt(1+B_gr(i)^2); DAF_orb(i)=1+1/sqrt(1+B_orb(i)^2);
    end
end

% Table (23 columns)
tbl=cell(nC,23);
for i=1:nC
    tbl{i,1}=case_t{i}; tbl{i,2}=configs{i}; tbl{i,3}=model_l{i};
    tbl{i,4}=iif_g4(valid_f(i),'OK','INVALID'); tbl{i,5}=stab_s{i};
    tbl{i,6}='1.0'; tbl{i,7}=cases{i};
    tbl{i,8}=iif_g4(~isnan(P_rat(i)),sprintf('%.4f',(Mtip+beam_mass/2)*g),'N/A');
    tbl{i,9}=iif_g4(~isnan(P_rat(i)),sprintf('%.4f',beam_mass*g),'N/A');
    tbl{i,10}=iif_g4(~isnan(P_rat(i)),sprintf('%.3f',P_rat(i)),'N/A');
    tbl{i,11}=iif_g4(~isnan(f_gr(i)),sprintf('%.6f',f_gr(i)),'N/A');
    tbl{i,12}=iif_g4(~isnan(f_orb_v(i)),sprintf('%.6f',f_orb_v(i)),'N/A');
    tbl{i,13}=iif_g4(~isnan(Cf_go(i)),sprintf('%.4f',Cf_go(i)),'N/A');
    tbl{i,14}=iif_g4(~isnan(Cf_og(i)),sprintf('%.4f',Cf_og(i)),'N/A');
    tbl{i,15}=iif_g4(~isnan(B_gr(i)),sprintf('%.2f',B_gr(i)),'N/A');
    tbl{i,16}=iif_g4(~isnan(B_orb(i)),sprintf('%.2f',B_orb(i)),'N/A');
    tbl{i,17}=iif_g4(~isnan(DAF_gr(i)),sprintf('%.4f',DAF_gr(i)),'N/A');
    tbl{i,18}=iif_g4(~isnan(DAF_orb(i)),sprintf('%.4f',DAF_orb(i)),'N/A');
    tbl{i,19}='N/A'; tbl{i,20}='N/A'; tbl{i,21}='N/A';  % amplitude fields
    tbl{i,22}=data_src{i}; tbl{i,23}=val_status{i};
    if ~isempty(warn_c{i}), tbl{i,23}=[tbl{i,23} ' | ' warn_c{i}(1:min(40,length(warn_c{i})))]; end
end

summary_cn={
    '===== 重力修正分析总结 (v24) =====';'';
    sprintf('在轨参考: f_orbit=%.6f Hz, P_cr(Euler)=%.2f N',f_orbit,P_cr);'';
    '--- 统一定义 ---';
    'Cf_ground_to_orbit = f_orbit/f_ground  (<1 表示地面频率更高)';
    'Cf_orbit_to_ground = f_ground/f_orbit  (>1 表示地面频率更高)';'';
    '--- 各工况 ---';
    '1. 竖直受拉: 重力产生轴向拉力，频率升高，Cf_go<1。';
    '2. 竖直受压: 重力产生轴向压力，P/Pcr>=0.95 时 BUCKLED。';
    '3. 水平悬臂: UNVERIFIED — 需要非线性静平衡，当前未实现。';
    '4. 悬吊: NOT_MODELED — 需要吊丝参数，当前未建模。';
    '5. Fan参考: 独立文献试件 (L=2.05m)，Cf_go≈0.445，不适用于当前结构。';'';
    '--- 重要提示 ---';
    'Cf不可用f²关系换算为位移修正。振幅需由热-结构时域求解。';
};

result.configs=configs; result.cases=cases; result.case_type=case_t;
result.f_orbit_Hz=f_orbit; result.P_cr=P_cr; result.tau_th=tau_th;
result.f_ground=f_gr; result.f_orbit=f_orb_v;
result.Cf_go=Cf_go; result.Cf_og=Cf_og; result.valid=valid_f;
result.stability_status=stab_s; result.P_ratio=P_rat;
result.B_ground=B_gr; result.B_orbit=B_orb;
result.DAF_ground=DAF_gr; result.DAF_orbit=DAF_orb;
result.model_level=model_l; result.warnings=warn_c;
result.data_source=data_src; result.val_status=val_status;
result.table=tbl; result.summary_cn=summary_cn;
result.has_FEM=false; result.status='SCREENING_ONLY';
end
function s=iif_g4(cond,t,f); if cond; s=t; else; s=f; end; end

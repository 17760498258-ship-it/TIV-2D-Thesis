function result = compute_gravity_correction_v23(params, modal)
% compute_gravity_correction_v23 — Gravity correction with stability check (v23)
% Cf = f_orbit / f_ground (unified definition)
% Vertical compression near buckling → NaN, not 5.57e8
% Fan reference: independent specimen, not applied to current geometry

if nargin < 2, modal = solve_structural_modes(params); end
f_orbit = modal.frequencies(1);
omega_o = modal.omega(1);
L = modal.L; E = modal.E; Iy = modal.Iy; A = modal.A; rho = modal.rho;
beam_mass = modal.beam_mass; Mtip = modal.tip_mass;
total_mass = modal.total_mass; g = 9.81;

% Classical thermal time
try; bb = evaluate_boley(params, modal); tau_th = bb.tau_th_classical;
catch; tau_th = rho*params.c*(params.d/2)^2/params.k; end

% Euler critical load
P_cr = pi^2 * E * Iy / (4 * L^2);

configs = {'Orbit reference','Vertical tension','Vertical compression',...
    'Horizontal (simplified)','Suspended (no model)','Fan ref. (L=2.05m)'};
cases = {'orbit','vert_tension','vert_compress','horizontal','suspended','fan_ref'};
nC = length(configs);

% Pre-allocate
f_gr = nan(1,nC); f_orb = zeros(1,nC); Cf_v = nan(1,nC);
stab_status = cell(1,nC); valid_fl = false(1,nC);
B_gr = nan(1,nC); B_orb = nan(1,nC);
DAF_gr = nan(1,nC); DAF_orb = nan(1,nC);
P_ratio = nan(1,nC); lam_min = nan(1,nC);
model_lv = cell(1,nC); warnings = cell(1,nC);
case_type = cell(1,nC);

for i = 1:nC
    case_type{i} = 'current_model';
    switch cases{i}
        case 'orbit'
            f_orb(i) = f_orbit; f_gr(i) = f_orbit;
            Cf_v(i) = 1; valid_fl(i) = true;
            stab_status{i} = 'stable';
            model_lv{i} = 'reference';

        case 'vert_tension'
            % N(x) = Mtip*g + rho*A*g*(L-x), average ≅ (Mtip + beam_mass/2)*g
            P_avg = (Mtip + beam_mass/2) * g;
            stiff_ratio = sqrt(1 + P_avg/max(P_cr,1e-15));
            f_gr(i) = stiff_ratio * f_orbit;
            f_orb(i) = f_orbit;
            Cf_v(i) = f_orbit / max(f_gr(i),1e-10);
            P_ratio(i) = P_avg / P_cr;
            valid_fl(i) = true; stab_status{i} = 'stable';
            model_lv{i} = 'prestressed (tension stiffening)';

        case 'vert_compress'
            P_avg = (Mtip + beam_mass/2) * g;
            P_ratio(i) = P_avg / P_cr;
            if P_avg >= 0.95 * P_cr
                valid_fl(i) = false; stab_status{i} = 'unstable (buckling)';
                model_lv{i} = 'failed';
                warnings{i} = sprintf('P/Pcr=%.2f > 0.95 — buckling. Cf=NaN.', P_ratio(i));
                continue;
            elseif P_avg >= 0.8 * P_cr
                stab_status{i} = 'near_buckling';
                warnings{i} = sprintf('P/Pcr=%.2f > 0.8 — near buckling.', P_ratio(i));
            else
                stab_status{i} = 'stable';
            end
            soft_ratio = sqrt(max(0, 1 - P_avg/max(P_cr,1e-15)));
            f_gr(i) = soft_ratio * f_orbit;
            f_orb(i) = f_orbit;
            Cf_v(i) = f_orbit / max(f_gr(i),1e-10);
            valid_fl(i) = (soft_ratio > 1e-10);
            model_lv{i} = 'prestressed (compression softening)';

        case 'horizontal'
            % Simplified — NOT valid for publication without full static equilibrium
            sag_factor = 1 + (total_mass * g * L^3) / (8 * E * Iy);
            f_gr(i) = f_orbit / sqrt(sag_factor);
            f_orb(i) = f_orbit;
            Cf_v(i) = f_orbit / max(f_gr(i),1e-10);
            valid_fl(i) = true; stab_status{i} = 'stable';
            model_lv{i} = 'simplified sag estimate — NOT for publication';
            warnings{i} = 'Full static equilibrium + tangent stiffness required for publication.';

        case 'suspended'
            valid_fl(i) = false; stab_status{i} = 'not modeled';
            model_lv{i} = 'failed';
            warnings{i} = 'Suspension system not modeled. Cannot return Cf=1.';

        case 'fan_ref'
            case_type{i} = 'literature_reference';
            f_orb(i) = 0.188; f_gr(i) = 0.422;
            Cf_v(i) = 0.188 / 0.422;  % = 0.445
            valid_fl(i) = true; stab_status{i} = 'stable';
            model_lv{i} = 'independent literature specimen (L=2.05m, NOT current geometry)';
            warnings{i} = 'Fan reference: L=2.05m, f_orbit=0.188Hz, f_ground=0.422Hz. Do NOT apply Cf to current structure.';
    end

    % Boley per frequency (only if valid and current model)
    if valid_fl(i) && strcmp(case_type{i},'current_model') && f_gr(i) > 1e-10 && f_orb(i) > 1e-10
        B_gr(i) = 2*pi*f_gr(i)*tau_th;
        B_orb(i) = 2*pi*f_orb(i)*tau_th;
        DAF_gr(i) = 1 + 1/sqrt(1+B_gr(i)^2);
        DAF_orb(i) = 1 + 1/sqrt(1+B_orb(i)^2);
    end
end

% Table
tbl = cell(nC, 9);
for i = 1:nC
    tbl{i,1} = case_type{i};
    tbl{i,2} = configs{i};
    tbl{i,3} = iif_gv3(valid_fl(i), 'OK', 'INVALID');
    tbl{i,4} = stab_status{i};
    tbl{i,5} = iif_gv3(~isnan(f_gr(i)), sprintf('%.4f',f_gr(i)*1000), 'N/A');
    tbl{i,6} = iif_gv3(~isnan(Cf_v(i)), sprintf('%.4f',Cf_v(i)), 'N/A');
    tbl{i,7} = model_lv{i};
    if ~isempty(warnings{i})
        tbl{i,8} = warnings{i}(1:min(60,length(warnings{i})));
    else; tbl{i,8} = ''; end
    tbl{i,9} = iif_gv3(~isnan(P_ratio(i)), sprintf('%.2f',P_ratio(i)), '');
end

% Chinese summary
summary_cn = {
    '===== 重力修正分析总结 (v23) ====='; '';
    sprintf('在轨参考频率 f_orbit = %.6f Hz', f_orbit);
    sprintf('Euler 屈曲临界载荷 P_cr = %.2f N', P_cr); '';
    '--- 统一定义 ---';
    'Cf = f_orbit / f_ground'; '';
    '--- 各工况说明 ---';
    '1. 竖直受拉：重力产生轴向拉力，频率升高，Cf < 1。';
    '2. 竖直受压：重力产生轴向压力，接近屈曲时Cf无效(返回NaN)。';
    '3. 水平悬臂：简化下垂估计，非出版物级结果。';
    '4. 悬吊补偿：吊丝系统未建模，无法计算Cf。';
    '5. Fan参考(独立文献试件)：L=2.05m, f_orbit=0.188Hz, f_ground=0.422Hz, Cf=0.445。'; '';
    '--- 重要提示 ---';
    '1. Cf不能以f²关系换算为位移修正。';
    '2. 文献参考Cf不可直接应用于当前结构。';
    '3. 最终TIV对比需完整重力预载+热-结构时程。';
};

result.configs = configs; result.cases = cases;
result.case_type = case_type;
result.f_orbit_Hz = f_orbit;
result.Euler_P_cr = P_cr;
result.tau_th = tau_th;
result.f_ground = f_gr; result.f_orbit = f_orb;
result.Cf = Cf_v; result.valid = valid_fl;
result.stability_status = stab_status;
result.P_ratio = P_ratio; result.lambda_min = lam_min;
result.B_ground = B_gr; result.B_orbit = B_orb;
result.DAF_ground = DAF_gr; result.DAF_orbit = DAF_orb;
result.model_level = model_lv; result.warnings = warnings;
result.table = tbl; result.summary_cn = summary_cn;
end

function s = iif_gv3(cond, t, f)
if cond; s = t; else; s = f; end
end

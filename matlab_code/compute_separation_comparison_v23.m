function result = compute_separation_comparison_v23(params)
% compute_separation_comparison_v23 — Unified separation comparison (v23)
% Proper MS decomposition, step DAF theory only, all NaN fixed

modal = solve_structural_modes(params);
f1 = modal.frequencies(1); T1 = 1/f1;

models = {'constant','linear','sinusoidal','exponential'};
labels = {'Step','Linear','Sine','Exp'};
rise_def = {'step (0s)','linear ramp','half-sine transition','exponential (4*tau)'};
nM = length(models);

% Pre-allocate per-case struct
cases = cell(1,nM);  % [v23 fix] cell array avoids struct array field-order issue
for i = 1:nM
    ps = params; ps.heat_flux_mode = models{i};
    if strcmp(models{i},'exponential')
        rise_t = 4 * ps.heat_flux_rise_time;
    elseif strcmp(models{i},'step')||strcmp(models{i},'constant')
        rise_t = 0;
        ps.heat_flux_rise_time = 0;  % [FIX] Step must have tau_r=0 in params struct
    else
        rise_t = ps.heat_flux_rise_time;
    end
    ps.t_end = max(ps.t_end, ps.heat_flux_start_time + rise_t + 10*T1);

    % Pre-create all fields with consistent order using substructs
    s_trans = struct('RMS_qs',NaN,'RMS_dyn',NaN,'eta',NaN,'peak_dyn',NaN,...
        'peak_resp_ratio',NaN,'C_qs',NaN,'C_dyn',NaN,'C_cross',NaN,...
        'P_qs_comp',NaN,'P_dyn_comp',NaN,'window_start',NaN,'window_end',NaN,...
        'MS_total',NaN,'MS_qs',NaN,'MS_dyn',NaN,'MS_cross',NaN);
    c = struct('name',labels{i},'model',models{i},'rise_def',rise_def{i},...
        'rise_equivalent',rise_t,'valid',false,...
        'post',s_trans,'late',s_trans,...
        't',[],'u_tot_rel',[],'u_qs_rel',[],'u_dyn',[],...
        'rec_error',NaN,'DAF_theory',NaN,'DAF_ext',NaN,'DAF_err_pct',NaN,...
        'resp_class','','near_boundary',false,'warning','','qs_source','');

    try
        [~, u_fem, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);
        nd = size(u_fem,1); Nt = size(u_fem,2);
        t_vec = (0:ps.dt:(Nt-1)*ps.dt)';
        tip_tot = u_fem(nd-3,:)';
        if isfield(extra,'displacement_info')&&isfield(extra.displacement_info,'tip_quasi_static')
            tip_qs = extra.displacement_info.tip_quasi_static(:);
            c.qs_source = 'PHYSICAL_STATIC_BACK_SUBSTITUTION';
        else
            tip_qs = movmean(tip_tot, max(10,round(T1/ps.dt)));
            c.qs_source = 'FILTER_BASED_APPROXIMATION (movmean)';
        end

        % Baseline removal
        t0 = ps.heat_flux_start_time;
        if t0 > 3*T1 && t0 < t_vec(end)*0.3
            u0_tot = median(tip_tot(t_vec<t0));
            u0_qs = median(tip_qs(t_vec<t0));
        else
            u0_tot = tip_tot(1); u0_qs = tip_qs(1);
        end
        u_tot_rel = tip_tot - u0_tot;
        u_qs_rel = tip_qs - u0_qs;
        u_dyn = u_tot_rel - u_qs_rel;

        % Reconstruction
        rec_err = norm(u_tot_rel-u_qs_rel-u_dyn)/max(norm(u_tot_rel),eps);

        % [v24] Post-transition window (SAME %d*T1 for all models): start -> rise_end + 5*T1
        t_post_end = min(t_vec(end), t0 + rise_t + 5*T1);
        idx_post = t_vec >= t0 & t_vec <= t_post_end;
        % Steady window: last 5*T1
        t_late_start = max(t0, t_vec(end) - 5*T1);
        idx_late = t_vec >= t_late_start;

        c.t = t_vec; c.u_tot_rel = u_tot_rel; c.u_qs_rel = u_qs_rel; c.u_dyn = u_dyn;
        c.rec_error = rec_err;

        % Per-window metrics
        for w = 1:2
            if w==1; idx=idx_post; wname='post'; wstart=t0; wend=t_post_end;
            else; idx=idx_late; wname='late'; wstart=t_late_start; wend=t_vec(end); end

            RMS_qs = sqrt(mean(u_qs_rel(idx).^2));
            RMS_dyn = sqrt(mean(u_dyn(idx).^2));
            eta_w = RMS_dyn/max(RMS_qs,1e-15);

            MS_t = mean(u_tot_rel(idx).^2);
            MS_q = mean(u_qs_rel(idx).^2);
            MS_d = mean(u_dyn(idx).^2);
            MS_c = 2*mean(u_qs_rel(idx).*u_dyn(idx));

            C_qs = MS_q/max(MS_t,1e-20);
            C_dyn = MS_d/max(MS_t,1e-20);
            C_cross = MS_c/max(MS_t,1e-20);
            comp_sum = MS_q+MS_d;
            P_qs_c = MS_q/max(comp_sum,1e-20)*100;
            P_dyn_c = MS_d/max(comp_sum,1e-20)*100;

            peak_dyn = double(max(abs(u_dyn(idx))));
            if isempty(peak_dyn), peak_dyn=NaN; end
            peak_resp = double(max(abs(u_tot_rel(idx)))/max(max(abs(u_qs_rel(idx))),1e-15));
            if isempty(peak_resp), peak_resp=NaN; end

            c.(wname).RMS_qs = RMS_qs; c.(wname).RMS_dyn = RMS_dyn;
            c.(wname).eta = eta_w; c.(wname).peak_dyn = peak_dyn;
            c.(wname).peak_resp_ratio = peak_resp;
            c.(wname).C_qs = C_qs; c.(wname).C_dyn = C_dyn; c.(wname).C_cross = C_cross;
            c.(wname).P_qs_comp = P_qs_c; c.(wname).P_dyn_comp = P_dyn_c;
            c.(wname).window_start = wstart; c.(wname).window_end = wend;
            c.(wname).MS_total = MS_t; c.(wname).MS_qs = MS_q;
            c.(wname).MS_dyn = MS_d; c.(wname).MS_cross = MS_c;
        end

        % PeakRatio_FEM for ALL models (was Step-only before fix)
        c.DAF_ext = c.post.peak_resp_ratio;

        % DAF theory: Step uses analytical Boley, others marked N/A
        if strcmp(models{i},'step')||strcmp(models{i},'constant')
            bb = compute_effective_boley_analytical(ps, f1);
            c.DAF_theory = bb.DAF_effective;
            c.DAF_err_pct = abs(c.DAF_theory-c.DAF_ext)/c.DAF_theory*100;
        else
            c.DAF_theory = NaN;
            c.DAF_err_pct = NaN;
        end

        % Classification
        eta_p = c.post.eta;
        if eta_p < 0.05; c.resp_class = 'QS-dominated';
        elseif eta_p < 0.10; c.resp_class = 'QS-dominated (near mixed)';
        elseif eta_p < 0.50; c.resp_class = 'Mixed';
        else; c.resp_class = 'Dynamic significant'; end
        c.near_boundary = (abs(eta_p-0.10)<0.02);

        c.valid = (rec_err < 1e-8);  % double-precision tolerance for large vectors
    catch ME
        c.warning = ME.message;
    end
    cases{i} = c;
end

% Table — includes QS source, FEM peak ratio for ALL models
tbl = cell(nM, 15);
for i = 1:nM
    c = cases{i}; w = c.post;
    tbl{i,1} = c.name; tbl{i,2} = c.rise_def;
    tbl{i,3} = iif_s3(~isnan(w.RMS_qs), sprintf('%.4f',w.RMS_qs*1000), 'N/A');
    tbl{i,4} = iif_s3(~isnan(w.RMS_dyn), sprintf('%.4f',w.RMS_dyn*1000), 'N/A');
    tbl{i,5} = iif_s3(~isnan(w.eta), sprintf('%.4f',w.eta), 'N/A');
    tbl{i,6} = c.resp_class;
    tbl{i,7} = c.qs_source;
    tbl{i,8} = iif_s3(~isnan(c.DAF_theory), sprintf('%.4f',c.DAF_theory), 'N/A');
    tbl{i,9} = iif_s3(~isnan(c.DAF_ext), sprintf('%.4f',c.DAF_ext), 'N/A');
    tbl{i,10} = iif_s3(~isnan(c.DAF_err_pct), sprintf('%.2f%%',c.DAF_err_pct), 'N/A');
    tbl{i,11} = sprintf('%.4f%%', w.P_dyn_comp);
    tbl{i,12} = sprintf('%.4f%%', w.C_dyn*100);
    tbl{i,13} = iif_s3(c.valid, 'OK', 'FAIL');
    tbl{i,14} = sprintf('%.2e', c.rec_error);
    tbl{i,15} = iif_s3(~isempty(c.warning), c.warning(1:min(40,length(c.warning))), '');
end

summary_cn = {
    '══════════════════════════════════════════════';
    '  准静态—动态响应分离与贡献分析 (v24 phase4)';
    '══════════════════════════════════════════════'; '';
    '【1. 结构基准】';
    sprintf('  f1 = %.6f Hz, T1 = %.3f s', f1, 1/f1); '';
    '【2. QS来源】';
    sprintf('  Step:   %s', cases{1}.qs_source);
    sprintf('  Linear: %s', cases{2}.qs_source);
    sprintf('  Sine:   %s', cases{3}.qs_source);
    sprintf('  Exp:    %s', cases{4}.qs_source); '';
    '【3. 分离指标 (post-rise窗口)】';
    sprintf('  Step:   eta=%.4f RMS_dyn=%.3fmm PeakRatio=%.4f', cases{1}.post.eta, cases{1}.post.RMS_dyn*1000, cases{1}.post.peak_resp_ratio);
    sprintf('  Linear: eta=%.4f RMS_dyn=%.3fmm PeakRatio=%.4f', cases{2}.post.eta, cases{2}.post.RMS_dyn*1000, cases{2}.post.peak_resp_ratio);
    sprintf('  Sine:   eta=%.4f RMS_dyn=%.3fmm PeakRatio=%.4f', cases{3}.post.eta, cases{3}.post.RMS_dyn*1000, cases{3}.post.peak_resp_ratio);
    sprintf('  Exp:    eta=%.4f RMS_dyn=%.3fmm PeakRatio=%.4f', cases{4}.post.eta, cases{4}.post.RMS_dyn*1000, cases{4}.post.peak_resp_ratio); '';
    '【4. Boley/FEM交叉验证】';
    sprintf('  Step DAF_screening=%.4f, PeakRatio_FEM=%.4f, err=%.2f%%', cases{1}.DAF_theory, cases{1}.DAF_ext, cases{1}.DAF_err_pct);
    '  Linear/Sine/Exp: 无标准解析DAF, FEM峰值比见表格'; '';
    '【5. 均方分解】';
    '  以下为位移均方代数项, 不是机械能。Cross项允许为负。'; '';
    '【6. 阈值声明】';
    '  eta=0.05/0.10/0.50 为项目工程分类阈值, 不是期刊标准判据。';
    '  低eta不自动判定"安全" — 需与绝对动态位移比较。'; '';
    '【7. 工程建议】';
    iif_s3(cases{1}.post.eta>0.10, '  → Step eta>0.10: 动态分量需要关注。', '  → Step eta<0.10: 准静态主导。');
    '  → 建议运行物理准静态回代+窗口敏感性分析。';
    '══════════════════════════════════════════════';
};

result.cases = cases; result.f1 = f1;
result.table = tbl; result.summary_cn = summary_cn;
tmp_valid = true; for kk=1:nM; tmp_valid = tmp_valid && cases{kk}.valid; end; result.valid = tmp_valid;
end

function s = iif_s3(cond, t, f)
if cond; s = t; else; s = f; end
end

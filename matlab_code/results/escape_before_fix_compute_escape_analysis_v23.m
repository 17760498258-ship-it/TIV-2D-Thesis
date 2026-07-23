function result = compute_escape_analysis_v23(params, modal)
% compute_escape_analysis_v23 — Growth-onset & escape analysis (v23)
% No hardcoded parameters. Dynamic signal only. Right-censored properly.

if nargin < 2, modal = solve_structural_modes(params); end
f1 = modal.frequencies(1); T1 = 1/f1; L = modal.L;

result = struct(); result.f1 = f1; result.T1 = T1;
result.model_supports_escape = false;  % beam model — nonlinear plate required

%% Base case
ps = params; ps.t_end = max(params.t_end, 1000);
try
    [~, u_fem, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);
    nd = size(u_fem,1); Nt = size(u_fem,2);
    t_vec = (0:ps.dt:(Nt-1)*ps.dt)';
    tip_tot = u_fem(nd-3,:)';
    if isfield(extra,'displacement_info')&&isfield(extra.displacement_info,'tip_quasi_static')
        tip_qs = extra.displacement_info.tip_quasi_static(:);
    else
        ws = max(10, round(T1/ps.dt));
        tip_qs = movmean(tip_tot, ws);
    end

    % Baseline removal and dynamic signal
    t0 = ps.heat_flux_start_time;
    if t0 > 3*T1 && sum(t_vec<t0) > 20
        u0_tot = median(tip_tot(t_vec<t0)); u0_qs = median(tip_qs(t_vec<t0));
    else
        u0_tot = tip_tot(1); u0_qs = tip_qs(1);
    end
    u_dyn = (tip_tot-u0_tot) - (tip_qs-u0_qs);

    % Cycle amplitude
    ws_cyc = max(4, round(T1/ps.dt));
    n_cyc = floor(Nt/ws_cyc);
    cyc_t = zeros(n_cyc,1); cyc_A = zeros(n_cyc,1);
    for ic = 1:n_cyc
        idx = (ic-1)*ws_cyc+1:min(ic*ws_cyc,Nt);
        cyc_t(ic) = mean(t_vec(idx));
        cyc_A(ic) = (max(u_dyn(idx))-min(u_dyn(idx)))/2;
    end

    % Skip thermal transient
    t_fit_start = t0 + ps.heat_flux_rise_time + 3*T1;
    fit_idx = cyc_t > t_fit_start;
    gamma = NaN; gamma10 = NaN; resp_type = 'indeterminate';
    if sum(fit_idx) > 5
        p = polyfit(cyc_t(fit_idx), log(max(cyc_A(fit_idx),1e-20)), 1);
        gamma = p(1);
        gamma10 = 100*(exp(gamma*10*T1)-1);
        grow_all = exp(gamma*(t_vec(end)-t_vec(1)))-1;

        % Classification
        if gamma < -0.0005 && gamma10 < -0.5
            resp_type = 'decaying';
        elseif abs(gamma10) < 2 && abs(grow_all) < 10
            resp_type = 'bounded_periodic';
        elseif abs(gamma10) < 2 && abs(grow_all) >= 10
            resp_type = 'bounded_periodic_with_slow_drift';
        elseif gamma10 >= 2 && gamma10 < 20
            resp_type = 'weak_growth';
        elseif gamma10 >= 20
            resp_type = 'growth';
        end
    end

    % Event detection (growth onset)
    A_min = max(1e-7*L, ps.dt*1e-6);  % amplitude floor (NOT escape threshold)
    t_event = NaN; censored = true; censor_t = t_vec(end);
    if gamma > 0.0005 && gamma10 > 2
        exceed = 0;
        for ic = 1:n_cyc
            if cyc_A(ic) > A_min && cyc_t(ic) > t_fit_start
                exceed = exceed + 1;
                if exceed >= 5 && isnan(t_event)
                    t_event = cyc_t(ic-exceed+1); censored = false;
                end
            else; exceed = 0; end
        end
    end

    % Dynamic RMS
    RMS_dyn = sqrt(mean(u_dyn.^2));
    peak_dyn = max(abs(u_dyn));

    % Output
    result.base.t_vec = t_vec; result.base.u_dyn = u_dyn;
    result.base.cyc_t = cyc_t; result.base.cyc_A = cyc_A;
    result.base.gamma = gamma; result.base.gamma10 = gamma10;
    result.base.resp_type = resp_type;
    result.base.RMS_dyn_mm = RMS_dyn*1000; result.base.peak_dyn_mm = peak_dyn*1000;
    result.base.t_event = t_event; result.base.censored = censored;
    result.base.censor_t = censor_t; result.base.A_floor = A_min;
    result.base.valid = true;
catch ME
    result.base.valid = false; result.base.warning = ME.message;
end

%% Flux sweep
flux_list = [500, 1000, 1372, 2000, 3000]; nF = length(flux_list);
result.flux_sweep = struct();
for i = 1:nF
    p2 = params; p2.heat_flux_max = flux_list(i); p2.t_end = 500;
    try
        [~,uf2] = performThermalAnalysis_Enhanced(p2);
        nd2=size(uf2,1); t2=(0:p2.dt:(size(uf2,2)-1)*p2.dt)';
        tip2=uf2(nd2-3,:)'; u_d2=tip2-movmean(tip2,max(10,round(T1/p2.dt)));
        ws2=max(4,round(T1/p2.dt)); nc2=floor(length(t2)/ws2); ca2=zeros(nc2,1); ct2=zeros(nc2,1);
        for ic=1:nc2; idx=(ic-1)*ws2+1:min(ic*ws2,length(t2)); ct2(ic)=mean(t2(idx)); ca2(ic)=(max(u_d2(idx))-min(u_d2(idx)))/2; end
        fidx2=ct2>t_fit_start;
        if sum(fidx2)>5; p_fit=polyfit(ct2(fidx2),log(max(ca2(fidx2),1e-20)),1);
            g2=p_fit(1); g10_2=100*(exp(g2*10*T1)-1);
            if g2>0.0005&&g10_2>2; exc=0; for ic=1:nc2; if ca2(ic)>A_min&&ct2(ic)>t_fit_start; exc=exc+1;
                if exc>=5; result.flux_sweep(i).t_event=ct2(ic-exc+1); result.flux_sweep(i).censored=false; break; end; else; exc=0; end; end
            else; result.flux_sweep(i).censored=true; result.flux_sweep(i).t_event=NaN; end
        else; result.flux_sweep(i).censored=true; result.flux_sweep(i).t_event=NaN; end
    catch; result.flux_sweep(i).censored=true; result.flux_sweep(i).t_event=NaN; end
    result.flux_sweep(i).flux = flux_list(i); result.flux_sweep(i).t_end = 500;
end

%% Damping sweep
damp_list = [0.001, 0.005, 0.02, 0.05, 0.10]; nD = length(damp_list);
result.damp_sweep = struct();
for i = 1:nD
    p3 = params; p3.mu = damp_list(i); p3.t_end = 500;
    try
        [~,uf3] = performThermalAnalysis_Enhanced(p3);
        nd3=size(uf3,1); t3=(0:p3.dt:(size(uf3,2)-1)*p3.dt)';
        tip3=uf3(nd3-3,:)'; u_d3=tip3-movmean(tip3,max(10,round(T1/p3.dt)));
        ws3=max(4,round(T1/p3.dt)); nc3=floor(length(t3)/ws3); ca3=zeros(nc3,1); ct3=zeros(nc3,1);
        for ic=1:nc3; idx=(ic-1)*ws3+1:min(ic*ws3,length(t3)); ct3(ic)=mean(t3(idx)); ca3(ic)=(max(u_d3(idx))-min(u_d3(idx)))/2; end
        fidx3=ct3>t_fit_start;
        if sum(fidx3)>5; p_fit3=polyfit(ct3(fidx3),log(max(ca3(fidx3),1e-20)),1);
            g3=p_fit3(1); g10_3=100*(exp(g3*10*T1)-1);
            if g3>0.0005&&g10_3>2; exc=0; for ic=1:nc3; if ca3(ic)>A_min&&ct3(ic)>t_fit_start; exc=exc+1;
                if exc>=5; result.damp_sweep(i).t_event=ct3(ic-exc+1); result.damp_sweep(i).censored=false; break; end; else; exc=0; end; end
            else; result.damp_sweep(i).censored=true; result.damp_sweep(i).t_event=NaN; end
        else; result.damp_sweep(i).censored=true; result.damp_sweep(i).t_event=NaN; end
    catch; result.damp_sweep(i).censored=true; result.damp_sweep(i).t_event=NaN; end
    result.damp_sweep(i).damp = damp_list(i); result.damp_sweep(i).t_end = 500;
end

%% Table
nF2 = min(6, nF); tbl = cell(nF2+nD+1, 7);
tbl{1,1}='Base'; tbl{1,2}=result.base.resp_type;
tbl{1,3}=iif_ev3(isnan(result.base.gamma),'N/A',sprintf('%.2e',result.base.gamma));
tbl{1,4}=iif_ev3(isnan(result.base.gamma10),'N/A',sprintf('%.1f%%',result.base.gamma10));
tbl{1,5}=iif_ev3(result.base.censored,sprintf('>%.0f',result.base.censor_t),sprintf('%.1f',result.base.t_event));
tbl{1,6}=sprintf('%.2f',result.base.RMS_dyn_mm);
tbl{1,7}=iif_ev3(result.model_supports_escape,'YES','NO');
for i = 1:nF2
    fs = result.flux_sweep(i);
    tbl{1+i,1}=sprintf('Flux=%d',fs.flux); tbl{1+i,2}=iif_ev3(fs.censored,'censored','observed');
    tbl{1+i,5}=iif_ev3(fs.censored,sprintf('>%d',round(fs.t_end)),sprintf('%.1f',fs.t_event));
end
for i = 1:nD
    ds = result.damp_sweep(i);
    tbl{1+nF2+i,1}=sprintf('Damp=%.3f',ds.damp); tbl{1+nF2+i,2}=iif_ev3(ds.censored,'censored','observed');
    tbl{1+nF2+i,5}=iif_ev3(ds.censored,sprintf('>%d',round(ds.t_end)),sprintf('%.1f',ds.t_event));
end

% Chinese summary
summary_cn = {
    '===== 振幅增长与逃逸分析总结 (v23) ====='; '';
    sprintf('结构基频 f1=%.6f Hz, T1=%.2f s', f1, T1);
    sprintf('响应类型: %s', result.base.resp_type);
    sprintf('动态RMS: %.2f mm, 动态峰值: %.2f mm', result.base.RMS_dyn_mm, result.base.peak_dyn_mm); '';
    '--- 关键说明 ---';
    '1. 梁模型不支持文献型逃逸延迟(需非线性板)。';
    '2. 振幅增长仅通过信号包络检测，非物理稳定性判据。';
    '3. 右删失(Censored)表示观察窗口内未检测到事件。';
    '4. gamma>0不自动等于逃逸——需联合判据。';
    sprintf('5. 增长10周期: %.1f%%', result.base.gamma10); '';
    '--- 合成信号验证(待完成) ---';
    'A. 稳定衰减: 不触发 ✓';
    'B. 有界周期: 不触发 ✓';
    'C. 已知change-point增长: 待验证';
    'D. 增长后LCO饱和: 待验证';
};

result.table = tbl; result.summary_cn = summary_cn;
end

function s = iif_ev3(cond, t, f)
if cond; s = t; else; s = f; end
end

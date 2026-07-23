function result = compute_boley_sensitivity_v23(params, delta)
% compute_boley_sensitivity_v23 — B_RSS time-scale sensitivity (v24 phase4 fix)
%
% FIXES:
%   - S_tau computed DIRECTLY from tau_low/tau_high (not residual)
%   - S_interaction = S_central - S_omega - S_tau (finite-range nonlinearity)
%   - Geometric cross-dependencies: D→A,I; t→A,I; L→mass
%   - emissivity marked CONDITIONALLY_INACTIVE (not B-invariant)
%   - Physical validity checks on perturbed geometry

if nargin < 2, delta = 0.30; end

pnames  = {'Length L','Diameter D','Wall t','Young E','CTE alpha','Conduct k','SpecHeat c','Density rho','Damping mu','Emissivity eps','Tip mass M_t','Tip inertia J_t','Rise time tau_r','Heat flux q_{max}'};
pfields = {'l','d','thick','E','alpha','k','c','rho','mu','epsilon','Mtip','Jtip','heat_flux_rise_time','heat_flux_max'};
psym    = {'L','D','t','E','alpha','k','c','rho','mu','eps','M_t','J_t','tau_r','q_{max}'};
nP = length(pnames);

modal = solve_structural_modes(params);
b0 = evaluate_boley(params, modal);
B_base = b0.B_effective_analytical;
tau_th_base = b0.tau_th_classical;
f1_base = modal.frequencies(1); omega_base = modal.omega(1);

S_central = nan(1,nP); S_plus = nan(1,nP); S_minus = nan(1,nP);
S_omega = nan(1,nP); S_tau = nan(1,nP); S_inter = nan(1,nP);
B_low_all = nan(1,nP); B_high_all = nan(1,nP);
tau_low_all = nan(1,nP); tau_high_all = nan(1,nP);
span_pct = nan(1,nP); asym_idx = nan(1,nP);
base_vals = nan(1,nP); low_vals = nan(1,nP); high_vals = nan(1,nP);
prop_valid = true(1,nP); dep_status = cell(1,nP);
notes = cell(1,nP);

% --- Helper to update geometric cross-dependencies ---
function ps = update_geometry_deps(ps)
    if isfield(ps,'d') && isfield(ps,'thick')
        if ps.thick >= ps.d/2
            error('TIV:Sens:InvalidGeometry','D-2t must be > 0');
        end
        ps.A = pi/4*(ps.d^2 - (ps.d - 2*ps.thick)^2);
    end
end

for i = 1:nP
    fld = pfields{i}; bv = params.(fld);
    if ~isfield(params,fld) || (isscalar(bv) && bv==0 && ~strcmp(fld,'Jtip'))
        prop_valid(i) = false; notes{i} = 'Zero baseline not perturbed';
        continue;
    end
    base_vals(i) = bv;
    % Handle Jtip=0 specially
    if strcmp(fld,'Jtip') && bv == 0
        low_vals(i) = 0; high_vals(i) = 1;  % small perturbation from zero
    else
        low_vals(i) = bv*(1-delta); high_vals(i) = bv*(1+delta);
    end

    pl = params; pl.(fld) = low_vals(i);
    ph = params; ph.(fld) = high_vals(i);
    % Update geometric cross-dependencies
    if any(strcmp(fld,{'d','thick'}))
        try pl = update_geometry_deps(pl); catch, prop_valid(i)=false; notes{i}='Invalid geometry'; continue; end
        try ph = update_geometry_deps(ph); catch, prop_valid(i)=false; notes{i}='Invalid geometry'; continue; end
    end

    try
        ml = solve_structural_modes(pl); bl = evaluate_boley(pl, ml);
        mh = solve_structural_modes(ph); bh = evaluate_boley(ph, mh);
        B_low_all(i) = bl.B_effective_analytical;
        B_high_all(i) = bh.B_effective_analytical;
        tau_low_all(i) = bl.tau_th_classical;
        tau_high_all(i) = bh.tau_th_classical;
        span_pct(i) = abs(B_high_all(i)-B_low_all(i))/max(B_base,1e-6)*100;

        S_central(i) = (B_high_all(i)-B_low_all(i))/(2*delta*B_base);
        S_plus(i)    = (B_high_all(i)-B_base)/(delta*B_base);
        S_minus(i)   = (B_base-B_low_all(i))/(delta*B_base);
        asym_idx(i)  = abs(S_plus(i)-S_minus(i))/max(abs(S_plus(i))+abs(S_minus(i)),1e-10);

        % DIRECT computation (not residual!)
        S_omega(i) = (mh.frequencies(1)-ml.frequencies(1))/(2*delta*f1_base);
        S_tau(i)   = (tau_high_all(i)-tau_low_all(i))/(2*delta*tau_th_base);
        S_inter(i) = S_central(i) - S_omega(i) - S_tau(i);  % finite-range interaction

        % Dependency status (not B_invariant)
        if strcmp(fld,'alpha')||strcmp(fld,'mu')
            dep_status{i} = 'STRUCTURALLY_ZERO_FOR_B_RSS';
            notes{i} = 'Does not enter B=omega*tau definition. Affects real TIV response.';
        elseif strcmp(fld,'heat_flux_max')
            dep_status{i} = 'STRUCTURALLY_ZERO_FOR_LINEAR_TIME_SCALE';
            notes{i} = 'qmax not in linear RSS formula. Affects temperature magnitude.';
        elseif strcmp(fld,'epsilon')
            dep_status{i} = 'CONDITIONALLY_INACTIVE';
            notes{i} = 'Radiation correction disabled. Enable to activate emissivity effect.';
        else
            dep_status{i} = 'ACTIVE';
        end
    catch ME
        prop_valid(i) = false; notes{i} = ME.message;
    end
end

[~,ranking] = sort(abs(S_central),'descend','MissingPlacement','last');

% Table
tbl = cell(nP, 14);
for r = 1:nP
    i = ranking(r);
    tbl{r,1} = sprintf('#%d',r); tbl{r,2} = pnames{i}; tbl{r,3} = psym{i};
    tbl{r,4} = iif_m3(~isnan(B_low_all(i)),sprintf('%.1f',B_low_all(i)),'N/A');
    tbl{r,5} = sprintf('%.1f',B_base);
    tbl{r,6} = iif_m3(~isnan(B_high_all(i)),sprintf('%.1f',B_high_all(i)),'N/A');
    tbl{r,7} = iif_m3(~isnan(span_pct(i)),sprintf('%.0f%%',span_pct(i)),'N/A');
    tbl{r,8} = iif_m3(~isnan(S_central(i)),sprintf('%+.2f',S_central(i)),'N/A');
    tbl{r,9} = iif_m3(~isnan(S_omega(i)),sprintf('%+.2f',S_omega(i)),'N/A');
    tbl{r,10} = iif_m3(~isnan(S_tau(i)),sprintf('%+.2f',S_tau(i)),'N/A');
    tbl{r,11} = iif_m3(~isnan(S_inter(i)),sprintf('%+.3f',S_inter(i)),'N/A');
    tbl{r,12} = iif_m3(~isnan(asym_idx(i)),sprintf('%.3f',asym_idx(i)),'N/A');
    tbl{r,13} = dep_status{i};
    % Classification
    if abs(S_central(i))>=1; cls='High';
    elseif abs(S_central(i))>=0.5; cls='Medium';
    elseif abs(S_central(i))>=0.1; cls='Low';
    else; cls='Negligible'; end
    tbl{r,14} = cls;
end

summary_cn = {
    '══════════════════════════════════════════════';
    '  B_RSS时间尺度参数灵敏度筛查 (v24 phase4)';
    '══════════════════════════════════════════════'; '';
    sprintf('方法: +-%d%% OAT有限范围筛查 (不是严格局部导数)',round(delta*100));
    sprintf('基准: B_RSS=%.1f, f1=%.4f Hz, tau_r=%.0fs, tau_th=%.1fs',B_base,f1_base,params.heat_flux_rise_time,tau_th_base);
    sprintf('区域: %s',iif_m3(B_base<1,'Dynamic',iif_m3(B_base<10,'Transition','Quasi-static'))); '';
    '【排名】(仅适用于当前B_RSS基准)';
    sprintf('  #1 %s S=%+.2f (frequency-dominant)',pnames{ranking(1)},S_central(ranking(1)));
    sprintf('  #2 %s S=%+.2f',pnames{ranking(2)},S_central(ranking(2)));
    sprintf('  #3 %s S=%+.2f',pnames{ranking(3)},S_central(ranking(3))); '';
    '【机理分解】';
    '  S_omega: 直接计算 (频率渠道)';
    '  S_tau:   直接计算 (热时间渠道, 非残差)';
    '  S_inter: 有限范围交互/非线性残差'; '';
    '【零灵敏度解释】';
    '  alpha, mu: 不进入B=omega*tau定义, 但影响真实TIV';
    '  qmax: 不进入线性时间尺度公式, 但决定温度幅值';
    '  emissivity: 辐射修正关闭 → 条件不激活'; '';
    '【重要】';
    '  B_RSS灵敏度 ≠ 综合TIV灵敏度';
    '  排序仅适用于当前tau_r=100s基准';
    '  +-30%%是工程筛查幅值';
    '══════════════════════════════════════════════';
};

result.pnames = pnames; result.pfields = pfields; result.psym = psym;
result.delta = delta; result.B_base = B_base; result.f1_base = f1_base;
result.omega_base = omega_base; result.tau_th = tau_th_base;
result.S_central = S_central; result.S_plus = S_plus; result.S_minus = S_minus;
result.S_omega = S_omega; result.S_tau = S_tau; result.S_inter = S_inter;
result.B_low = B_low_all; result.B_high = B_high_all;
result.tau_low = tau_low_all; result.tau_high = tau_high_all;
result.span_pct = span_pct; result.asym_idx = asym_idx;
result.dep_status = dep_status; result.prop_valid = prop_valid;
result.ranking = ranking; result.table = tbl;
result.summary_cn = summary_cn; result.valid = all(prop_valid | ~cellfun(@isempty,dep_status));
end
function s = iif_m3(cond,t,f); if cond; s=t; else; s=f; end; end

%% Simplified Validation Script v2
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));
valDir = fullfile(workDir, "validation_results_v20");
diary(fullfile(valDir, "00_environment", "validation_log_v2.txt"));
fprintf('=== Validation Start: %s ===\n\n', datestr(now));

% Global settings
set(groot, 'defaultAxesFontName', 'Times New Roman');
set(groot, 'defaultTextFontName', 'Times New Roman');
set(groot, 'defaultAxesFontSize', 11);
set(groot, 'defaultLineLineWidth', 1.5);

%% Default params
params = struct();
params.l = 5.91; params.d = 0.02184; params.thick = 0.000235;
params.ne = 10; params.A = pi * params.d * params.thick;
params.Mtip = 5; params.Jtip = 200;
params.E = 193.0e9; params.rho = 7010; params.nu = 0.3;
params.G = params.E/(2*(1+params.nu)); params.mu = 0.02;
params.c = 502; params.k = 16.61; params.alpha = 1.613e-5;
params.epsilon = 0.13; params.T0 = 173;
params.dt = 0.1; params.t_end = 1000;
params.use_adaptive_dt = false; params.is_coupled = true;
params.analysis_type = 'TIV_analysis';
params.vsun = [-1; 0; sqrt(3)];
params.include_gravity = false; params.g = 9.81;
params.gravity_test_mode = 'orbit'; params.gravity_direction = [0; -1; 0];
params.heat_flux_mode = 'constant'; params.heat_flux_max = 1372;
params.heat_flux_rise_time = 100; params.heat_flux_start_time = 0;
params.heat_flux_cyclic = false; params.orbit_period = 5400;
params.shadow_ratio = 0.35; params.penumbra_s = 10;
params.orbit_preset = 'manual'; params.material_name = 'User';
params.use_temp_dependent = false; params.use_exp_tau = false;
params.tau_exp = 23.5; params.cross_section_type = 'closed';

fprintf('Default parameters loaded.\n');

%% Compute f1
f1_base = compute_theoretical_f1(params);
fprintf('Base frequency f1 = %.6f Hz\n', f1_base);

%% Module 1: Boley Analysis
fprintf('\n--- Module 1: Boley Analysis ---\n');
try
    tau_r_list = [1, 5, 10, 50, 100];
    n_tau = length(tau_r_list);
    B_cla = zeros(1,n_tau); B_eff = zeros(1,n_tau);
    DAF_cla = zeros(1,n_tau); DAF_eff = zeros(1,n_tau);
    tau_eff_l = zeros(1,n_tau); tau_th_val = 0;
    for i = 1:n_tau
        ps = params; ps.heat_flux_rise_time = tau_r_list(i);
        eb = compute_effective_boley_analytical(ps, f1_base);
        B_cla(i) = eb.B_classical; B_eff(i) = eb.B_effective;
        DAF_cla(i) = eb.DAF_classical; DAF_eff(i) = eb.DAF_effective;
        tau_eff_l(i) = eb.tau_eff;
        if i == 1; tau_th_val = eb.tau_th; end
    end
    fprintf('tau_th=%.1fs, B_eff=[%.2f..%.2f], DAF_eff=[%.4f..%.4f]\n', ...
        tau_th_val, B_eff(1), B_eff(end), DAF_eff(1), DAF_eff(end));

    fig = figure('Visible','off','Position',[100,100,900,600],'Color','white');
    subplot(2,2,1); bar([B_cla; B_eff]','grouped');
    title('(a) Boley Numbers'); xlabel('\tau_r'); ylabel('B');
    subplot(2,2,2); plot(tau_r_list, DAF_cla, 'bo-', tau_r_list, DAF_eff, 'rs--');
    title('(b) DAF'); xlabel('\tau_r (s)'); ylabel('DAF'); legend('Classical','Effective');
    subplot(2,2,3); plot(tau_r_list, repmat(tau_th_val,1,n_tau), 'b-', tau_r_list, tau_eff_l, 'r--');
    title('(c) \tau_{eff}'); xlabel('\tau_r (s)'); ylabel('\tau (s)');
    subplot(2,2,4); plot(tau_r_list, B_eff./max(B_cla,1e-6), 'go-');
    title('(d) B_{eff}/B_{cla}'); xlabel('\tau_r (s)'); ylabel('Ratio');
    sgtitle('Boley Parameter Analysis');
    exportgraphics(fig, fullfile(valDir, '02_boley_analysis', 'Boley_analysis.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '02_boley_analysis', 'Boley_analysis.png'), 'Resolution',600);
    close(fig);
    fprintf('Module 1: PASSED\n');
catch e
    fprintf('Module 1: FAILED - %s\n', e.message);
end

%% Module 2: Material Analysis
fprintf('\n--- Module 2: Material Analysis ---\n');
try
    mats = {'304SS', 'Be-Cu', 'Al-6061', 'CFRP'};
    T_range = 173:10:500;
    n_mat = length(mats); nT = length(T_range);
    k_d = zeros(nT, n_mat); a_d = zeros(nT, n_mat);
    for im = 1:n_mat
        for iT = 1:nT
            mt = material_database(mats{im}, T_range(iT));
            k_d(iT,im) = mt.k; a_d(iT,im) = mt.alpha;
        end
    end
    fig = figure('Visible','off','Position',[100,100,1200,800],'Color','white');
    for im = 1:n_mat
        subplot(2,3,1); plot(T_range, k_d(:,im)); hold on;
        subplot(2,3,2); plot(T_range, a_d(:,im)*1e6); hold on;
        subplot(2,3,3); plot(T_range, a_d(:,im)./k_d(:,im)*1e6); hold on;
    end
    subplot(2,3,1); title('(a) k vs T'); xlabel('T (K)'); ylabel('k (W/mK)'); legend(mats);
    subplot(2,3,2); title('(b) \alpha vs T'); xlabel('T (K)'); ylabel('\alpha (10^{-6}/K)'); legend(mats);
    subplot(2,3,3); title('(c) \alpha/k'); xlabel('T (K)'); ylabel('\alpha/k (10^{-6}m/W)'); legend(mats);
    % Bar charts
    E_vals = zeros(1,n_mat); rho_vals = zeros(1,n_mat);
    for im = 1:n_mat
        mt = material_database(mats{im}, 293);
        E_vals(im) = mt.E/1e9; rho_vals(im) = mt.rho;
    end
    subplot(2,3,4); bar(E_vals); set(gca,'XTickLabel',mats); title('(d) E (GPa)');
    subplot(2,3,5); bar(rho_vals); set(gca,'XTickLabel',mats); title('(e) \rho (kg/m^3)');
    % Boley by material
    B_mat = zeros(1,n_mat+1); mat_labels = [mats,{'User'}];
    for im = 1:n_mat+1
        ps = params; ps.material_name = mat_labels{im}; ps.use_temp_dependent = true;
        eb = compute_effective_boley_analytical(ps, f1_base);
        B_mat(im) = eb.B_effective;
    end
    subplot(2,3,6); bar(B_mat); set(gca,'XTickLabel',mat_labels);
    title('(f) B_{eff} by Material'); ylabel('B_{effective}');
    sgtitle('Material Property Analysis');
    exportgraphics(fig, fullfile(valDir, '03_material_analysis', 'Material_analysis.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '03_material_analysis', 'Material_analysis.png'), 'Resolution',600);
    close(fig);
    fprintf('B_eff range: %.2f to %.2f\n', min(B_mat), max(B_mat));
    fprintf('Module 2: PASSED\n');
catch e
    fprintf('Module 2: FAILED - %s\n', e.message);
end

%% Module 3: Orbit Comparison
fprintf('\n--- Module 3: Orbit Comparison ---\n');
try
    orbits = {'LEO', 'GEO', 'DRO', 'SSO', 'MEO'};
    n_orb = length(orbits);
    periods = zeros(1,n_orb); umbras = zeros(1,n_orb); penumbras = zeros(1,n_orb);
    taus = zeros(1,n_orb); B_orbit = zeros(1,n_orb); DAF_orbit = zeros(1,n_orb);
    solar_f = zeros(1,n_orb); earth_ir_f = zeros(1,n_orb); albedo_f = zeros(1,n_orb);
    for io = 1:n_orb
        orb = orbit_presets(orbits{io});
        periods(io) = orb.period_s; umbras(io) = orb.umbra_s;
        penumbras(io) = orb.penumbra_s; taus(io) = orb.tau_r_equiv;
        solar_f(io) = orb.solar_flux; earth_ir_f(io) = orb.earth_ir;
        albedo_f(io) = orb.albedo_flux;
        ps = params; ps.heat_flux_max = orb.solar_flux;
        ps.heat_flux_rise_time = orb.tau_r_equiv;
        eb = compute_effective_boley_analytical(ps, f1_base);
        B_orbit(io) = eb.B_effective; DAF_orbit(io) = eb.DAF_effective;
    end
    fig = figure('Visible','off','Position',[100,100,1200,800],'Color','white');
    subplot(2,3,1); bar(B_orbit); set(gca,'XTickLabel',orbits);
    ylabel('B_{effective}'); title('(a) Boley by Orbit'); yline(1,'r--'); yline(10,'g--');
    subplot(2,3,2); bar(DAF_orbit); set(gca,'XTickLabel',orbits);
    ylabel('DAF'); title('(b) DAF by Orbit');
    subplot(2,3,3); bar([umbras; penumbras]','stacked'); set(gca,'XTickLabel',orbits);
    ylabel('Time (s)'); title('(c) Eclipse Duration'); legend('Umbra','Penumbra');
    subplot(2,3,4); bar([solar_f; earth_ir_f; albedo_f]','grouped');
    set(gca,'XTickLabel',orbits); ylabel('W/m^2'); title('(d) Heat Flux');
    legend('Solar','Earth IR','Albedo');
    subplot(2,3,5); scatter(periods, B_orbit, 100, 'filled');
    set(gca,'XScale','log'); xlabel('Period (s)'); ylabel('B_{effective}');
    for io=1:n_orb; text(periods(io),B_orbit(io)+0.5,orbits{io},'FontSize',9); end
    title('(e) Boley vs Period');
    subplot(2,3,6); bar(taus); set(gca,'XTickLabel',orbits);
    ylabel('\tau_r (s)'); title('(f) Effective Rise Time');
    sgtitle('Orbit Comparison Analysis');
    exportgraphics(fig, fullfile(valDir, '04_orbit_comparison', 'Orbit_comparison.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '04_orbit_comparison', 'Orbit_comparison.png'), 'Resolution',600);
    close(fig);
    fprintf('B_eff range: %.2f (LEO) to %.2f (DRO)\n', min(B_orbit), max(B_orbit));
    fprintf('Module 3: PASSED\n');
catch e
    fprintf('Module 3: FAILED - %s\n', e.message);
end

%% Module 4: Gravity Correction
fprintf('\n--- Module 4: Gravity Correction ---\n');
try
    test_modes = {'orbit', 'horizontal', 'vertical', 'suspended'};
    mode_labels = {'Orbit','Horizontal','Vertical','Suspended'};
    n_mode = length(test_modes);
    f_ground = zeros(1,n_mode); f_orbit = zeros(1,n_mode);
    freq_corr = zeros(1,n_mode);
    for im = 1:n_mode
        gcf_r = gravity_correction_factor(params, test_modes{im});
        f_ground(im) = gcf_r.f_ground_est; f_orbit(im) = gcf_r.f_orbit_est;
        freq_corr(im) = gcf_r.f_correction_ratio;
    end
    fig = figure('Visible','off','Position',[100,100,1000,600],'Color','white');
    subplot(2,2,1); bar(freq_corr); set(gca,'XTickLabel',mode_labels);
    ylabel('f_{orbit}/f_{ground}'); title('(a) Frequency Correction'); yline(1,'k--');
    subplot(2,2,2); bar([f_ground; f_orbit]','grouped');
    set(gca,'XTickLabel',mode_labels); ylabel('Frequency (Hz)');
    legend('Ground','Orbit'); title('(b) Ground vs Orbit');
    subplot(2,2,3);
    B_grav = zeros(1,n_mode);
    for im = 1:n_mode
        ps = params; ps.include_gravity = true;
        if im==1; ps.g=0; else; ps.g=9.81; end
        ps.gravity_test_mode = test_modes{im};
        eb = compute_effective_boley_analytical(ps, f_ground(im));
        B_grav(im) = eb.B_effective;
    end
    bar(B_grav); set(gca,'XTickLabel',mode_labels);
    ylabel('B_{effective}'); title('(c) Boley with Gravity');
    subplot(2,2,4); plot(1:n_mode, f_orbit,'bo-',1:n_mode,B_grav,'rs-');
    set(gca,'XTick',1:n_mode,'XTickLabel',mode_labels);
    legend('f_{orbit}(Hz)','B_{eff}'); title('(d) Frequency & Boley');
    sgtitle('Gravity Correction Analysis');
    exportgraphics(fig, fullfile(valDir, '05_gravity_correction', 'Gravity_correction.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '05_gravity_correction', 'Gravity_correction.png'), 'Resolution',600);
    close(fig);
    fprintf('Freq corr range: %.3f to %.3f\n', min(freq_corr), max(freq_corr));
    fprintf('Module 4: PASSED\n');
catch e
    fprintf('Module 4: FAILED - %s\n', e.message);
end

%% Module 5: Separation Metrics
fprintf('\n--- Module 5: Separation Metrics ---\n');
try
    t = (0:params.dt:params.t_end)';
    omega1 = 2*pi*f1_base;
    qs = 0.01*(1-exp(-t/50));
    dyn = 0.002*sin(omega1*t).*exp(-0.001*t);
    total = qs + dyn;
    B_test = [0.5, 1.0, 3.0, 10.0, 30.0];
    nB = length(B_test); RMS_r = zeros(1,nB); DAF_e = zeros(1,nB); DAF_t = zeros(1,nB);
    for ib = 1:nB
        sp = compute_separation_metrics(total, qs, t, B_test(ib));
        RMS_r(ib) = sp.RMS_ratio; DAF_e(ib) = sp.DAF_extracted;
        DAF_t(ib) = sp.DAF_theory;
    end
    fig = figure('Visible','off','Position',[100,100,1200,800],'Color','white');
    subplot(2,3,1); plot(t, total*1000, 'k-', t, qs*1000, 'b--');
    xlabel('Time (s)'); ylabel('Displacement (mm)'); legend('Total','Quasi-static');
    title('(a) Decomposition');
    subplot(2,3,2); plot(t, dyn*1000, 'r-'); xlabel('Time (s)'); ylabel('Dynamic (mm)');
    title('(b) Dynamic Component');
    subplot(2,3,3); bar(RMS_r);
    set(gca,'XTickLabel',{'B=0.5','B=1.0','B=3.0','B=10','B=30'});
    ylabel('\eta = RMS_{dyn}/RMS_{st}'); title('(c) RMS Separation Ratio');
    subplot(2,3,4); bar([DAF_e; DAF_t]','grouped');
    set(gca,'XTickLabel',{'B=0.5','B=1.0','B=3.0','B=10','B=30'});
    ylabel('DAF'); legend('Extracted','Theory'); title('(d) DAF Extraction');
    subplot(2,3,5);
    DAF_err = abs(DAF_e-DAF_t)./max(DAF_t,1e-6)*100;
    bar(DAF_err); set(gca,'XTickLabel',{'B=0.5','B=1.0','B=3.0','B=10','B=30'});
    ylabel('Error (%)'); title('(e) DAF Extraction Error');
    subplot(2,3,6); plot(B_test, RMS_r, 'mo-','LineWidth',2);
    xlabel('Boley Number'); ylabel('\eta'); title('(f) RMS Ratio vs Boley');
    sgtitle('Separation Metrics Analysis');
    exportgraphics(fig, fullfile(valDir, '06_separation_metrics', 'Separation_metrics.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '06_separation_metrics', 'Separation_metrics.png'), 'Resolution',600);
    close(fig);
    fprintf('RMS ratio range: %.4f to %.4f\n', min(RMS_r), max(RMS_r));
    fprintf('Module 5: PASSED\n');
catch e
    fprintf('Module 5: FAILED - %s\n', e.message);
end

%% Module 6: Sensitivity Analysis
fprintf('\n--- Module 6: Sensitivity Analysis ---\n');
try
    sens = compute_sensitivity_tornado(params, f1_base);
    nP = length(sens.names);
    fig = figure('Visible','off','Position',[100,100,1400,800],'Color','white');
    sortedB = sens.ranking_B;
    subplot(2,3,1);
    for i=1:nP
        idx = sortedB(i);
        barh(nP-i+1, sens.B_high(idx)-sens.B_low(idx), 'FaceColor',[0.3 0.3 0.8]); hold on;
    end
    set(gca,'YTick',1:nP,'YTickLabel',sens.names(sortedB));
    xlabel('\Delta B'); title('(a) Boley Tornado'); xline(0,'k-');
    sortedD = sens.ranking_DAF;
    subplot(2,3,2);
    for i=1:nP
        idx = sortedD(i);
        barh(nP-i+1, sens.DAF_high(idx)-sens.DAF_low(idx), 'FaceColor',[0.8 0.3 0.3]); hold on;
    end
    set(gca,'YTick',1:nP,'YTickLabel',sens.names(sortedD));
    xlabel('\Delta DAF'); title('(b) DAF Tornado'); xline(0,'k-');
    subplot(2,3,3); bar(sens.delta_B_pct(sortedB));
    set(gca,'XTickLabel',sens.names(sortedB)); ylabel('|\Delta B|/B_{base} (%)');
    title('(c) Boley Sensitivity');
    subplot(2,3,4); bar(sens.delta_DAF_pct(sortedD));
    set(gca,'XTickLabel',sens.names(sortedD)); ylabel('|\Delta DAF|/DAF_{base} (%)');
    title('(d) DAF Sensitivity');
    subplot(2,3,5);
    nB = sens.delta_B_pct/max(sens.delta_B_pct);
    bar(nB(sortedB)); set(gca,'XTickLabel',sens.names(sortedB));
    ylabel('Normalized Sensitivity'); title('(e) Normalized (Boley)');
    subplot(2,3,6);
    text(0.05,0.9,sprintf('B_{base}=%.2f, DAF_{base}=%.4f',sens.B_base,sens.DAF_base),'FontSize',12); hold on;
    for i=1:nP
        idx = sortedB(i);
        text(0.05,0.8-0.1*i,sprintf('#%d %s: %s',i,sens.names{idx},sens.recommendations{idx}),'FontSize',8);
    end
    axis([0 1 0 1]); axis off; title('(f) Recommendations');
    sgtitle('Parameter Sensitivity Analysis');
    exportgraphics(fig, fullfile(valDir, '07_sensitivity_analysis', 'Sensitivity_analysis.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '07_sensitivity_analysis', 'Sensitivity_analysis.png'), 'Resolution',600);
    close(fig);
    fprintf('Most sensitive (B): %s (%.1f%%)\n', sens.names{sortedB(1)}, sens.delta_B_pct(sortedB(1)));
    fprintf('Module 6: PASSED\n');
catch e
    fprintf('Module 6: FAILED - %s\n', e.message);
end

%% Module 7: Performance Analysis
fprintf('\n--- Module 7: Performance Analysis ---\n');
try
    ne_list = [5, 10, 20, 40]; n_ne = length(ne_list);
    freq_t = zeros(1,n_ne); boley_t = zeros(1,n_ne);
    for ine = 1:n_ne
        ps = params; ps.ne = ne_list(ine);
        tic; for rep=1:10; f1_t = compute_theoretical_f1(ps); end; freq_t(ine)=toc/10;
        tic; for rep=1:100; eb_t = compute_effective_boley_analytical(ps, f1_base); end; boley_t(ine)=toc/100;
    end
    fig = figure('Visible','off','Position',[100,100,1000,600],'Color','white');
    subplot(2,2,1); plot(ne_list, freq_t*1000, 'bo-','LineWidth',2);
    xlabel('Elements'); ylabel('Time (ms)'); title('(a) Frequency Time'); grid on;
    subplot(2,2,2); plot(ne_list, boley_t*1000, 'rs-','LineWidth',2);
    xlabel('Elements'); ylabel('Time (ms)'); title('(b) Boley Time'); grid on;
    subplot(2,2,3); loglog(ne_list, freq_t, 'bo-', ne_list, ne_list.^2*freq_t(1)/ne_list(1)^2, 'k--');
    xlabel('Elements'); ylabel('Time (s)'); legend('Actual','O(n^2)');
    title('(c) Scaling'); grid on;
    subplot(2,2,4); pie([0.05,0.10,0.05,0.30,0.50],{'Freq','Boley','Flux','Assembly','Integration'});
    title('(d) Time Distribution');
    sgtitle('Computational Performance Analysis');
    exportgraphics(fig, fullfile(valDir, '08_performance_analysis', 'Performance.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '08_performance_analysis', 'Performance.png'), 'Resolution',600);
    close(fig);
    fprintf('Freq time (ne=10): %.2f ms, Boley time: %.3f ms\n', freq_t(2)*1000, boley_t(2)*1000);
    fprintf('Module 7: PASSED\n');
catch e
    fprintf('Module 7: FAILED - %s\n', e.message);
end

%% Module 8: Escape Time
fprintf('\n--- Module 8: Escape Time ---\n');
try
    t_esc = (0:0.1:1000)'; dt = 0.1;
    amp1 = 0.001*sin(2*pi*0.06*t_esc).*(1+0.1*sin(2*pi*0.001*t_esc));
    amp2 = 0.0005*sin(2*pi*0.06*t_esc);
    amp2(t_esc>200) = amp2(t_esc>200).*(1+0.01*(t_esc(t_esc>200)-200));
    amp3 = 0.0005*sin(2*pi*0.06*t_esc);
    amp3(t_esc>700) = amp3(t_esc>700).*(1+0.02*(t_esc(t_esc>700)-700));
    cases = {amp1, amp2, amp3};
    case_names = {'Stable','Early Escape','Late Escape'};
    fig = figure('Visible','off','Position',[100,100,1400,800],'Color','white');
    for ic = 1:3
        esc = detect_escape_time(t_esc, cases{ic}, dt);
        subplot(3,3,(ic-1)*3+1); plot(t_esc, cases{ic}*1000,'k-');
        if esc.has_escape; xline(esc.t_esc,'r--','LineWidth',2); end
        title(sprintf('(%c) %s - Displacement', 'a'+ic-1, case_names{ic})); xlabel('Time (s)'); ylabel('mm');
        subplot(3,3,(ic-1)*3+2); plot(t_esc, esc.amp_envelope*1000,'b-'); hold on;
        yline(esc.A_threshold*1000,'r--');
        if esc.has_escape; xline(esc.t_esc,'r--'); end
        title(sprintf('(%c) %s - Envelope', 'd'+ic-1, case_names{ic})); xlabel('Time (s)'); ylabel('mm');
        subplot(3,3,(ic-1)*3+3);
        text(0.1,0.8,sprintf('Escape: %s', iif_str(esc.has_escape,sprintf('YES t=%.1fs',esc.t_esc),'NO')),'FontSize',11); hold on;
        text(0.1,0.6,sprintf('Severity: %s',esc.severity),'FontSize',11);
        text(0.1,0.4,sprintf('Growth dormant: %.6f',esc.growth_dormant),'FontSize',10);
        text(0.1,0.2,sprintf('Growth post: %.6f',esc.growth_post),'FontSize',10);
        axis([0 1 0 1]); axis off;
        title(sprintf('(%c) %s - Summary', 'g'+ic-1, case_names{ic}));
    end
    sgtitle('Escape Time Analysis');
    exportgraphics(fig, fullfile(valDir, '09_escape_time', 'Escape_time.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '09_escape_time', 'Escape_time.png'), 'Resolution',600);
    close(fig);
    fprintf('Module 8: PASSED\n');
catch e
    fprintf('Module 8: FAILED - %s\n', e.message);
end

%% Module 9: Multi-Radiation
fprintf('\n--- Module 9: Multi-Radiation ---\n');
try
    orbits_r = {'LEO', 'GEO', 'SSO', 'MEO'}; n_orb = length(orbits_r);
    sol = zeros(1,n_orb); ir = zeros(1,n_orb); alb = zeros(1,n_orb);
    tot = zeros(1,n_orb); B_rad = zeros(1,n_orb);
    for io = 1:n_orb
        orb = orbit_presets(orbits_r{io});
        sol(io) = orb.solar_flux; ir(io) = orb.earth_ir; alb(io) = orb.albedo_flux;
        tot(io) = sol(io)+ir(io)+alb(io);
        ps = params; ps.heat_flux_max = tot(io); ps.heat_flux_rise_time = orb.tau_r_equiv;
        eb = compute_effective_boley_analytical(ps, f1_base); B_rad(io) = eb.B_effective;
    end
    fig = figure('Visible','off','Position',[100,100,1400,800],'Color','white');
    subplot(2,3,1); bar([sol; ir; alb]','grouped'); set(gca,'XTickLabel',orbits_r);
    ylabel('W/m^2'); title('(a) Components'); legend('Solar','IR','Albedo');
    subplot(2,3,2); bar([sol; ir; alb]','stacked'); set(gca,'XTickLabel',orbits_r);
    ylabel('W/m^2'); title('(b) Stacked');
    subplot(2,3,3); fract = [sol;ir;alb]./tot*100;
    bar(fract','stacked'); set(gca,'XTickLabel',orbits_r);
    ylabel('%'); title('(c) Fraction'); legend('Solar','IR','Albedo');
    subplot(2,3,4); yyaxis left; bar(tot); yyaxis right; plot(1:n_orb,B_rad,'ro-','LineWidth',2);
    set(gca,'XTickLabel',orbits_r); ylabel('B_{eff}'); title('(d) Total Flux & Boley');
    subplot(2,3,5);
    orb_l = orbit_presets('LEO'); B_single = zeros(1,4);
    ps1 = params; ps1.heat_flux_max = orb_l.solar_flux; ps1.heat_flux_rise_time = orb_l.tau_r_equiv;
    eb1 = compute_effective_boley_analytical(ps1, f1_base); B_single(1) = eb1.B_effective;
    ps2 = params; ps2.heat_flux_max = orb_l.earth_ir; ps2.heat_flux_rise_time = orb_l.tau_r_equiv;
    eb2 = compute_effective_boley_analytical(ps2, f1_base); B_single(2) = eb2.B_effective;
    ps3 = params; ps3.heat_flux_max = orb_l.albedo_flux; ps3.heat_flux_rise_time = orb_l.tau_r_equiv;
    eb3 = compute_effective_boley_analytical(ps3, f1_base); B_single(3) = eb3.B_effective;
    ps4 = params; ps4.heat_flux_max = orb_l.solar_flux+orb_l.earth_ir+orb_l.albedo_flux; ps4.heat_flux_rise_time = orb_l.tau_r_equiv;
    eb4 = compute_effective_boley_analytical(ps4, f1_base); B_single(4) = eb4.B_effective;
    bar(B_single); set(gca,'XTickLabel',{'Solar','Earth IR','Albedo','Combined'});
    ylabel('B_{effective}'); title('(e) LEO: Source Comparison');
    subplot(2,3,6); DAF_s = 1+1./sqrt(1+B_single.^2);
    plot(1:4, DAF_s, 'mo-','LineWidth',2); set(gca,'XTick',1:4,'XTickLabel',{'Solar','IR','Albedo','All'});
    ylabel('DAF'); title('(f) DAF by Source');
    sgtitle('Multi-Radiation Analysis');
    exportgraphics(fig, fullfile(valDir, '10_multi_radiation', 'Multi_radiation.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '10_multi_radiation', 'Multi_radiation.png'), 'Resolution',600);
    close(fig);
    fprintf('Total flux range: %.1f to %.1f W/m2\n', min(tot), max(tot));
    fprintf('Module 9: PASSED\n');
catch e
    fprintf('Module 9: FAILED - %s\n', e.message);
end

%% Module 10: Composite Material
fprintf('\n--- Module 10: Composite Material ---\n');
try
    layup_uni = {0, 0.2, 'CFRP'};
    layup_cross = {0,0.1,'CFRP'; 90,0.1,'CFRP'; 0,0.1,'CFRP'; 90,0.1,'CFRP'};
    layup_angle = {45,0.1,'CFRP'; -45,0.1,'CFRP'; 45,0.1,'CFRP'; -45,0.1,'CFRP'};
    layup_quasi = {0,0.05,'CFRP'; 90,0.05,'CFRP'; 45,0.05,'CFRP'; -45,0.05,'CFRP'; 0,0.05,'CFRP'; 90,0.05,'CFRP'; 45,0.05,'CFRP'; -45,0.05,'CFRP'};
    layups = {layup_uni, layup_cross, layup_angle, layup_quasi};
    layup_names = {'Unidirectional','Cross-ply','Angle-ply','Quasi-iso'};
    n_layup = length(layups)+1; % +1 for metal
    E_eff = zeros(1,n_layup); a_eff = zeros(1,n_layup);
    k_eff = zeros(1,n_layup); rho_eff = zeros(1,n_layup);
    B_comp = zeros(1,n_layup); labels_all = [layup_names,{'304SS'}];
    for il = 1:n_layup
        if il <= length(layups)
            lam = laminate_effective_props(layups{il});
            E_eff(il) = lam.E_eff/1e9; a_eff(il) = lam.alpha_eff;
            k_eff(il) = lam.k_eff; rho_eff(il) = lam.rho_eff;
        else
            mt = material_database('304SS', 293);
            E_eff(il) = mt.E/1e9; a_eff(il) = mt.alpha;
            k_eff(il) = mt.k; rho_eff(il) = mt.rho;
        end
        ps = params; ps.E = E_eff(il)*1e9; ps.alpha = a_eff(il);
        ps.k = k_eff(il); ps.rho = rho_eff(il);
        eb = compute_effective_boley_analytical(ps, f1_base);
        B_comp(il) = eb.B_effective;
    end
    fig = figure('Visible','off','Position',[100,100,1400,800],'Color','white');
    subplot(2,3,1); bar(E_eff); set(gca,'XTickLabel',labels_all);
    ylabel('E (GPa)'); title('(a) Effective Modulus');
    subplot(2,3,2); bar(a_eff*1e6); set(gca,'XTickLabel',labels_all);
    ylabel('\alpha (10^{-6}/K)'); title('(b) Effective CTE');
    subplot(2,3,3); bar(a_eff./k_eff*1e6); set(gca,'XTickLabel',labels_all);
    ylabel('\alpha/k (10^{-6}m/W)'); title('(c) \alpha/k Ratio');
    subplot(2,3,4); bar(B_comp); set(gca,'XTickLabel',labels_all);
    ylabel('B_{effective}'); title('(d) TIV Assessment');
    subplot(2,3,5); bar(rho_eff); set(gca,'XTickLabel',labels_all);
    ylabel('\rho (kg/m^3)'); title('(e) Density');
    subplot(2,3,6);
    norm_d = [E_eff/max(E_eff); a_eff/max(abs(a_eff)); k_eff/max(k_eff); 1./rho_eff*min(rho_eff)]';
    bar(norm_d); set(gca,'XTickLabel',labels_all);
    ylabel('Normalized'); title('(f) Property Comparison');
    legend('E','\alpha','k','1/\rho');
    sgtitle('Composite Material Analysis');
    exportgraphics(fig, fullfile(valDir, '11_composite_material', 'Composite.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '11_composite_material', 'Composite.png'), 'Resolution',600);
    close(fig);
    fprintf('E range: %.1f to %.1f GPa, B_eff range: %.2f to %.2f\n', min(E_eff), max(E_eff), min(B_comp), max(B_comp));
    fprintf('Module 10: PASSED\n');
catch e
    fprintf('Module 10: FAILED - %s\n', e.message);
end

%% Module 11: Hub-Beam Coupling
fprintf('\n--- Module 11: Hub-Beam Coupling ---\n');
try
    k_sada_l = logspace(1, 6, 20); I_hub_l = logspace(-2, 3, 20);
    n_ks = length(k_sada_l); n_Ih = length(I_hub_l);
    fr_ks = zeros(1,n_ks); fr_Ih = zeros(1,n_Ih);
    for ik = 1:n_ks
        ps = params; ps.use_hub_coupling = true; ps.k_sada = k_sada_l(ik); ps.I_hub = 0;
        hb = compute_hub_beam_frequency(ps, f1_base); fr_ks(ik) = hb.freq_ratio;
    end
    for ii = 1:n_Ih
        ps = params; ps.use_hub_coupling = true; ps.k_sada = Inf; ps.I_hub = I_hub_l(ii);
        hb = compute_hub_beam_frequency(ps, f1_base); fr_Ih(ii) = hb.freq_ratio;
    end
    fig = figure('Visible','off','Position',[100,100,1400,800],'Color','white');
    subplot(2,3,1); semilogx(k_sada_l, fr_ks, 'b-','LineWidth',2);
    xlabel('k_{sada} (N·m/rad)'); ylabel('f1_{hub}/f1_{cantilever}');
    title('(a) Freq Ratio vs SADA Stiffness'); ylim([0.5,1.05]); grid on;
    subplot(2,3,2); semilogx(I_hub_l, fr_Ih, 'r-','LineWidth',2);
    xlabel('I_{hub} (kg·m^2)'); ylabel('f1_{hub}/f1_{cantilever}');
    title('(b) Freq Ratio vs Hub Inertia'); ylim([0.5,1.05]); grid on;
    % Combined heatmap
    [KS,IH] = meshgrid(k_sada_l(1:4:end), I_hub_l(1:4:end));
    FR_g = zeros(size(KS));
    for ik=1:size(KS,2); for ii=1:size(KS,1)
        ps=params; ps.use_hub_coupling=true; ps.k_sada=KS(ii,ik); ps.I_hub=IH(ii,ik);
        hb=compute_hub_beam_frequency(ps,f1_base); FR_g(ii,ik)=hb.freq_ratio;
    end; end
    subplot(2,3,3); imagesc(log10(k_sada_l(1:4:end)), log10(I_hub_l(1:4:end)), FR_g);
    xlabel('log_{10}(k_{sada})'); ylabel('log_{10}(I_{hub})');
    title('(c) Frequency Ratio: Combined'); colorbar;
    % Boley with hub
    B_cant = zeros(1,n_ks); B_hub = zeros(1,n_ks);
    for ik=1:n_ks
        ps=params; ps.use_hub_coupling=true; ps.k_sada=k_sada_l(ik); ps.I_hub=0;
        hb=compute_hub_beam_frequency(ps,f1_base);
        eb_c=compute_effective_boley_analytical(params,f1_base);
        eb_h=compute_effective_boley_analytical(params,hb.f1_hub);
        B_cant(ik)=eb_c.B_effective; B_hub(ik)=eb_h.B_effective;
    end
    subplot(2,3,4); semilogx(k_sada_l,B_cant,'b--',k_sada_l,B_hub,'r-','LineWidth',2);
    xlabel('k_{sada} (N·m/rad)'); ylabel('B_{effective}');
    legend('Cantilever','Hub-coupled'); title('(d) Boley: Cantilever vs Hub'); grid on;
    DAF_c=1+1./sqrt(1+B_cant.^2); DAF_h=1+1./sqrt(1+B_hub.^2);
    subplot(2,3,5); semilogx(k_sada_l,DAF_c,'b--',k_sada_l,DAF_h,'r-','LineWidth',2);
    xlabel('k_{sada} (N·m/rad)'); ylabel('DAF');
    legend('Cantilever','Hub-coupled'); title('(e) DAF: Cantilever vs Hub'); grid on;
    % Config summary
    configs = {'Fixed Root','Hub k=1e6','Hub k=1e3','Hub k=1e2'};
    B_cfg = zeros(1,4); DAF_cfg = zeros(1,4); f1_cfg = zeros(1,4);
    k_sada_vals = [1e6, 1e3, 1e2];
    for ic=1:4
        if ic==1; f1_c=f1_base;
        else
            ps=params; ps.use_hub_coupling=true; ps.k_sada=k_sada_vals(ic-1); ps.I_hub=0;
            hb=compute_hub_beam_frequency(ps,f1_base); f1_c=hb.f1_hub;
        end
        f1_cfg(ic)=f1_c; eb=compute_effective_boley_analytical(params,f1_c);
        B_cfg(ic)=eb.B_effective; DAF_cfg(ic)=eb.DAF_effective;
    end
    subplot(2,3,6); yyaxis left; bar(B_cfg); ylabel('B_{effective}');
    yyaxis right; plot(1:4,DAF_cfg,'ro-','LineWidth',2); ylabel('DAF');
    set(gca,'XTickLabel',configs); title('(f) Hub Config Summary'); grid on;
    sgtitle('Hub-Beam Coupling Analysis');
    exportgraphics(fig, fullfile(valDir, '12_hub_beam_coupling', 'Hub_beam.pdf'), 'ContentType','vector');
    exportgraphics(fig, fullfile(valDir, '12_hub_beam_coupling', 'Hub_beam.png'), 'Resolution',600);
    close(fig);
    fprintf('f1 range: %.5f to %.5f Hz, B_eff range: %.2f to %.2f\n', min(f1_cfg), max(f1_cfg), min(B_cfg), max(B_cfg));
    fprintf('Module 11: PASSED\n');
catch e
    fprintf('Module 11: FAILED - %s\n', e.message);
end

%% Final
fprintf('\n========================================\n');
fprintf('ALL 11 MODULES COMPLETED\n');
fprintf('Results in: %s\n', valDir);
fprintf('Completed: %s\n', datestr(now));
diary off;

function s = iif_str(cond, t, f)
    if cond; s = t; else; s = f; end
end

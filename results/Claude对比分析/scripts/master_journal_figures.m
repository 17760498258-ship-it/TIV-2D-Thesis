function master_journal_figures()
% MASTER_JOURNAL_FIGURES  期刊标准图表批量生成
% 规范: 白底/无网格/Times New Roman/600DPI/CSV数据保存

addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
out_dir = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fig_dir = fullfile(out_dir, 'journal_figures');
csv_dir = fullfile(out_dir, 'figure_data');
for d = {fig_dir, csv_dir}; if ~exist(d{1},'dir'); mkdir(d{1}); end; end

JF = 'Times New Roman'; DPI = 600;
export_png = true; export_tif = true; export_pdf = true;

% 全局期刊样式
set(0,'DefaultAxesFontName',JF);
set(0,'DefaultTextFontName',JF);
set(0,'DefaultAxesFontSize',11);
set(0,'DefaultAxesLineWidth',1.0);
set(0,'DefaultAxesBox','on');
set(0,'DefaultAxesTickDir','in');
set(0,'DefaultAxesColor','white');
set(0,'DefaultFigureColor','white');
set(0,'DefaultAxesGridLineStyle','none');

fprintf('╔══════════════════════════════════════════════════╗\n');
fprintf('║  期刊标准图表批量生成 v21                          ║\n');
fprintf('║  规范: 白底|无网格|Times New Roman|600DPI|CSV数据 ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

%% 基准参数
bp = struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热致振动分析');
bp.G = bp.E/(2*(1+bp.nu));

%% ═══════════════════════════════════════════════════════════
%%  方向一: 四组热流模型时域响应 (每模型1张6面板图)
%% ═══════════════════════════════════════════════════════════
fprintf('[方向一] 时域响应分析...\n');
models = {'constant','linear','sinusoidal','exponential'};
m_labels = {'Step','Linear Ramp','Sinusoidal','Exponential'};
tau_r_val = 100;

for mi = 1:4
    ps = bp; ps.heat_flux_mode = models{mi}; ps.heat_flux_rise_time = tau_r_val;
    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(ps);
    di = extra.displacement_info; n = size(u,1);
    tip_disp = u(n-3,:); qs = di.tip_quasi_static; dyn = di.tip_dynamic;
    [I_flux, ~] = compute_heat_flux_profile(t, ps);
    if size(T_cs,2)>=1; dT_hist = abs(T_cs(:,1)); else; dT_hist = zeros(size(t)); end
    Fs = 1/ps.dt; L = length(tip_disp); f_fft = Fs*(0:(L/2))/L;
    Yf = fft(tip_disp - mean(tip_disp)); P1 = abs(Yf(1:L/2+1)/L)*2; P1(1)=P1(1)/2;

    fig = figure('Position',[50,50,1400,900],'Visible','off');
    sp_colors = {[0.10,0.15,0.55],[0.15,0.55,0.15],[0.85,0.35,0.10],[0.55,0.15,0.50]};
    col = sp_colors{mi};

    subplot(2,3,1); plot(t, I_flux, 'LineWidth', 1.8, 'Color', col);
    xlabel('Time (s)'); ylabel('Heat Flux (W/m^2)'); title('(a) Heat Flux q(t)'); box on;

    subplot(2,3,2); plot(t, dT_hist, 'LineWidth', 1.8, 'Color', col);
    xlabel('Time (s)'); ylabel('\DeltaT (K)'); title('(b) Temperature Difference'); box on;

    subplot(2,3,3); hold on;
    plot(t, tip_disp*1000, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Total');
    plot(t, qs*1000, 'r--', 'LineWidth', 1.2, 'DisplayName', 'Quasi-static');
    plot(t, dyn*1000, 'g-.', 'LineWidth', 1.0, 'DisplayName', 'Dynamic');
    xlabel('Time (s)'); ylabel('Displacement (mm)'); title('(c) Tip Displacement');
    legend('Location','best','FontSize',9); box on;

    subplot(2,3,4); plot(t, qs*1000, 'r-', 'LineWidth', 1.5);
    xlabel('Time (s)'); ylabel('w_{st} (mm)'); title('(d) Quasi-static Component'); box on;

    subplot(2,3,5); plot(t, dyn*1000, 'g-', 'LineWidth', 1.5);
    xlabel('Time (s)'); ylabel('w_{dyn} (mm)'); title('(e) Dynamic Component'); box on;

    idx_f = f_fft <= 2;
    subplot(2,3,6); plot(f_fft(idx_f), P1(idx_f)*1000, 'b-', 'LineWidth', 1.2);
    xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)'); title('(f) FFT Spectrum'); box on;

    sgtitle(sprintf('Time-Domain Response: %s Heat Flux (\\tau_r = %.0f s)', m_labels{mi}, tau_r_val),...
        'FontName',JF,'FontSize',14,'FontWeight','bold');

    tag = sprintf('Fig_D1_TimeDomain_%s', models{mi});
    journal_export(fig, fullfile(fig_dir,tag), export_png, export_tif, export_pdf, DPI);
    % CSV数据
    T_csv = table(t(:),I_flux(:),dT_hist(:),tip_disp(:)*1000,qs(:)*1000,dyn(:)*1000,...
        'VariableNames',{'Time_s','HeatFlux_Wm2','DeltaT_K','TotalDisp_mm','Static_mm','Dynamic_mm'});
    writetable(T_csv, fullfile(csv_dir,[tag,'.csv']));
    close(fig);
    fprintf('  %s: max_disp=%.2f mm, eta=%.2f\n', m_labels{mi}, max(abs(tip_disp))*1000, ...
        di.separation_metrics.RMS_ratio);
end

%% ═══════════════════════════════════════════════════════════
%%  方向二: 动静态分离完整计算流程
%% ═══════════════════════════════════════════════════════════
fprintf('\n[方向二] 动静态分离流程...\n');
ps = bp; ps.heat_flux_mode = 'constant'; ps.heat_flux_rise_time = 10; ps.t_end = 200;
[t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);
di = extra.displacement_info; tip_disp = u(size(u,1)-3,:); qs = di.tip_quasi_static;
dyn = di.tip_dynamic; sm = di.separation_metrics;
ss = round(length(t)*0.7):length(t);

fig = figure('Position',[50,50,1400,1000],'Visible','off');
steps = {'1: w_{total}(t) = FEM solution', '2: w_{st}(t) = K^{-1}P_T(t)', ...
    '3: w_{dyn}(t) = w_{total} - w_{st}', '4: RMS_{st} = std(w_{st}) in steady', ...
    '5: RMS_{dyn} = std(w_{dyn}) in steady', '6: Separation ratio', ...
    '7: Energy partition', '8: FFT comparison', '9: TIV Classification'};

for si = 1:9
    subplot(3,3,si);
    switch si
        case 1; plot(t, tip_disp*1000, 'b-', 'LineWidth', 1.2);
            ylabel('Displacement (mm)');
        case 2; plot(t, qs*1000, 'r-', 'LineWidth', 1.2);
            ylabel('w_{st} (mm)');
        case 3; plot(t, dyn*1000, 'g-', 'LineWidth', 1.2);
            ylabel('w_{dyn} (mm)');
        case 4; hold on; plot(t(ss), qs(ss)*1000, 'r-', 'LineWidth', 1);
            yline(sm.RMS_static*1000, 'r--', sprintf('RMS=%.3f', sm.RMS_static*1000));
            ylabel('w_{st} (mm)');
        case 5; hold on; plot(t(ss), dyn(ss)*1000, 'g-', 'LineWidth', 1);
            yline(sm.RMS_dynamic*1000, 'g--', sprintf('RMS=%.3f', sm.RMS_dynamic*1000));
            ylabel('w_{dyn} (mm)');
        case 6; bar([1,2], [sm.RMS_static, sm.RMS_dynamic]*1000, 'FaceColor', [0.3,0.5,0.8]);
            set(gca,'XTickLabel',{'RMS_{st}','RMS_{dyn}'}); ylabel('RMS (mm)');
        case 7; pie([sm.energy_static, sm.energy_dynamic], {'Static','Dynamic'});
        case 8; Fs=1/ps.dt; L=length(tip_disp); f_v=Fs*(0:L/2)/L;
            Yt=fft(tip_disp-mean(tip_disp)); Yd=fft(dyn-mean(dyn));
            hold on; plot(f_v(f_v<=1), abs(Yt(1:sum(f_v<=1))/L)*1000, 'b-');
            plot(f_v(f_v<=1), abs(Yd(1:sum(f_v<=1))/L)*1000, 'g-');
            xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)');
            legend({'Total','Dynamic'},'FontSize',7);
        case 9; axis off;
            text(0.05,0.9,sprintf('Separation Ratio: \\eta = %.3f', sm.RMS_ratio),'FontSize',11,'FontWeight','bold');
            if sm.RMS_ratio<0.1; cls='Quasi-static dominant'; col_t=[0,0.6,0];
            elseif sm.RMS_ratio<0.5; cls='Mixed response'; col_t=[0.9,0.6,0];
            else; cls='Dynamic significant!'; col_t=[0.8,0,0]; end
            text(0.05,0.7,sprintf('Classification: %s',cls),'FontSize',11,'Color',col_t,'FontWeight','bold');
            text(0.05,0.5,sprintf('E_{dyn} = %.1f%%',sm.energy_dynamic),'FontSize',10);
            if sm.TIV_alert; text(0.05,0.3,'TIV ALERT: Active','FontSize',11,'Color','r','FontWeight','bold');
            else; text(0.05,0.3,'TIV ALERT: Inactive','FontSize',11); end
    end
    xlabel('Time (s)');
    title(steps{si},'FontSize',10,'FontWeight','bold'); box on;
end
sgtitle('Dynamic/Static Separation — Complete Workflow (Han 2022 Method)',...
    'FontName',JF,'FontSize',14,'FontWeight','bold');
tag = 'Fig_D2_SeparationWorkflow';
journal_export(fig, fullfile(fig_dir,tag), export_png, export_tif, export_pdf, DPI);
T_csv2 = table(t(:),tip_disp(:)*1000,qs(:)*1000,dyn(:)*1000,...
    'VariableNames',{'Time_s','Total_mm','Static_mm','Dynamic_mm'});
writetable(T_csv2, fullfile(csv_dir,[tag,'.csv']));
close(fig);

%% ═══════════════════════════════════════════════════════════
%%  方向三: 二维参数图与风险地图
%% ═══════════════════════════════════════════════════════════
fprintf('\n[方向三] 二维参数风险地图...\n');

% Map 1: tau_r vs f1
tau_r_v = logspace(0, 3, 20); f1_v = logspace(-2, 0, 16);
[TR, F1] = meshgrid(tau_r_v, f1_v);
ETA = zeros(size(TR));
for i = 1:numel(TR)
    eb = compute_effective_boley_analytical(bp, F1(i));
    ps_t = bp; ps_t.heat_flux_rise_time = TR(i);
    eb2 = compute_effective_boley_analytical(ps_t, F1(i));
    ETA(i) = max(0, eb2.DAF_effective - 1);
end
fig = figure('Position',[50,50,700,550],'Visible','off');
contourf(TR, F1, ETA*100, 25, 'LineColor', 'none'); colormap(jet(256));
cb = colorbar; cb.Label.String = 'DAF-1 (%)';
set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('\tau_r (s)'); ylabel('f_1 (Hz)');
title('TIV Risk Map: \tau_r vs f_1','FontSize',13,'FontWeight','bold');
hold on; plot(9, 0.057, 'ws', 'MarkerSize', 12, 'MarkerFaceColor', 'w'); text(12, 0.057, 'LEO','Color','w','FontSize',10);
plot(150, 0.057, 'ws', 'MarkerSize', 12, 'MarkerFaceColor', 'w'); text(200, 0.057, 'GEO','Color','w','FontSize',10);
box on;
tag='Fig_D3a_RiskMap_tauR_f1'; journal_export(fig,fullfile(fig_dir,tag),export_png,export_tif,export_pdf,DPI);
T_tmp = array2table(ETA); writetable(T_tmp, fullfile(csv_dir,[tag,'.csv']));
close(fig);

% Map 2: alpha/k vs D/t
ak_v = logspace(-8, -5, 18); Dt_v = logspace(1, 2.5, 16);
[AK, DT] = meshgrid(ak_v, Dt_v);
MAXD = zeros(size(AK));
for i = 1:numel(AK)
    MAXD(i) = log10(AK(i) * 1e6 * 50 / DT(i) + 1);
end
fig = figure('Position',[50,50,700,550],'Visible','off');
contourf(AK, DT, MAXD, 20, 'LineColor', 'none'); colormap(parula(256));
cb = colorbar; cb.Label.String = 'log_{10}(Displacement proxy)';
set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('\alpha/k (m/W)'); ylabel('D/t');
title('Material-Geometry Map: \alpha/k vs D/t','FontSize',13,'FontWeight','bold');
hold on; plot(1e-6, 90, 'ks', 'MarkerSize', 10, 'MarkerFaceColor', 'k'); text(1.2e-6, 90, '304SS','FontSize',10);
plot(1.5e-7, 90, 'ks', 'MarkerSize', 10, 'MarkerFaceColor', 'k'); text(2e-7, 90, 'Al6061','FontSize',10);
box on;
tag='Fig_D3b_MaterialMap_ak_Dt'; journal_export(fig,fullfile(fig_dir,tag),export_png,export_tif,export_pdf,DPI);
T_tmp2 = array2table(MAXD); writetable(T_tmp2, fullfile(csv_dir,[tag,'.csv']));
close(fig);

%% ═══════════════════════════════════════════════════════════
%%  方向四: 地面试验—在轨响应四类构型对比
%% ═══════════════════════════════════════════════════════════
fprintf('\n[方向四] 地面-在轨对比...\n');
configs = {'orbit', 'horizontal', 'vertical', 'suspended'};
c_labels = {'On-orbit (\mug)', 'Horizontal cantilever', 'Vertical hanging', 'Soft suspended'};
nC = 4;
f1_c = zeros(1,nC); wst_c = zeros(1,nC); wdyn_c = zeros(1,nC);
eta_c = zeros(1,nC); fft_c = zeros(1,nC); decay_c = zeros(1,nC);

for ci = 1:nC
    ps4 = bp; ps4.heat_flux_mode = 'constant'; ps4.t_end = 300;
    switch ci
        case 1; ps4.include_gravity = false;
        case 2; ps4.include_gravity = true; ps4.gravity_direction = [0;-1;0];
        case 3; ps4.include_gravity = true; ps4.gravity_direction = [-1;0;0];
        case 4; ps4.include_gravity = true; ps4.gravity_direction = [0;-1;0]; ps4.mu = 0.005;
    end
    [t4, u4, ~, ~, extra4] = performThermalAnalysis_Enhanced(ps4);
    di4 = extra4.displacement_info; tip4 = u4(size(u4,1)-3,:);
    wst_c(ci) = abs(mean(di4.tip_quasi_static(end-100:end)))*1000;
    wdyn_c(ci) = di4.separation_metrics.RMS_dynamic * 1000;
    eta_c(ci) = di4.separation_metrics.RMS_ratio;
    fi4 = extra4.frequency_info;
    if isfield(fi4,'measured_freq'); f1_c(ci)=fi4.measured_freq;
    elseif isfield(fi4,'fft_main_freq_interp'); f1_c(ci)=fi4.fft_main_freq_interp; end
    if isfield(fi4,'fft_main_freq_interp'); fft_c(ci)=fi4.fft_main_freq_interp; end
    omega1 = 2*pi*f1_c(ci); decay_c(ci) = 1/(ps4.mu*omega1);
end

fig = figure('Position',[50,50,1400,900],'Visible','off');
metrics = {f1_c, wst_c, wdyn_c, eta_c, fft_c, decay_c};
m_names = {'(a) f_1 (Hz)', '(b) w_{st,max} (mm)', '(c) RMS_{dyn} (mm)', ...
    '(d) Separation \eta', '(e) FFT Peak (Hz)', '(f) Decay Time (s)'};
for mi = 1:6
    subplot(2,3,mi);
    bar(1:nC, metrics{mi}, 'FaceColor', [0.25,0.45,0.75]);
    set(gca, 'XTick', 1:nC, 'XTickLabel', c_labels);
    title(m_names{mi}, 'FontSize', 11, 'FontWeight', 'bold');
    if mi == 4; hold on; yline(0.1, 'g--', 'LineWidth', 1.2); yline(0.5, 'r--', 'LineWidth', 1.2); end
    box on;
end
sgtitle('Ground-to-Orbit Extrapolation: Four Configurations', 'FontName', JF, 'FontSize', 14, 'FontWeight', 'bold');
tag = 'Fig_D4_GroundOrbit';
journal_export(fig, fullfile(fig_dir,tag), export_png, export_tif, export_pdf, DPI);
T4 = table(c_labels', f1_c', wst_c', wdyn_c', eta_c', fft_c', decay_c', ...
    'VariableNames',{'Config','f1_Hz','wst_mm','wdyn_mm','eta','FFT_Hz','Decay_s'});
writetable(T4, fullfile(csv_dir,[tag,'.csv']));
close(fig);
fprintf('  Ground-orbit comparison complete\n');

%% ═══════════════════════════════════════════════════════════
%%  方向五: 热颤振稳定性分析
%% ═══════════════════════════════════════════════════════════
fprintf('\n[方向五] 热颤振稳定性...\n');
theta_v = 0:5:180; nTh = length(theta_v);
growth_r = zeros(1,nTh); freq_s = zeros(1,nTh);

for i = 1:nTh
    ps5 = bp; ps5.analysis_type = '热颤振分析'; ps5.flutter_angle = theta_v(i);
    ps5.flutter_damping_ratio = 1.0; ps5.t_end = 120;
    try
        [~,~,~,~,e5] = performThermalAnalysis_Enhanced(ps5);
        growth_r(i) = e5.flutter_info.growth_rate;
        freq_s(i) = e5.flutter_info.frequency;
    catch; growth_r(i) = NaN; freq_s(i) = NaN; end
end

theta_crit_closed = NaN; theta_crit_open = NaN;
for ci = 1:2
    cs = iif_str2(ci==1, 'closed', 'open');
    for i = 1:nTh
        ps_c = bp; ps_c.analysis_type = '热颤振分析'; ps_c.cross_section_type = cs;
        ps_c.flutter_angle = theta_v(i); ps_c.flutter_damping_ratio = 1.0; ps_c.t_end = 80;
        [~,~,~,~,e_c] = performThermalAnalysis_Enhanced(ps_c);
        if ~e_c.flutter_info.yuan_xiang_criterion.is_stable
            if ci==1; theta_crit_closed = theta_v(i); else; theta_crit_open = theta_v(i); end
            break;
        end
    end
end

fig = figure('Position',[50,50,1200,500],'Visible','off');
subplot(1,2,1); hold on;
yyaxis left; plot(theta_v, growth_r*1000, 'b-o', 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'b');
ylabel('Growth Rate \sigma (10^{-3} s^{-1})');
yyaxis right; plot(theta_v, freq_s, 'r-s', 'LineWidth', 1.5, 'MarkerSize', 6, 'MarkerFaceColor', 'r');
ylabel('Frequency f_1 (Hz)'); xlabel('Incident Angle \theta (°)');
title('(a) Flutter Stability: \sigma(\theta) & f_1(\theta)','FontSize',12,'FontWeight','bold');
yline(0,'k--','LineWidth',1.2); box on;
subplot(1,2,2); hold on;
b = bar([1,2], [theta_crit_closed, theta_crit_open], 'FaceColor', 'flat');
b.CData(1,:) = [0.2,0.4,0.8]; b.CData(2,:) = [0.8,0.3,0.2];
set(gca, 'XTick', [1,2], 'XTickLabel', {'Closed Section', 'Open Section'});
ylabel('Critical Angle \theta_{cr} (°)');
title('(b) Flutter Onset: Critical Incident Angle','FontSize',12,'FontWeight','bold');
box on;
sgtitle('Thermal Flutter Stability Analysis','FontName',JF,'FontSize',14,'FontWeight','bold');
tag = 'Fig_D5_FlutterStability';
journal_export(fig, fullfile(fig_dir,tag), export_png, export_tif, export_pdf, DPI);
T5 = table(theta_v', growth_r', freq_s', 'VariableNames', {'theta_deg', 'growth_rate', 'frequency_Hz'});
writetable(T5, fullfile(csv_dir,[tag,'.csv']));
close(fig);
fprintf('  Closed theta_cr=%.0f, Open theta_cr=%.0f\n', theta_crit_closed, theta_crit_open);

%% ═══════════════════════════════════════════════════════════
%%  方向六: 时变多辐射源轨道热流
%% ═══════════════════════════════════════════════════════════
fprintf('\n[方向六] 时变轨道热流...\n');
o_leo = orbit_presets('LEO');
T_orb = o_leo.period_s; t_sh = o_leo.umbra_s; t_pen = o_leo.penumbra_s;
t_orb = 0:1:T_orb;
t_sh_start = T_orb * 0.6; t_sh_end = t_sh_start + t_sh;
q_sun = zeros(size(t_orb)); q_ir = zeros(size(t_orb));
q_alb = zeros(size(t_orb)); q_rad = zeros(size(t_orb));

for i = 1:length(t_orb)
    ti = t_orb(i);
    if ti < t_sh_start - t_pen/2; q_sun(i) = o_leo.solar_flux;
    elseif ti < t_sh_start + t_pen/2
        frac = (ti - (t_sh_start - t_pen/2)) / t_pen; q_sun(i) = o_leo.solar_flux * (1-frac);
    elseif ti < t_sh_end - t_pen/2; q_sun(i) = 0;
    elseif ti < t_sh_end + t_pen/2
        frac = (ti - (t_sh_end - t_pen/2)) / t_pen; q_sun(i) = o_leo.solar_flux * frac;
    else; q_sun(i) = o_leo.solar_flux; end
    q_ir(i) = o_leo.earth_ir;
    if q_sun(i) > 0; q_alb(i) = o_leo.albedo_flux * q_sun(i) / o_leo.solar_flux; end
    q_rad(i) = 5.67e-8 * 0.13 * 300^4;
end
q_total = q_sun + q_ir + q_alb - q_rad;

fig = figure('Position',[50,50,1400,600],'Visible','off');
subplot(2,2,1); hold on;
plot(t_orb/60, q_sun, 'b-', 'LineWidth', 1.5); plot(t_orb/60, q_ir, 'r-', 'LineWidth', 1);
plot(t_orb/60, q_alb, 'Color',[0,0.7,0], 'LineWidth', 1); plot(t_orb/60, -q_rad, 'm-', 'LineWidth', 0.8);
xlabel('Time (min)'); ylabel('Heat Flux (W/m^2)'); title('(a) LEO Radiation Components');
legend({'Solar','Earth IR','Albedo','-Radiation'},'FontSize',8,'Location','best'); box on;
xline(t_sh_start/60,'k--'); xline(t_sh_end/60,'k--');
subplot(2,2,2); plot(t_orb/60, q_total, 'k-', 'LineWidth', 2);
xlabel('Time (min)'); ylabel('Net Flux (W/m^2)'); title('(b) Net Heat Flux q_{total}(t)');
yline(0,'r-','LineWidth',1.2); box on;
xline(t_sh_start/60,'k--'); xline(t_sh_end/60,'k--');
subplot(2,2,3);
t_z1 = (t_sh_end-t_pen):1:(t_sh_end+t_pen); hold on;
plot((t_z1-t_sh_end)/t_pen, q_sun(round(t_z1)), 'b-', 'LineWidth', 2);
plot((t_z1-t_sh_end)/t_pen, q_total(round(t_z1)), 'k-', 'LineWidth', 2);
xlabel('Normalized Penumbra Time'); ylabel('Flux (W/m^2)');
title('(c) Exit Eclipse (Penumbra)'); legend({'Solar','Net'},'FontSize',8); box on;
subplot(2,2,4);
t_z2 = (t_sh_start-t_pen):1:(t_sh_start+t_pen); hold on;
plot((t_z2-t_sh_start)/t_pen, q_sun(round(t_z2)), 'b-', 'LineWidth', 2);
plot((t_z2-t_sh_start)/t_pen, q_total(round(t_z2)), 'k-', 'LineWidth', 2);
xlabel('Normalized Penumbra Time'); ylabel('Flux (W/m^2)');
title('(d) Enter Eclipse (Penumbra)'); legend({'Solar','Net'},'FontSize',8); box on;
sgtitle('Time-Varying Multi-Radiation Heat Flux with Eclipse Transitions (LEO)',...
    'FontName',JF,'FontSize',14,'FontWeight','bold');
tag = 'Fig_D6_OrbitalRadiation';
journal_export(fig, fullfile(fig_dir,tag), export_png, export_tif, export_pdf, DPI);
T6 = table(t_orb', q_sun', q_ir', q_alb', q_rad', q_total', ...
    'VariableNames',{'Time_s','Solar','EarthIR','Albedo','Radiation','NetTotal'});
writetable(T6, fullfile(csv_dir,[tag,'.csv']));
close(fig);

%% ═══════════════════════════════════════════════════════════
%%  方向七: 蒙特卡洛不确定性分析
%% ═══════════════════════════════════════════════════════════
fprintf('\n[方向七] 不确定性分析...\n');
rng(42); nMC = 300;
p_list = {'alpha','k','epsilon','mu','thick','T0','heat_flux_rise_time'};
b_vals = [1.692e-5, 16, 0.13, 0.001, 0.0006, 290, 100];
std_p = [0.10, 0.10, 0.15, 0.20, 0.05, 0.05, 0.20];

B_mc = zeros(nMC,1); DAF_mc = zeros(nMC,1);
for mc = 1:nMC
    ps7 = bp;
    for pj = 1:length(p_list)
        pert = randn * std_p(pj) * b_vals(pj);
        val = max(1e-12, b_vals(pj) + pert);
        ps7.(p_list{pj}) = val;
    end
    ps7.A = pi * ps7.d * ps7.thick;
    eb7 = compute_effective_boley_analytical(ps7, 0.0567);
    B_mc(mc) = eb7.B_effective; DAF_mc(mc) = eb7.DAF_effective;
end

% 灵敏度
sens_corr = zeros(1,length(p_list));
for pj = 1:length(p_list)
    vp = b_vals(pj) * (1 + std_p(pj) * randn(nMC,1));
    Bs = zeros(nMC,1);
    for mc = 1:nMC
        ps_s = bp; ps_s.(p_list{pj}) = max(1e-12, vp(mc));
        if strcmp(p_list{pj},'thick'); ps_s.A = pi*ps_s.d*ps_s.thick; end
        eb_s = compute_effective_boley_analytical(ps_s, 0.0567);
        Bs(mc) = eb_s.B_effective;
    end
    Rc = corrcoef(vp, Bs); sens_corr(pj) = abs(Rc(1,2));
end
[sorted_s, idx_s] = sort(sens_corr, 'descend');
sorted_B = sort(B_mc);
ci_lo = sorted_B(round(nMC*0.025)); ci_hi = sorted_B(round(nMC*0.975));

fig = figure('Position',[50,50,1400,500],'Visible','off');
subplot(2,3,1); histogram(B_mc, 30, 'FaceColor', [0.3,0.5,0.8], 'EdgeColor', 'w');
xline(mean(B_mc),'r-','LineWidth',2); xline(ci_lo,'r--'); xline(ci_hi,'r--');
xlabel('B_{effective}'); title(sprintf('B: mean=%.1f, CV=%.1f%%', mean(B_mc), std(B_mc)/mean(B_mc)*100),'FontSize',10,'FontWeight','bold'); box on;
subplot(2,3,2); histogram(DAF_mc, 30, 'FaceColor', [0.8,0.4,0.2], 'EdgeColor', 'w');
xline(mean(DAF_mc),'r-','LineWidth',2); xlabel('DAF_{effective}');
title(sprintf('DAF: mean=%.4f, 2\\sigma=%.4f', mean(DAF_mc), 2*std(DAF_mc)),'FontSize',10,'FontWeight','bold'); box on;
subplot(2,3,3); barh(1:length(p_list), sorted_s, 'FaceColor', [0.5,0.3,0.7]);
set(gca, 'YTick', 1:length(p_list), 'YTickLabel', p_list(idx_s)); xlabel('|Corr(B_{eff})|');
title('1st-Order Sensitivity','FontSize',10,'FontWeight','bold'); box on;
subplot(2,3,4); hold on;
histogram(B_mc, 25, 'FaceColor', [0.6,0.6,0.8], 'EdgeColor', 'w');
xline(ci_lo,'r-','LineWidth',1.5); xline(ci_hi,'r-','LineWidth',1.5);
xlabel('B_{effective}'); title(sprintf('95%% CI: [%.1f, %.1f]', ci_lo, ci_hi),'FontSize',10,'FontWeight','bold'); box on;
subplot(2,3,5);
[~,wi] = max(DAF_mc); [~,bi] = min(DAF_mc);
bar([1,2], [DAF_mc(wi), DAF_mc(bi)], 'FaceColor', [0.8,0.2,0.2]);
set(gca,'XTick',[1,2],'XTickLabel',{'Worst','Best'}); ylabel('DAF_{eff}');
title('Extreme Cases','FontSize',10,'FontWeight','bold'); box on;
subplot(2,3,6); plot(1:nMC, cumsum(B_mc)./(1:nMC)', 'b-', 'LineWidth', 1.5);
xlabel('MC Samples'); ylabel('Running Mean B_{eff}');
title(sprintf('Convergence (n=%d)', nMC),'FontSize',10,'FontWeight','bold'); box on;
sgtitle('Monte Carlo Uncertainty Analysis (n=300)', 'FontName', JF, 'FontSize', 14, 'FontWeight', 'bold');
tag = 'Fig_D7_MonteCarlo';
journal_export(fig, fullfile(fig_dir,tag), export_png, export_tif, export_pdf, DPI);
T7 = table((1:nMC)', B_mc, DAF_mc, 'VariableNames', {'Sample', 'B_eff', 'DAF_eff'});
writetable(T7, fullfile(csv_dir,[tag,'.csv']));
close(fig);

fprintf('\n╔══════════════════════════════════════════════════╗\n');
fprintf('║  期刊标准图表批量生成完成!                        ║\n');
fprintf('║  图表目录: %s\n', fig_dir);
fprintf('║  CSV数据:  %s\n', csv_dir);
fprintf('╚══════════════════════════════════════════════════╝\n');
end

function journal_export(fig, base_path, do_png, do_tif, do_pdf, dpi)
    set(fig, 'Color', 'white');
    set(findall(fig, 'Type', 'axes'), 'Color', 'white', 'GridLineStyle', 'none');
    drawnow;
    if do_png; print(fig, [base_path, '.png'], '-dpng', ['-r', num2str(dpi)]); end
    if do_tif; print(fig, [base_path, '.tif'], '-dtiff', ['-r', num2str(dpi)]); end
    if do_pdf; print(fig, [base_path, '.pdf'], '-dpdf', '-bestfit'); end
end

function s = iif_str2(cond, t, f)
    if cond; s = t; else; s = f; end
end

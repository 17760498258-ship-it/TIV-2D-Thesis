%% verify_sens_v24.m — Sensitivity regression + fix verification
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_sens_params();

%% Regression baseline
fprintf('=== Sensitivity Regression Baseline ===\n');
result = compute_boley_sensitivity_v23(p, 0.30);
fprintf('B_base = %.2f\n', result.B_base);
fprintf('f1_base = %.6f Hz\n', result.f1_base);
fprintf('tau_th = %.3f s\n', result.tau_th);
fprintf('\nRanking (|S_central|):\n');
for r = 1:5
    i = result.ranking(r);
    fprintf('  #%d %-15s S=%+7.2f  Span=%.0f%%  B_low=%.1f  B_high=%.1f\n',...
        r, result.pnames{i}, result.S_central(i), result.span_pct(i),...
        result.B_low(i), result.B_high(i));
end
fprintf('\nS_tau computation check:\n');
for r = 1:5
    i = result.ranking(r);
    fprintf('  %-15s S_B=%+6.2f  S_omega=%+6.2f  S_tau(resid)=%+6.2f  residual=%+.4f\n',...
        result.pnames{i}, result.S_central(i), result.S_omega(i),...
        result.S_tau(i), result.S_central(i)-result.S_omega(i)-result.S_tau(i));
end

fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22();
    pause(2); close(findall(0,'Type','figure'));
    fprintf('GUI_OK\n');
catch ME, fprintf('GUI_ERR: %s\n', ME.message); end

function p = local_sens_params()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.analysis_type='therm_vib';
p.vsun=[1;0;sqrt(3)]; p.vsun=p.vsun/norm(p.vsun);
p.heat_flux_mode='sinusoidal'; p.heat_flux_max=1372;
p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.heat_flux_cyclic=false; p.cross_section_type='closed';
end

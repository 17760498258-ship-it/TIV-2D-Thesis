%% verify_sep_v24.m — Separation module fix verification
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_sep_params();

fprintf('=== Separation v24 Fix Verification ===\n');
result = compute_separation_comparison_v23(p);
fprintf('f1 = %.6f Hz\n\n', result.f1);

for i = 1:4
    c = result.cases{i};
    daf_str = 'N/A';
    if isfinite(c.DAF_theory), daf_str = sprintf('%.4f', c.DAF_theory); end
    fprintf('%s: eta=%.4f RMS_dyn=%.3fmm PeakRatio=%.4f DAF_thy=%s DAF_ext=%.4f QS=%s\n',...
        c.name, c.post.eta, c.post.RMS_dyn*1000, c.post.peak_resp_ratio,...
        daf_str, c.DAF_ext, c.qs_source);
end

fprintf('\n--- Cross-check with Boley ---\n');
p_step = p; p_step.heat_flux_rise_time = 0; p_step.heat_flux_mode = 'constant';
r_b = compute_boley_screening_v22(p_step, struct('n_dense',50));
fprintf('Boley Step DAF_screening = %.4f\n', r_b.DAF_classical);
fprintf('Sep   Step DAF_theory   = %.4f\n', result.cases{1}.DAF_theory);
if abs(r_b.DAF_classical - result.cases{1}.DAF_theory) < 0.001
    fprintf('Cross-module consistency: PASS ✓\n');
else
    fprintf('Cross-module consistency: FAIL ✗ (diff=%.6f)\n', ...
        abs(r_b.DAF_classical - result.cases{1}.DAF_theory));
end

fprintf('\n--- All models PeakRatio_FEM ---\n');
for i = 1:4
    fprintf('  %s: %.4f\n', result.cases{i}.name, result.cases{i}.DAF_ext);
end

fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22();
    pause(2);
    close(findall(0, 'Type', 'figure'));
    fprintf('GUI_OK\n');
catch ME
    fprintf('GUI_ERR: %s\n', ME.message);
end

function p = local_sep_params()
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

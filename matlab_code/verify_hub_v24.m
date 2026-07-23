addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_hub_params();
modal = solve_structural_modes(p);
jd = jiang2025_hub_sada_dataset();
Kref = jd.SADA.K_local;
fprintf('=== Hub-Beam v24 Fix ===\n');
fprintf('K_sada_ref diagonal: %s\n', mat2str(diag(Kref)',4));

% Test single point
K6 = Kref; K6(5,5) = 50;
opts = struct('k_sada_6x6', K6, 'I_hub_tensor', diag([130,72,122]), 'include_translation', false);
ps = p; ps.use_hub_coupling = true;
r = compute_hub_beam_v24(ps, modal, opts);
fprintf('valid=%d coupling=%d f1_cant=%.6f f1_hub=%.6f ratio=%.4f MAC=%.4f HubKE=%.1f%% BeamKE=%.1f%%\n',...
    r.valid, r.has_coupling, r.f1_cant, r.f1_hub, r.freq_ratio, r.MAC, r.hub_kinetic_pct, r.beam_kinetic_pct);

% Quick SADA scan
fprintf('\nSADA scan:\n');
for kv = [1, 10, 50, 100, 500, 5000, 1e5]
    Kt = Kref; Kt(5,5) = kv;
    rk = compute_hub_beam_v24(ps, modal, struct('k_sada_6x6',Kt,'I_hub_tensor',diag([130,72,122])));
    if rk.valid, fprintf('  k=%.0f: ratio=%.4f MAC=%.3f HubKE=%.1f%%\n', kv, rk.freq_ratio, rk.MAC, rk.hub_kinetic_pct);
    else, fprintf('  k=%.0f: INVALID — %s\n', kv, rk.warnings{1}); end
end

% Quick I_hub scan
fprintf('\nI_hub scan:\n');
for iv = [0.1, 1, 10, 72, 100, 1000, 1e4]
    rk = compute_hub_beam_v24(ps, modal, struct('k_sada_6x6',Kref,'I_hub_tensor',iv*eye(3)));
    if rk.valid, fprintf('  I=%.0f: ratio=%.4f MAC=%.3f HubKE=%.1f%%\n', iv, rk.freq_ratio, rk.MAC, rk.hub_kinetic_pct);
    else, fprintf('  I=%.0f: INVALID — %s\n', iv, rk.warnings{1}); end
end

fprintf('\n--- GUI ---\n');
try, ThermalResponseAnalysisSystem_v22(); pause(2); close(findall(0,'Type','figure')); fprintf('GUI_OK\n');
catch ME, fprintf('GUI_ERR: %s\n', ME.message); end

function p = local_hub_params()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end

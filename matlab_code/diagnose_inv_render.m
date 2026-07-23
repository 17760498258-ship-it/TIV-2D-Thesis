addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_tiv();
t_test = (0:0.5:500)';
q_test = compute_heat_flux_profile(t_test, p);
hf.t = t_test; hf.q = q_test;

fprintf('=== USF Render Diagnosis ===\n');
r = tiv_innovation_core('full', p, struct('heatFlux', hf));
fprintf('USF=%.4f SOF=%.4f\n', r.spectral.USF, r.spectral.SOF);
fprintf('Posterior: %.3f %.3f %.3f %.3f\n', r.modelProbability.posterior);
fprintf('Best model: %s Entropy: %.3f\n', r.modelProbability.bestModel, r.modelProbability.posteriorEntropy);
fprintf('Dominant freq: %.4f Hz\n', r.spectral.dominantFrequency);

% Check what values the bar charts would show
fprintf('\nFigure (c) SOF values: %.4f (same for all models from single run)\n', r.spectral.SOF);
fprintf('Figure (d) posterior values: [%.3f %.3f %.3f %.3f]\n', r.modelProbability.posterior);

% Verify figure (c) bar chart would render
fprintf('\nAll values non-NaN: %d\n', all(isfinite([r.spectral.USF, r.spectral.SOF, r.modelProbability.posterior])));

% Quick 4-model USF check
fprintf('\n--- Per-model USF ---\n');
models_4 = {'Step','Ramp','Sine','Exponential'};
model_map = struct('Step','step','Ramp','linear','Sine','sinusoidal','Exponential','exponential');
for i = 1:4
    pm = p; pm.heat_flux_mode = model_map.(models_4{i});
    if i==1, pm.heat_flux_rise_time = 0; end
    qt = compute_heat_flux_profile(t_test, pm);
    id2.heatFlux.t = t_test; id2.heatFlux.q = qt;
    ri = tiv_innovation_core('spectral', pm, id2);
    fprintf('  %s: USF=%.4f SOF=%.4f\n', models_4{i}, ri.spectral.USF, ri.spectral.SOF);
end
fprintf('\nDiagnosis complete.\n');

function p = local_tiv()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.5; p.t_end=500; p.is_coupled=true;
p.heat_flux_mode='step'; p.heat_flux_max=1372;
p.heat_flux_rise_time=0; p.heat_flux_start_time=10;
p.heat_flux_cyclic=false; p.cross_section_type='closed';
p.vsun=[1;0;sqrt(3)]; p.vsun=p.vsun/norm(p.vsun);
p.include_gravity=false; p.g=9.81; p.gravity_test_mode='orbit';
p.gravity_direction=[0;-1;0]; p.orbit_period=5400; p.shadow_ratio=0.35;
p.orbit_preset='manual'; p.penumbra_s=10; p.material_name='User';
end

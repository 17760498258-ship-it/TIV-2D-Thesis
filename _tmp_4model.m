addpath('src/model_2D');addpath('src/common');addpath(genpath('matlab_code'));addpath('2D_plate_improvement_results');
models={'step','ramp','sinusoidal','exponential'};names={'Step','Ramp','Sin','Exp'};
p.geometry.Lx=1.0;p.geometry.Ly=0.5;p.geometry.h=0.005;p.geometry.nx=8;p.geometry.ny=4;p.geometry.BC='cantilever';
p.material.E=8e9;p.material.rho=1800;p.material.nu=0.3;p.material.alpha=40e-6;p.material.k=0.6;p.material.c=1000;
p.material.epsilon=0.7;p.material.zeta=0.03;p.thermal.I_max=1400;p.thermal.sun_angle=60;p.thermal.T0=293;
p.solver.dt=0.05;p.solver.t_end=12;
for im=1:4
  p.thermal.heat_mode=models{im};if strcmp(models{im},'step');p.thermal.tau_r=0.01;else;p.thermal.tau_r=8;end
  R=performThermalAnalysis2D_Enhanced(p);
  fprintf('%s qs=%.0f dyn=%.0f DAF=%.3f dT=%.3f f1=%.2f R%d TIV=%d\n',names{im},R.quasiStatic.qs_corner,R.dynamic.dyn_amp,R.DAF.DAF_corner,R.temperature.dT_max,R.modal.f1,R.criterion.regimeID,R.criterion.isTIVDominated);
end
fprintf('DONE\n');

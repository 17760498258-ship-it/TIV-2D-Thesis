function report = run_v26_smoke_tests()
%RUN_V26_SMOKE_TESTS Tests not requiring the transient thermal solver.
root=fileparts(fileparts(mfilename('fullpath'))); addpath(fullfile(root,'src_v26'));
tests={@test_vector_parser,@test_modal_baseline,@test_boley_baseline, ...
    @test_gravity_semantics,@test_sensitivity_closure,@test_clt_symmetry, ...
    @test_hub_energy_closure,@test_orbit_geometry,@test_heat_flux_semantics, ...
    @test_missing_material_semantics};
names=cellfun(@func2str,tests,'UniformOutput',false);passed=false(size(tests));message=strings(size(tests));
for i=1:numel(tests)
    try,tests{i}();passed(i)=true;message(i)="PASS";
    catch ME,message(i)=string(ME.identifier)+": "+string(ME.message);end
end
report=table(names(:),passed(:),message(:),'VariableNames',{'Test','Passed','Message'});disp(report);
if any(~passed),error('TIV:v26:SmokeTests','%d smoke test(s) failed.',sum(~passed));end
end
function p=baseline()
p=struct('l',5.91,'d',0.02184,'thick',0.000235,'ne',10,'E',193e9, ...
    'rho',7010,'Mtip',5,'Jtip',200,'c',502,'k',16.6,'alpha',16.9e-6, ...
    'mu',0.01,'epsilon',0.8,'heat_flux_max',1367,'heat_flux_rise_time',13,'g',9.80665);
end
function test_vector_parser()
v=parse_numeric_vector3_v26('[1, 0, sqrt(3)]');assert(norm(v-[1;0;sqrt(3)])<1e-13);
try,parse_numeric_vector3_v26('[1,2]');error('expected failure');catch ME,assert(~strcmp(ME.message,'expected failure'));end
end
function test_modal_baseline()
m=solve_structural_modes_v26(baseline());assert(abs(m.frequencies(1)-0.0557474341)<1e-6);assert(max(m.eigen_residual)<1e-8);
end
function test_boley_baseline()
r=compute_boley_scan_v26(baseline());assert(abs(r.tau_th-25.2789438)<1e-3);assert(abs(r.B_classical-8.8544925)<1e-3);assert(all(isnan(r.table.DAF_FEM)));
end
function test_gravity_semantics()
p=baseline();m=solve_structural_modes_v26(p);r=compute_gravity_correction_v26(p,m);assert(strcmp(r.stability_status{4},'NOT_MODELED_SUPPORT_GEOMETRY_REQUIRED'));assert(strcmp(r.stability_status{5},'NOT_MODELED_SUSPENSION_PARAMETERS_REQUIRED'));assert(r.P_eff(2)>0);
end
function test_sensitivity_closure()
r=compute_boley_sensitivity_v26(baseline(),.1);ok=isfinite(r.closure);assert(max(abs(r.closure(ok)))<1e-8);
end
function test_clt_symmetry()
% Synthetic constants are confined to a numerical unit test and are never
% presented as a real material card or scientific result.
ply=struct('E1',100e9,'E2',10e9,'G12',5e9,'nu12',0.25, ...
    'alpha1',1e-6,'alpha2',20e-6,'alpha12',0, ...
    'source','SYNTHETIC_UNIT_TEST_ONLY','verified',false);
r=compute_composite_clt_v26(struct('ply',ply));
assert(r.is_sym(3));assert(~r.is_sym(6));assert(abs(r.chi_B(3))<1e-10);
assert(abs(r.kappa_x(3))+abs(r.kappa_y(3))<1e-8);
assert(~any(r.publishable));
end
function test_hub_energy_closure()
r=compute_hub_beam_sweep_v26(baseline(),struct('I_hub',500,'k_fixed',5000,'k_values',logspace(0,6,15),'I_values',logspace(-1,3,15)));ok=isfinite(r.closure_error_pct);assert(max(abs(r.closure_error_pct(ok)))<1e-8);assert(any(r.valid_k));assert(r.ratio_k(end)>0.95&&r.ratio_k(end)<1.05);
end

function test_orbit_geometry()
g=orbit_geometry_circular_beta0_v26(508);
assert(abs(g.period_s-5686.8853)<0.1);assert(abs(g.penumbra_s-8.4260)<0.05);
r=compute_orbit_comparison_v26(baseline());assert(isnan(r.orbits.audit_pen_s(5))); % DRO
end
function test_heat_flux_semantics()
p=baseline();p.heat_flux_mode='linear';p.heat_flux_start_time=2;p.heat_flux_rise_time=4;
t=0:1:10;[q,info]=compute_heat_flux_profile(t,p);assert(q(1)==0);assert(abs(q(5)-0.5*p.heat_flux_max)<1e-10);assert(~info.use_multi_radiation);
p.use_multi_radiation=true;p.orbit_preset='LEO';did=false;try,compute_heat_flux_profile(t,p);catch ME,did=strcmp(ME.identifier,'TIV:v26:MissingOpticalProperty');end;assert(did);
end
function test_missing_material_semantics()
m=material_database('CFRP',293);assert(~m.verified_for_isotropic_gui);assert(isnan(m.E));
r=compute_composite_clt_v26();assert(~any(r.valid));assert(all(isnan(r.Ex)));
end

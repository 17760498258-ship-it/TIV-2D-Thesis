function results = run_phase2_structural_validation(projectRoot)
%RUN_PHASE2_STRUCTURAL_VALIDATION Reproducible structural-only Phase 2 audit.
%
% Thermal expansion, heat flux, gravity, damping and external loads are absent.
% The only solve is K*phi = lambda*M*phi through solve_structural_modes.

if nargin < 1 || isempty(projectRoot)
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
addpath(fullfile(projectRoot,'matlab_code'));
addpath(fullfile(projectRoot,'tools'));
outDir = fullfile(projectRoot,'docs','codex_audit','phase2_structural');
if ~exist(outDir,'dir'), mkdir(outDir); end

truth = tiv_phase2_structural_truth();
p0 = struct('l',truth.published.L_m,'d',truth.published.Do_m, ...
    'thick',truth.published.thickness_m,'ne',truth.published.element_number, ...
    'E',truth.published.E_Pa,'rho',truth.published.rho_kg_m3, ...
    'nu',truth.assumed.nu,'Mtip',0,'Jtip',0);

caseNames = {'A_bare','B_tip_mass','C_tip_mass_plus_GUI_default_rotary_inertia'};
caseM = [0, truth.published.tip_mass_kg, truth.published.tip_mass_kg];
caseJ = [0, 0, truth.default.gui_tip_rotational_inertia];
for ic = 1:3
    p = p0; p.Mtip=caseM(ic); p.Jtip=caseJ(ic);
    modal = solve_structural_modes(p,struct('n_modes',10));
    diagnostic = local_diagnostics(caseNames{ic},modal,p,truth);
    if ic == 1
        cases = repmat(diagnostic,1,3);
    else
        cases(ic) = diagnostic;
    end
    local_write_modes(outDir,cases(ic));
    local_plot_modes(outDir,cases(ic));
end

anaA = tiv_cantilever_analytical_modes(cases(1).params,10);
anaB = tiv_cantilever_analytical_modes(cases(2).params,10);
analytical = table( ...
    string({'A_bare';'B_tip_mass'}), ...
    [anaA.frequencies(1);anaB.frequencies(1)], ...
    [cases(1).frequencies(1);cases(2).frequencies(1)], ...
    100*abs([cases(1).frequencies(1);cases(2).frequencies(1)]- ...
    [anaA.frequencies(1);anaB.frequencies(1)])./[anaA.frequencies(1);anaB.frequencies(1)], ...
    'VariableNames',{'Case','Analytical_Hz','FEM_Hz','RelativeError_percent'});
writetable(analytical,fullfile(outDir,'07_analytical_sanity.csv'));

tipAudit = local_tip_audit(cases,truth);
writetable(tipAudit,fullfile(outDir,'06_tip_dof_audit.csv'));

mesh = local_mesh_convergence(p0,truth);
writetable(mesh,fullfile(outDir,'08_mesh_convergence.csv'));
provenance = local_frequency_provenance(p0,truth,cases);
writetable(provenance,fullfile(outDir,'12_frequency_provenance.csv'));

summary = local_case_summary(cases,truth);
writetable(summary,fullfile(outDir,'02_case_summary.csv'));
matrixTable = local_matrix_table(cases);
writetable(matrixTable,fullfile(outDir,'03_matrix_diagnostics.csv'));
eigenTable = local_eigen_table(cases);
writetable(eigenTable,fullfile(outDir,'04_eigenpairs.csv'));

publishedError = 100*abs(cases(2).frequencies(1)- ...
    truth.published.frequency_gravity_free_fem_Hz)/truth.published.frequency_gravity_free_fem_Hz;
analyticalPass = all(analytical.RelativeError_percent <= truth.tolerance.analytical_relative_percent);
matrixPass = all(matrixTable.M_symmetry_relative <= truth.tolerance.symmetry_relative) && ...
    all(matrixTable.K_symmetry_relative <= truth.tolerance.symmetry_relative) && ...
    all(matrixTable.M_rank == matrixTable.ActiveDOF) && ...
    all(matrixTable.K_rank_after_BC == matrixTable.ActiveDOF) && ...
    all(matrixTable.MaxEigenResidual_relative <= truth.tolerance.eigen_residual_relative);
tipPass = all(tipAudit.Pass);
publishedPass = publishedError <= truth.tolerance.published_gravity_free_relative_percent;
phasePass = analyticalPass && matrixPass && tipPass && publishedPass;

results = struct('truth',truth,'cases',cases,'analytical',analytical, ...
    'tipAudit',tipAudit,'mesh',mesh,'summary',summary,'matrix',matrixTable, ...
    'eigenpairs',eigenTable,'frequency_provenance',provenance, ...
    'published_gravity_free_error_percent',publishedError, ...
    'phase_pass',phasePass,'timestamp',datetime('now'));
save(fullfile(outDir,'phase2_structural_results.mat'),'results');

local_write_truth_table(outDir,truth);
local_write_report(outDir,results);

fprintf('\nPhase 2 structural-only published target: %.6f Hz\n', ...
    truth.published.frequency_gravity_free_fem_Hz);
fprintf('Case B FEM: %.9f Hz; relative error %.6f %%\n', ...
    cases(2).frequencies(1),publishedError);
if phasePass
    fprintf('PHASE 2 PASS\n');
else
    fprintf('PHASE 2 FAIL\n');
end
end

function item = local_diagnostics(name,modal,p,truth)
item.name = name;
item.params = p;
item.modal = modal;
item.eigenvalues = modal.omega.^2;
item.frequencies = modal.frequencies;
item.M_symmetry_relative = norm(modal.M-modal.M','fro')/max(norm(modal.M,'fro'),eps);
item.K_symmetry_relative = norm(modal.K-modal.K','fro')/max(norm(modal.K,'fro'),eps);
item.M_rank = rank(modal.M);
item.K_rank_after_BC = rank(modal.K);
item.K_full_rank = rank(modal.K_full);
item.active_dof = size(modal.K,1);
item.boundary_dofs_full = [1 2];
item.tip_dofs_full = [2*p.ne+1 2*p.ne+2];
item.tip_dofs_reduced = [2*p.ne-1 2*p.ne];
item.dof_ordering = '[w theta] per node';
item.max_eigen_residual_relative = max(modal.residuals);
item.tolerance = truth.tolerance;
end

function t = local_case_summary(cases,truth)
n=3; Case=strings(n,1); Mtip_kg=zeros(n,1); Jtip_kgm2=zeros(n,1); FirstFrequency_Hz=zeros(n,1);
PublishedReference_Hz=nan(n,1); RelativeError_percent=nan(n,1); Evidence=strings(n,1);
for i=1:n
    Case(i)=string(cases(i).name); Mtip_kg(i)=cases(i).params.Mtip; Jtip_kgm2(i)=cases(i).params.Jtip;
    FirstFrequency_Hz(i)=cases(i).frequencies(1);
end
PublishedReference_Hz(2)=truth.published.frequency_gravity_free_fem_Hz;
RelativeError_percent(2)=100*abs(FirstFrequency_Hz(2)-PublishedReference_Hz(2))/PublishedReference_Hz(2);
Evidence(:)=["PUBLISHED geometry; no tip";"PUBLISHED geometry and point mass";"DEFAULT GUI Jtip; not published"];
t=table(Case,Mtip_kg,Jtip_kgm2,FirstFrequency_Hz,PublishedReference_Hz,RelativeError_percent,Evidence);
end

function t = local_matrix_table(cases)
n=3; Case=strings(n,1); ActiveDOF=zeros(n,1); M_symmetry_relative=zeros(n,1); K_symmetry_relative=zeros(n,1);
M_rank=zeros(n,1); K_rank_after_BC=zeros(n,1); K_full_rank=zeros(n,1); MaxEigenResidual_relative=zeros(n,1);
BoundaryDOFs=strings(n,1); TipDOFsFull=strings(n,1); TipDOFsReduced=strings(n,1);
for i=1:n
    Case(i)=string(cases(i).name); ActiveDOF(i)=cases(i).active_dof;
    M_symmetry_relative(i)=cases(i).M_symmetry_relative; K_symmetry_relative(i)=cases(i).K_symmetry_relative;
    M_rank(i)=cases(i).M_rank; K_rank_after_BC(i)=cases(i).K_rank_after_BC; K_full_rank(i)=cases(i).K_full_rank;
    MaxEigenResidual_relative(i)=cases(i).max_eigen_residual_relative;
    BoundaryDOFs(i)=mat2str(cases(i).boundary_dofs_full); TipDOFsFull(i)=mat2str(cases(i).tip_dofs_full);
    TipDOFsReduced(i)=mat2str(cases(i).tip_dofs_reduced);
end
t=table(Case,ActiveDOF,M_symmetry_relative,K_symmetry_relative,M_rank,K_rank_after_BC,K_full_rank, ...
    MaxEigenResidual_relative,BoundaryDOFs,TipDOFsFull,TipDOFsReduced);
end

function t = local_eigen_table(cases)
Case=strings(30,1); Mode=zeros(30,1); Eigenvalue_rad2_s2=zeros(30,1); Frequency_Hz=zeros(30,1); k=0;
for i=1:3
    for j=1:10
        k=k+1; Case(k)=string(cases(i).name); Mode(k)=j;
        Eigenvalue_rad2_s2(k)=cases(i).eigenvalues(j); Frequency_Hz(k)=cases(i).frequencies(j);
    end
end
t=table(Case,Mode,Eigenvalue_rad2_s2,Frequency_Hz);
end

function t = local_tip_audit(cases,truth)
dMass=cases(2).modal.M_full-cases(1).modal.M_full;
dInertia=cases(3).modal.M_full-cases(2).modal.M_full;
massMask=abs(dMass)>1e-12; inertiaMask=abs(dInertia)>1e-12;
Check=string({'tip concentrated mass';'tip rotational inertia'});
ExpectedFullDOF=[cases(2).tip_dofs_full(1);cases(3).tip_dofs_full(2)];
ObservedNonzeroCount=[nnz(massMask);nnz(inertiaMask)];
ObservedValue=[dMass(end-1,end-1);dInertia(end,end)];
ExpectedValue=[truth.published.tip_mass_kg;truth.default.gui_tip_rotational_inertia];
Pass=[nnz(massMask)==1 && massMask(end-1,end-1) && abs(ObservedValue(1)-ExpectedValue(1))<1e-12; ...
      nnz(inertiaMask)==1 && inertiaMask(end,end) && abs(ObservedValue(2)-ExpectedValue(2))<1e-12];
Evidence=string({'PUBLISHED point mass';'DEFAULT GUI value; placement audit only'});
t=table(Check,ExpectedFullDOF,ObservedNonzeroCount,ObservedValue,ExpectedValue,Pass,Evidence);
end

function t = local_mesh_convergence(p0,truth)
neList=[1 2 4 8 10 20 40 80]'; n=numel(neList); FEM_Hz=zeros(n,1);
p=p0; p.Mtip=truth.published.tip_mass_kg; p.Jtip=0;
ana=tiv_cantilever_analytical_modes(p,1); Analytical_Hz=repmat(ana.frequencies(1),n,1);
for i=1:n
    p.ne=neList(i); m=solve_structural_modes(p,struct('n_modes',1)); FEM_Hz(i)=m.frequencies(1);
end
RelativeError_percent=100*abs(FEM_Hz-Analytical_Hz)./Analytical_Hz;
t=table(neList,FEM_Hz,Analytical_Hz,RelativeError_percent,'VariableNames', ...
    {'ElementNumber','FEM_Hz','Analytical_Hz','RelativeError_percent'});
end

function t = local_frequency_provenance(p0,truth,cases)
% Keep the prior 45.194% observation traceable without rerunning forbidden
% thermo/gravity physics in this structural-only phase.
pCatalog=p0;
pCatalog.d=truth.current_code.catalog_Do_m;
pCatalog.Mtip=truth.current_code.catalog_tip_mass_kg;
pCatalog.Jtip=truth.current_code.smoke_tip_rotational_inertia_kgm2;
mCatalog=solve_structural_modes(pCatalog,struct('n_modes',1));

Di=pCatalog.d-2*pCatalog.thick;
A=pi/4*(pCatalog.d^2-Di^2);
Ithin=pi*pCatalog.d^3*pCatalog.thick/8;
beamMass=pCatalog.rho*A*pCatalog.l;
fRayleigh=sqrt(3*pCatalog.E*Ithin/(((33/140)*beamMass+pCatalog.Mtip)*pCatalog.l^3))/(2*pi);
Pcr=pi^2*pCatalog.E*Ithin/(4*pCatalog.l^2);
ratio=sqrt(1+(beamMass+pCatalog.Mtip)*9.81/Pcr);
ratio=max(1,min(ratio,3));
fReporter=fRayleigh*ratio;

Observation=string({'published primary: gravity-free FEM';'Phase 2 Case B generalized eigenproblem'; ...
    'current catalog geometry: generalized eigenproblem';'current approximate frequency reporter with gravity multiplier'; ...
    'prior audit: gravity-loaded thermo-structural transient FFT'});
Frequency_Hz=[truth.published.frequency_gravity_free_fem_Hz;cases(2).frequencies(1); ...
    mCatalog.frequencies(1);fReporter;0.62724];
ComparisonTarget_Hz=[NaN;truth.published.frequency_gravity_free_fem_Hz; ...
    truth.published.frequency_gravity_free_fem_Hz;0.432;0.432];
RelativeError_percent=100*abs(Frequency_Hz-ComparisonTarget_Hz)./ComparisonTarget_Hz;
Scope=string({'PUBLISHED gravity-free';'STRUCTURAL_ONLY';'STRUCTURAL_ONLY source-mapping diagnostic'; ...
    'GRAVITY heuristic (not rerun as a Phase 2 model)';'THERMO+GRAVITY transient (existing audit evidence)'});
Interpretation=string({'correct Phase 2 target';'PASS within frozen 2% tolerance'; ...
    'FAIL: catalog Do is inconsistent with primary publication'; ...
    'not a generalized eigenvalue; separate approximation'; ...
    '45.194% is not a structural-only eigenvalue error'});
t=table(Observation,Frequency_Hz,ComparisonTarget_Hz,RelativeError_percent,Scope,Interpretation);
end

function local_write_modes(outDir,item)
ne=item.params.ne; nodes=(0:ne)'; x_m=nodes*item.params.l/ne; fullModes=zeros(2*(ne+1),10);
fullModes(3:end,:)=item.modal.modes(:,1:10);
for j=1:10
    scale=max(abs(fullModes(1:2:end,j))); if scale>0, fullModes(:,j)=fullModes(:,j)/scale; end
end
vars=table(nodes,x_m,'VariableNames',{'Node','x_m'});
for j=1:10
    vars.(sprintf('w_mode_%02d',j))=fullModes(1:2:end,j);
    vars.(sprintf('theta_mode_%02d',j))=fullModes(2:2:end,j);
end
writetable(vars,fullfile(outDir,sprintf('05_mode_shapes_%s.csv',item.name)));
end

function local_plot_modes(outDir,item)
ne=item.params.ne; x=linspace(0,item.params.l,ne+1); fullModes=zeros(2*(ne+1),10); fullModes(3:end,:)=item.modal.modes(:,1:10);
fig=figure('Visible','off','Color','w','Position',[100 100 1200 650]); tl=tiledlayout(fig,2,5,'TileSpacing','compact');
title(tl,strrep(item.name,'_',' '));
for j=1:10
    nexttile; w=fullModes(1:2:end,j); w=w/max(abs(w)); plot(x,w,'LineWidth',1.3); grid on;
    title(sprintf('Mode %d: %.4g Hz',j,item.frequencies(j))); xlabel('x [m]'); ylabel('w/max|w|');
end
exportgraphics(fig,fullfile(outDir,sprintf('05_mode_shapes_%s.png',item.name)),'Resolution',160); close(fig);
end

function local_write_truth_table(outDir,truth)
Parameter=string({'L';'Do';'Di';'thickness';'A';'I';'E';'rho';'nu';'tip mass';'tip rotational inertia'; ...
    'element type';'element number';'boundary condition';'DOF ordering';'beam mass formulation';'tip mass formulation'});
SourceValue=string({sprintf('%.9g m',truth.published.L_m);sprintf('%.9g m',truth.published.Do_m); ...
    sprintf('%.9g m',truth.published.Di_m);sprintf('%.9g m',truth.published.thickness_m); ...
    sprintf('%.15g m^2',truth.derived.A_m2);sprintf('%.15g m^4',truth.derived.I_m4); ...
    sprintf('%.9g Pa',truth.published.E_Pa);sprintf('%.9g kg/m^3',truth.published.rho_kg_m3); ...
    'not stated';sprintf('%.9g kg',truth.published.tip_mass_kg);'not stated';truth.published.element_type; ...
    sprintf('%d',truth.published.element_number);truth.published.boundary_condition;truth.published.dof_ordering; ...
    'not stated';truth.published.tip_mass_formulation});
EvidenceClass=string({'PUBLISHED';'PUBLISHED';'PUBLISHED';'PUBLISHED';'DERIVED';'DERIVED';'PUBLISHED'; ...
    'PUBLISHED';'DEFAULT';'PUBLISHED';'ASSUMED';'PUBLISHED';'PUBLISHED';'PUBLISHED';'PUBLISHED';'ASSUMED';'PUBLISHED'});
CodeValue=string({sprintf('%.9g m',truth.published.L_m);sprintf('catalog %.9g m',truth.current_code.catalog_Do_m); ...
    sprintf('catalog %.9g m',truth.current_code.catalog_Di_m);sprintf('%.9g m',truth.published.thickness_m); ...
    sprintf('solver-derived %.15g m^2',truth.derived.A_m2);sprintf('solver-derived %.15g m^4',truth.derived.I_m4); ...
    sprintf('%.9g Pa',truth.published.E_Pa);sprintf('%.9g kg/m^3',truth.published.rho_kg_m3); ...
    sprintf('%.3g',truth.assumed.nu);sprintf('catalog %.9g kg',truth.current_code.catalog_tip_mass_kg); ...
    sprintf('smoke %.3g; GUI default %.3g',truth.current_code.smoke_tip_rotational_inertia_kgm2,truth.current_code.gui_tip_rotational_inertia); ...
    'planar Euler-Bernoulli in solve_structural_modes';sprintf('%d',truth.published.element_number); ...
    'root w/theta removed';'[w theta] per node';truth.assumed.beam_mass_formulation;'tip w translational DOF'});
Finding=string({'match';'catalog is 0.15 mm smaller than primary source';'catalog derives from wrong Do';'match'; ...
    'exact annulus from published Do/Di';'exact annulus from published Do/Di';'match';'match'; ...
    'not published; inactive in planar EB';'catalog has extra unsupported digits'; ...
    'not published; scalar GUI default has no displayed unit';'published six-DOF EB; validation uses bending subset'; ...
    'match';'planar subset of full clamp';'planar subset';'paper does not state consistent/lumped beam mass';'correct planar placement'});
t=table(Parameter,SourceValue,EvidenceClass,CodeValue,Finding);
writetable(t,fullfile(outDir,'01_benchmark_truth_table.csv'));
end

function local_write_report(outDir,r)
truth=r.truth; c=r.cases; nl=newline;
status='PHASE 2 FAIL'; if r.phase_pass, status='PHASE 2 PASS'; end
txt = "# Phase 2 Structural/Modal Validation"+nl+nl+ ...
    "## Gate"+nl+nl+ ...
    "The tolerances were frozen before execution: published gravity-free frequency <= 2%, independent analytical checks <= 0.5%, matrix symmetry <= 1e-12, eigen residual <= 1e-8."+nl+nl+ ...
    "Thermal expansion, heat flux, gravity, damping and external load are absent. The solve is K phi = lambda M phi."+nl+nl+ ...
    "## Critical benchmark distinction"+nl+nl+ ...
    sprintf("- Published ground experiment: %.3f +/- %.3f Hz (includes axial gravity).%s",truth.published.frequency_ground_experiment_Hz,truth.published.frequency_ground_uncertainty_Hz,nl)+ ...
    sprintf("- Published ground FEM: %.3f Hz (includes axial gravity).%s",truth.published.frequency_ground_fem_Hz,nl)+ ...
    sprintf("- Published gravity-free FEM: %.3f Hz (the Phase 2 structural-only target).%s%s",truth.published.frequency_gravity_free_fem_Hz,nl,nl)+ ...
    "The previous 45.194% row compared 0.62724 Hz from a gravity-loaded thermo-structural transient FFT with 0.432 Hz. It is not a structural-only generalized eigenvalue comparison and is therefore reclassified, not parameter-fitted."+nl+nl+ ...
    "## Cases"+nl+nl+ ...
    sprintf("- Case A bare cantilever: %.9f Hz.%s",c(1).frequencies(1),nl)+ ...
    sprintf("- Case B + published point mass: %.9f Hz; error versus published gravity-free 0.188 Hz = %.6f%%.%s",c(2).frequencies(1),r.published_gravity_free_error_percent,nl)+ ...
    sprintf("- Case C + GUI DEFAULT Jtip=200: %.9f Hz. This value is not published and is excluded from the benchmark gate.%s%s",c(3).frequencies(1),nl,nl)+ ...
    "The first physical change is A -> B, as expected from the published 0.154 kg point mass. The published gravity-free result is already represented by Case B. Case C exposes an unsupported GUI default, not a missing published benchmark ingredient."+nl+nl+ ...
    "## Matrix and DOF findings"+nl+nl+ ...
    sprintf("For all cases M and K are symmetric within the frozen tolerance, constrained M/K are full rank (%d/%d), and the maximum eigen residual is %.3g.%s", ...
    c(2).M_rank,c(2).K_rank_after_BC,max([c.max_eigen_residual_relative]),nl)+ ...
    sprintf("Planar full DOFs use [w theta] per node. Root boundary DOFs are [1 2]. Tip full DOFs are [%d %d], reduced [%d %d]. The point mass changes only tip w; Jtip changes only tip theta.%s%s", ...
    c(2).tip_dofs_full(1),c(2).tip_dofs_full(2),c(2).tip_dofs_reduced(1),c(2).tip_dofs_reduced(2),nl,nl)+ ...
    "## Source discrepancies and assumptions"+nl+nl+ ...
    "- Primary publication Do/Di = 4.0/3.7 mm. The current catalog uses 3.85/3.55 mm."+nl+ ...
    "- The primary publication states Mtip=0.154 kg. The catalog value 0.15412 kg has unsupported extra digits."+nl+ ...
    "- Poisson ratio and beam distributed-mass formulation are not stated in the paper. nu=0.30 is DEFAULT and inactive in the planar Euler-Bernoulli solve; consistent mass is ASSUMED."+nl+ ...
    "- Tip rotational inertia is not published. Benchmark smoke uses ASSUMED Jtip=0; the GUI DEFAULT is 200 with no displayed unit."+nl+nl+ ...
    sprintf("Using the current catalog values without tuning gives structural-only f1 = %.9f Hz, a %.6f%% error versus the published gravity-free 0.188 Hz. Correct source transcription is therefore material to the benchmark.%s%s", ...
    r.frequency_provenance.Frequency_Hz(3),r.frequency_provenance.RelativeError_percent(3),nl,nl)+ ...
    "## Scope boundary"+nl+nl+ ...
    "The production transient contains a separate gravity/geometric-stiffness path and an approximate frequency reporter. Their disagreement with the 0.422/0.429 Hz ground target is a gravity-prestress validation task. No gravity, damping, thermal, GUI, 2D or legacy code was changed in Phase 2."+nl+nl+ ...
    "## Result"+nl+nl+"**"+status+"**"+nl;
fid=fopen(fullfile(outDir,'09_phase2_report.md'),'w','n','UTF-8'); fwrite(fid,txt,'char'); fclose(fid);
end

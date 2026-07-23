function audit=tiv_startup_v26(projectRoot)
%TIV_STARTUP_V26 Configure the merged v26 project and audit dependencies.
% The package is intended to be copied into the original project root so
% that the existing transient solver remains available beside src_v26.
if nargin<1||isempty(projectRoot),projectRoot=fileparts(mfilename('fullpath'));end
projectRoot=char(projectRoot);
if ~isfolder(projectRoot),error('TIV:v26:Root','Project root not found: %s',projectRoot);end
restoredefaultpath;rehash toolboxcache;
addpath(projectRoot);
origSrc=fullfile(projectRoot,'src');if isfolder(origSrc),addpath(genpath(origSrc));end
patchRoot=fullfile(projectRoot,'src_v26');
if ~isfolder(patchRoot),error('TIV:v26:Patch','src_v26 folder is missing under %s.',projectRoot);end
addpath(patchRoot,'-begin');
testRoot=fullfile(projectRoot,'tests_v26');if isfolder(testRoot),addpath(testRoot,'-begin');end

core={'ThermalResponseAnalysisSystem_v26_reviewed','parse_numeric_vector3_v26', ...
    'solve_structural_modes_v26','evaluate_boley','compute_boley_scan_v26', ...
    'compute_material_analysis_v26','compute_orbit_comparison_v26', ...
    'compute_gravity_correction_v26','compute_separation_comparison_v26', ...
    'compute_boley_sensitivity_v26','compute_performance_benchmark_v26', ...
    'compute_growth_event_v26','compute_multi_radiation_v26', ...
    'compute_composite_clt_v26','compute_hub_beam_sweep_v26', ...
    'compute_heat_flux_profile','orbit_geometry_circular_beta0_v26'};
transientCandidates={'performThermalAnalysis_Enhanced_v25','performThermalAnalysis_Enhanced'};
corePath=cellfun(@which,core,'UniformOutput',false);coreOK=~cellfun('isempty',corePath);
transPath=cellfun(@which,transientCandidates,'UniformOutput',false);
audit=struct('project_root',projectRoot,'core',{core},'core_path',{corePath}, ...
    'core_ok',coreOK,'transient_candidates',{transientCandidates}, ...
    'transient_path',{transPath},'timestamp',datetime('now'));

fprintf('\nTIV v26 dependency audit\nProject root: %s\n',projectRoot);
for i=1:numel(core),fprintf('  [%s] %s -> %s\n',local_tf(coreOK(i)),core{i},local_na(corePath{i}));end
fprintf('Transient solver: %s\n',local_first(transPath));
if any(~coreOK),error('TIV:v26:CoreAudit','One or more v26 core files are missing.');end
if all(cellfun('isempty',transPath))
    warning('TIV:v26:TransientMissing', ...
        ['Transient-dependent modules cannot run until the original ', ...
         'performThermalAnalysis_Enhanced(_v25).m is present in the merged project.']);
end
end
function s=local_tf(x),if x,s='OK';else,s='MISSING';end,end
function s=local_na(x),if isempty(x),s='not found';else,s=x;end,end
function s=local_first(c),idx=find(~cellfun('isempty',c),1);if isempty(idx),s='not found';else,s=c{idx};end,end

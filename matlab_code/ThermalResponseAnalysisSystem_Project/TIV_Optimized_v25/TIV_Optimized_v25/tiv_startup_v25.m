function report=tiv_startup_v25_1(project_root)
%TIV_STARTUP_V25_1 Configure deterministic paths and audit dependencies for v25.1.
if nargin<1||isempty(project_root),project_root=fileparts(mfilename('fullpath'));end
src=fullfile(project_root,'src');
if exist(src,'dir'),addpath(genpath(src));end
addpath(project_root,'-begin');
fprintf('[TIV v25.1] Paths configured: %s\n', project_root);
required={'performThermalAnalysis_Enhanced_v25','solve_structural_modes_v25','evaluate_boley_v25',...
 'compute_boley_scan_v25','compute_material_analysis_v25','compute_orbit_comparison_v25',...
 'compute_gravity_correction_v25','compute_separation_comparison_v25','compute_boley_sensitivity_v25',...
 'compute_growth_event_analysis_v25','compute_linear_stability_v25','compute_multi_radiation_v25','compute_composite_clt_v25','compute_hub_beam_v25'};
missing={};resolved=cell(size(required));
for i=1:numel(required),resolved{i}=which(required{i});if isempty(resolved{i}),missing{end+1}=required{i};end,end %#ok<AGROW>
report=struct('project_root',project_root,'required',{required},'resolved',{resolved},'missing',{missing},'valid',isempty(missing));
if ~isempty(missing),error('TIV:Startup:MissingDependency','Missing v25 dependencies:\n%s',strjoin(missing,'\n'));end
fprintf('[TIV v25] Dependency audit passed: %d core functions.\n',numel(required));
end

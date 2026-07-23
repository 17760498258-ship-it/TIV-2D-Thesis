function S=run_v25_analysis_suite(options)
%RUN_V25_ANALYSIS_SUITE Reproducible v25 module execution and SCI export.
% options.params            optional complete parameter struct
% options.run_transient     default false
% options.run_growth_sweeps default false
% options.output_dir        default <project>/results_v25/matlab_run
if nargin<1,options=struct();end
root=fileparts(mfilename('fullpath'));tiv_startup_v25(root);
p=tiv_default_params_v25();if isfield(options,'params'),p=options.params;end
runTransient=false;if isfield(options,'run_transient'),runTransient=logical(options.run_transient);end
runSweeps=false;if isfield(options,'run_growth_sweeps'),runSweeps=logical(options.run_growth_sweeps);end
out=fullfile(root,'results_v25','matlab_run');if isfield(options,'output_dir'),out=options.output_dir;end
if ~exist(out,'dir'),mkdir(out);end

S=struct();S.version='v25';S.params=p;S.startup=tiv_startup_v25(root);S.modal=solve_structural_modes_v25(p);
S.boley=compute_boley_scan_v25(p);plot_boley_sci_v25(S.boley,fullfile(out,'boley'));
S.material=compute_material_analysis_v25(p,struct('mode','PROPERTY_AUDIT','T_ref',293));plot_material_sci_v25(S.material,fullfile(out,'material'));
S.orbit=compute_orbit_comparison_v25(p);plot_orbit_sci_v25(S.orbit,fullfile(out,'orbit'));
S.gravity=compute_gravity_correction_v25(p,S.modal);plot_gravity_sci_v25(S.gravity,fullfile(out,'gravity'));
S.sensitivity=compute_boley_sensitivity_v25(p,0.30);plot_sensitivity_sci_v25(S.sensitivity,fullfile(out,'sensitivity'));
S.radiation=compute_multi_radiation_v25(p);plot_radiation_sci_v25(S.radiation,fullfile(out,'radiation'));
S.composite=compute_composite_clt_v25();plot_composite_sci_v25(S.composite,fullfile(out,'composite'));
ph=p;ph.use_hub_coupling=true;plot_hub_beam_sci_v25(ph,S.modal,fullfile(out,'hub_beam'));S.hub_baseline=compute_hub_beam_v25(ph,S.modal);

if runTransient
    S.separation=compute_separation_comparison_v25(p);plot_separation_sci_v25(S.separation,fullfile(out,'separation'));
    go=struct('run_sweeps',runSweeps,'run_stability',true,'run_numerics',false,'A_crit',NaN,'threshold_source','undefined');
    S.growth=compute_growth_event_analysis_v25(p,S.modal,go);plot_growth_event_sci_v25(S.growth,fullfile(out,'growth_event'));
else
    S.separation=struct('status','NOT_RUN','reason','options.run_transient=false');
    S.growth=struct('status','NOT_RUN','reason','options.run_transient=false');
end
S.completed_at=datestr(now,30);S.output_dir=out;
save(fullfile(out,'analysis_suite_v25.mat'),'S','-v7.3');
fid=fopen(fullfile(out,'RUN_STATUS.txt'),'w');fprintf(fid,'TIV v25 analysis suite completed at %s\nTransient modules run: %d\nGrowth sweeps run: %d\n',S.completed_at,runTransient,runSweeps);fclose(fid);
fprintf('[TIV v25] Analysis suite completed. Output: %s\n',out);
end

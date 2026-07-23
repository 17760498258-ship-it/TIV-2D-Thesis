function out=run_v25(mode)
%RUN_V25 Main entry point: 'gui', 'static-tests', 'all-tests', 'suite'.
if nargin<1,mode='gui';end
root=fileparts(mfilename('fullpath'));tiv_startup_v25(root);
switch lower(mode)
    case 'gui'
        ThermalResponseAnalysisSystem_v25; out=[];
    case 'static-tests'
        addpath(fullfile(root,'tests_v25'));out=run_static_core_tests_v25();
    case 'all-tests'
        addpath(fullfile(root,'tests_v25'));out=run_all_tests_v25();
    case 'suite'
        out=run_v25_analysis_suite(struct('run_transient',false));
    case 'suite-transient'
        out=run_v25_analysis_suite(struct('run_transient',true,'run_growth_sweeps',false));
    otherwise
        error('TIV:Run:UnknownMode','Unknown mode: %s',mode);
end
end

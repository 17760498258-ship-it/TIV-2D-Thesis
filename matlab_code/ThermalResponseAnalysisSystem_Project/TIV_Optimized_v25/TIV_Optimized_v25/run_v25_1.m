function out = run_v25_1(mode)
%RUN_V25_1 Main entry point for v25.1: 'gui', 'static-tests', 'all-tests', 'suite'.
%
% Usage:
%   run_v25_1('gui')              - Launch GUI
%   run_v25_1('static-tests')     - Run static core tests
%   run_v25_1('all-tests')        - Run all tests
%   run_v25_1('suite')            - Run analysis suite (no transient)
%   run_v25_1('suite-transient')  - Run analysis suite with transient

if nargin < 1, mode = 'gui'; end

root = fileparts(mfilename('fullpath'));
tiv_startup_v25_1(root);

switch lower(mode)
    case 'gui'
        ThermalResponseAnalysisSystem_v25_1;
        out = [];

    case 'static-tests'
        addpath(fullfile(root, 'tests_v25'));
        out = run_static_core_tests_v25();

    case 'all-tests'
        addpath(fullfile(root, 'tests_v25'));
        out = run_all_tests_v25();

    case 'suite'
        out = run_v25_analysis_suite(struct('run_transient', false));

    case 'suite-transient'
        out = run_v25_analysis_suite(struct('run_transient', true, 'run_growth_sweeps', false));

    otherwise
        error('TIV:Run:UnknownMode', 'Unknown mode: %s', mode);
end
end

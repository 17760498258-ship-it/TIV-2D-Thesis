function out=run_v26(action)
%RUN_V26 Deterministic v26 entry point.
if nargin<1,action='gui';end
action=lower(string(action));
switch action
    case "startup"
        out=tiv_startup_v26();
    case {"tests","static-tests","smoke-tests"}
        tiv_startup_v26();out=run_v26_smoke_tests();
    case {"code-analyzer","checkcode"}
        tiv_startup_v26();out=run_code_analyzer_v26();
    case "gui"
        tiv_startup_v26();ThermalResponseAnalysisSystem_v26_reviewed();out=[];
    otherwise
        error('TIV:v26:Action','Unknown action: %s',action);
end
end

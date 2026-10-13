function summary = run_full_validation(projectRoot, outputRoot)
%RUN_FULL_VALIDATION Non-destructive audit validation for the TIV repository.
%   Writes only below OUTPUTROOT. It never recursively adds the repository
%   root because that would activate backup/legacy version forests.

arguments
    projectRoot (1,:) char
    outputRoot (1,:) char
end

projectRoot = char(java.io.File(projectRoot).getCanonicalPath());
if ~isfolder(projectRoot), error('TIV:Audit:MissingRoot','Missing project root: %s',projectRoot); end
if ~isfolder(outputRoot), mkdir(outputRoot); end
outputRoot = char(java.io.File(outputRoot).getCanonicalPath());

originalPath = path;
originalDir = pwd;
oldVisible = get(groot,'defaultFigureVisible');
cleanup = onCleanup(@()restore_environment(originalPath,originalDir,oldVisible)); %#ok<NASGU>
set(groot,'defaultFigureVisible','off');

diaryFile = fullfile(outputRoot,'matlab_validation_diary.txt');
if exist(diaryFile,'file'), delete(diaryFile); end
diary(diaryFile);
diaryCleanup = onCleanup(@()diary('off')); %#ok<NASGU>

fprintf('TIV full validation audit\n');
fprintf('UTC: %s\n',char(datetime('now','TimeZone','UTC','Format','yyyy-MM-dd''T''HH:mm:ssXXX')));
fprintf('MATLAB: %s\n',version);
fprintf('Project: %s\n',projectRoot);
fprintf('Output: %s\n\n',outputRoot);

summary = struct();
summary.generated_utc = char(datetime('now','TimeZone','UTC','Format','yyyy-MM-dd''T''HH:mm:ssXXX'));
summary.matlab_version = version;
summary.project_root = projectRoot;
summary.output_root = outputRoot;

%% Runtime path resolution under explicit 1D and 2D profiles.
pathRows = struct('Profile',{},'Function',{},'ResolvedFile',{},'AllFiles',{},'Count',{},'Status',{});

restoredefaultpath;
oneD = fullfile(projectRoot,'matlab_code');
addpath(oneD,'-begin');
if exist('initialize_project_paths','file') == 2
    initialize_project_paths('project_root',projectRoot,'add_to_path',true,'include_tests',true);
end
oneDNames = {'ThermalResponseAnalysisSystem_v22_optimized','ThermalResponseAnalysisSystem_v22_validation', ...
    'performThermalAnalysis_Enhanced','compute_heat_flux_profile','compute_heat_flux_profile_v25', ...
    'build_rayleigh_damping','solve_prestressed_modal','compute_theoretical_f1','material_database', ...
    'orbit_presets','TIV_CoreModel'};
pathRows = [pathRows resolve_names('1D_FILTERED',oneDNames)]; %#ok<AGROW>

restoredefaultpath;
twoD = fullfile(projectRoot,'TIV_Project');
twoDSrc = fullfile(twoD,'src');
addpath(fullfile(twoD,'apps'),'-begin');
addpath(fullfile(twoD,'tests'),'-end');
addpath(genpath(twoDSrc),'-begin');
twoDNames = {'TIV_2D_GUI','run_tiv_2d_case','performThermalAnalysis2D_Enhanced', ...
    'compute_heat_flux_profile','heat_flux_value','assemble_thermal_2d','solve_transient_heat_2d', ...
    'assemble_plate_system','solve_plate_modes','solve_plate_transient', ...
    'consistent_thermal_load_element','compute_2d_boley_metrics','showAll_v6'};
pathRows = [pathRows resolve_names('2D_TIV_PROJECT',twoDNames)]; %#ok<AGROW>

pathTable = struct2table(pathRows);
writetable(pathTable,fullfile(outputRoot,'matlab_path_resolution.csv'));
summary.path_checks = height(pathTable);
summary.path_missing = sum(pathTable.Status == "MISSING");
summary.path_ambiguous = sum(pathTable.Status == "AMBIGUOUS");

%% Code Analyzer on current production candidates, not archive/backup forests.
coreFiles = collect_core_files(projectRoot);
anRows = struct('File',{},'Line',{},'ColumnStart',{},'ColumnEnd',{},'MessageID',{},'Message',{},'AnalyzerStatus',{});
fprintf('Code Analyzer: %d production/test candidate files\n',numel(coreFiles));
for i = 1:numel(coreFiles)
    f = coreFiles{i};
    try
        msgs = checkcode(f,'-id');
        if isempty(msgs)
            anRows(end+1) = analyzer_row(f,0,0,0,'','',"CLEAN"); %#ok<AGROW>
        else
            for j = 1:numel(msgs)
                cs = 0; ce = 0;
                if isfield(msgs,'column') && ~isempty(msgs(j).column)
                    cs = msgs(j).column(1); ce = msgs(j).column(end);
                end
                mid = ''; if isfield(msgs,'id'), mid = msgs(j).id; end
                anRows(end+1) = analyzer_row(f,msgs(j).line,cs,ce,mid,msgs(j).message,"WARNING"); %#ok<AGROW>
            end
        end
    catch ME
        anRows(end+1) = analyzer_row(f,0,0,0,ME.identifier,ME.message,"ANALYZER_ERROR"); %#ok<AGROW>
    end
    if mod(i,50)==0, fprintf('  checkcode %d/%d\n',i,numel(coreFiles)); end
end
anTable = struct2table(anRows);
writetable(anTable,fullfile(outputRoot,'matlab_checkcode.csv'));
summary.checkcode_files = numel(coreFiles);
summary.checkcode_warnings = sum(anTable.AnalyzerStatus == "WARNING");
summary.checkcode_errors = sum(anTable.AnalyzerStatus == "ANALYZER_ERROR");

%% Focused tests. Each suite gets a clean, explicit path profile.
testRows = struct('Suite',{},'Status',{},'Duration_s',{},'Details',{});

restoredefaultpath;
addpath(oneD,'-begin');
addpath(fullfile(projectRoot,'tests'),'-begin');
testRows(end+1) = run_suite('1D heat-flux unit tests', @()assert_function_tests(fullfile(projectRoot,'tests','test_heat_flux_models.m'))); %#ok<AGROW>
testRows(end+1) = run_suite('1D benchmark data layer', @()test_validation_benchmarks()); %#ok<AGROW>
testRows(end+1) = run_suite('1D solver execution smoke (not accuracy)', @()run_validation_smoke_test()); %#ok<AGROW>
testRows(end+1) = run_suite('1D published benchmark agreement', @()assert_benchmark_agreement()); %#ok<AGROW>

restoredefaultpath;
addpath(fullfile(twoD,'apps'),'-begin');
addpath(fullfile(twoD,'tests'),'-begin');
addpath(genpath(twoDSrc),'-begin');
testRows(end+1) = run_suite('2D backend full suite', @()run_all_2d_tests()); %#ok<AGROW>

testTable = struct2table(testRows);
writetable(testTable,fullfile(outputRoot,'matlab_test_results.csv'));
summary.test_suites = height(testTable);
summary.tests_passed = sum(testTable.Status == "PASS");
summary.tests_failed = sum(testTable.Status == "FAIL");

%% Required invariant probes independent of GUI.
probeRows = run_invariant_probes(projectRoot);
probeTable = struct2table(probeRows);
writetable(probeTable,fullfile(outputRoot,'matlab_invariant_probes.csv'));
summary.invariant_probes = height(probeTable);
summary.invariant_passed = sum(probeTable.Status == "PASS");
summary.invariant_failed = sum(probeTable.Status == "FAIL");

save(fullfile(outputRoot,'validation_results.mat'),'summary','pathTable','anTable','testTable','probeTable','-v7.3');
write_summary_md(summary,pathTable,testTable,probeTable,fullfile(outputRoot,'validation_summary.md'));

fprintf('\nValidation summary: %d/%d suites PASS; %d/%d invariant probes PASS.\n', ...
    summary.tests_passed,summary.test_suites,summary.invariant_passed,summary.invariant_probes);
disp(summary);
end

function rows = resolve_names(profile,names)
rows = struct('Profile',{},'Function',{},'ResolvedFile',{},'AllFiles',{},'Count',{},'Status',{});
for i=1:numel(names)
    name=names{i};
    allFiles=which(name,'-all');
    if ischar(allFiles), allFiles=cellstr(allFiles); end
    if isstring(allFiles), allFiles=cellstr(allFiles); end
    allFiles=allFiles(~cellfun('isempty',allFiles));
    if isempty(allFiles), status="MISSING"; resolved='';
    elseif numel(allFiles)==1, status="UNIQUE"; resolved=allFiles{1};
    else, status="AMBIGUOUS"; resolved=allFiles{1}; end
    rows(end+1)=struct('Profile',string(profile),'Function',string(name), ...
        'ResolvedFile',string(resolved),'AllFiles',string(strjoin(allFiles,';')), ...
        'Count',numel(allFiles),'Status',status); %#ok<AGROW>
end
end

function files = collect_core_files(root)
patterns = {
    fullfile(root,'*.m'), ...
    fullfile(root,'apps','*.m'), ...
    fullfile(root,'src','**','*.m'), ...
    fullfile(root,'tests','*.m'), ...
    fullfile(root,'tools','*.m'), ...
    fullfile(root,'matlab_code','*.m'), ...
    fullfile(root,'matlab_code','src','**','*.m'), ...
    fullfile(root,'TIV_Project','apps','*.m'), ...
    fullfile(root,'TIV_Project','src','**','*.m'), ...
    fullfile(root,'TIV_Project','tests','*.m')};
files={};
for i=1:numel(patterns)
    d=dir(patterns{i});
    for j=1:numel(d)
        if ~d(j).isdir
            files{end+1,1}=fullfile(d(j).folder,d(j).name); %#ok<AGROW>
        end
    end
end
files=unique(files,'stable');
end

function r=analyzer_row(file,line,cs,ce,id,msg,status)
r=struct('File',string(file),'Line',double(line),'ColumnStart',double(cs), ...
    'ColumnEnd',double(ce),'MessageID',string(id),'Message',string(msg), ...
    'AnalyzerStatus',string(status));
end

function row=run_suite(name,fn)
t=tic;
try
    fn();
    row=struct('Suite',string(name),'Status',"PASS",'Duration_s',toc(t),'Details',"");
catch ME
    row=struct('Suite',string(name),'Status',"FAIL",'Duration_s',toc(t), ...
        'Details',string(getReport(ME,'extended','hyperlinks','off')));
end
fprintf('[%s] %s (%.2fs)\n',row.Status,row.Suite,row.Duration_s);
end

function assert_function_tests(file)
r=runtests(file);
assert(~isempty(r),'No tests discovered: %s',file);
assert(all([r.Passed]),'One or more tests failed: %s',file);
end

function assert_benchmark_agreement()
r=run_validation_smoke_test();
status=string(r.comparison.table.Status);
assert(~any(contains(status,'large deviation','IgnoreCase',true)), ...
    'Published-benchmark comparison contains large deviations: %s',strjoin(status,', '));
end

function rows=run_invariant_probes(root)
rows=struct('Probe',{},'Status',{},'Value',{},'Threshold',{},'Details',{});
% Heat-flux bounds and strictly increasing time.
restoredefaultpath; addpath(fullfile(root,'matlab_code'),'-begin');
try
    t=(0:0.01:10).';
    p=struct('heat_flux_mode','linear','heat_flux_max',1372, ...
        'heat_flux_start_time',0,'heat_flux_rise_time',8,'heat_flux_cyclic',false);
    q=compute_heat_flux_profile(t,p);
    ok=all(diff(t)>0) && all(isfinite(q)) && min(q)>=-1e-12 && max(q)<=1372+1e-9;
    rows(end+1)=probe('1D heat-flux bounds/time',ok,max(q),'0<=q<=1372; diff(t)>0',''); %#ok<AGROW>
catch ME
    rows(end+1)=probe('1D heat-flux bounds/time',false,NaN,'0<=q<=1372; diff(t)>0',ME.message); %#ok<AGROW>
end

% 2D assembly dimensions, symmetry and modal finiteness.
twoD=fullfile(root,'TIV_Project');
restoredefaultpath; addpath(genpath(fullfile(twoD,'src')),'-begin');
try
    mesh=build_rectangular_plate_mesh(1,0.5,4,2,5);
    mat=struct('E',8e9,'rho',1800,'nu',0.3,'h',0.005);
    sys=assemble_plate_system(mesh,mat,'MINDLIN');
    M=sys.M; K=sys.K;
    dimOK=isequal(size(M),size(K)) && size(M,1)==size(M,2);
    symM=norm(M-M','fro')/max(norm(M,'fro'),eps);
    symK=norm(K-K','fro')/max(norm(K,'fro'),eps);
    ok=dimOK && symM<1e-10 && symK<1e-10 && all(isfinite(nonzeros(M))) && all(isfinite(nonzeros(K)));
    rows(end+1)=probe('2D M/K dimensions and symmetry',ok,max(symM,symK),'<1e-10',''); %#ok<AGROW>
catch ME
    rows(end+1)=probe('2D M/K dimensions and symmetry',false,NaN,'<1e-10',ME.message); %#ok<AGROW>
end
end

function r=probe(name,ok,value,threshold,details)
if ok, status="PASS"; else, status="FAIL"; end
r=struct('Probe',string(name),'Status',status,'Value',double(value), ...
    'Threshold',string(threshold),'Details',string(details));
end

function write_summary_md(s,pathT,testT,probeT,file)
fid=fopen(file,'w');
assert(fid>0,'Cannot write %s',file);
c=onCleanup(@()fclose(fid)); %#ok<NASGU>
fprintf(fid,'# MATLAB validation summary\n\n');
fprintf(fid,'- MATLAB: `%s`\n',s.matlab_version);
fprintf(fid,'- Path checks: %d; missing: %d; ambiguous: %d\n',s.path_checks,s.path_missing,s.path_ambiguous);
fprintf(fid,'- Code Analyzer files: %d; warnings: %d; analyzer errors: %d\n',s.checkcode_files,s.checkcode_warnings,s.checkcode_errors);
fprintf(fid,'- Test suites: %d/%d passed\n',s.tests_passed,s.test_suites);
fprintf(fid,'- Invariant probes: %d/%d passed\n\n',s.invariant_passed,s.invariant_probes);
fprintf(fid,'## Path resolution\n\n| Profile | Function | Status | Resolved | Count |\n|---|---|---|---|---|\n');
for i=1:height(pathT), fprintf(fid,'| %s | %s | %s | `%s` | %d |\n',pathT.Profile(i),pathT.Function(i),pathT.Status(i),pathT.ResolvedFile(i),pathT.Count(i)); end
fprintf(fid,'\n## Test suites\n\n| Suite | Status | Duration (s) | Details |\n|---|---|---:|---|\n');
for i=1:height(testT), fprintf(fid,'| %s | %s | %.3f | %s |\n',testT.Suite(i),testT.Status(i),testT.Duration_s(i),replace(testT.Details(i),newline,' ')); end
fprintf(fid,'\n## Invariant probes\n\n| Probe | Status | Value | Threshold | Details |\n|---|---|---:|---|---|\n');
for i=1:height(probeT), fprintf(fid,'| %s | %s | %.6g | %s | %s |\n',probeT.Probe(i),probeT.Status(i),probeT.Value(i),probeT.Threshold(i),replace(probeT.Details(i),newline,' ')); end
end

function restore_environment(p,d,v)
try, path(p); catch, end
try, cd(d); catch, end
try, set(groot,'defaultFigureVisible',v); catch, end
try, close all force; catch, end
end

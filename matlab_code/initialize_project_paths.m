function paths = initialize_project_paths(varargin)
%INITIALIZE_PROJECT_PATHS Resolve the TIV project layout without activating archives.
%
% Formula/model source: not applicable (path-management utility).
% Inputs:
%   'project_root'    - optional explicit project root.
%   'literature_root' - optional external literature directory.
%   'add_to_path'     - add runtime directories (default true).
%   'include_tests'   - include tests during test execution (default false).
%
% The function deliberately excludes backup, legacy, old, deprecated,
% archive, audit, reanalysis, reviewed-delivery and result directories so
% obsolete duplicate functions cannot shadow the audited implementation.

ip = inputParser;
ip.FunctionName = mfilename;
addParameter(ip, 'project_root', '', @(x)ischar(x) || isstring(x));
addParameter(ip, 'literature_root', '', @(x)ischar(x) || isstring(x));
addParameter(ip, 'add_to_path', true, @(x)islogical(x) && isscalar(x));
addParameter(ip, 'include_tests', false, @(x)islogical(x) && isscalar(x));
parse(ip, varargin{:});

mainFileDir = fileparts(mfilename('fullpath'));
projectRoot = char(string(ip.Results.project_root));
if isempty(projectRoot)
    projectRoot = fileparts(mainFileDir);
end
projectRoot = char(java.io.File(projectRoot).getCanonicalPath());
mainFileDir = fullfile(projectRoot, 'matlab_code');
if ~isfolder(mainFileDir)
    error('TIV:Path:MissingMatlabCode', ...
        'Expected matlab_code below project root, but it is missing: %s', mainFileDir);
end

literatureRoot = char(string(ip.Results.literature_root));
if isempty(literatureRoot)
    literatureRoot = getenv('TIV_LITERATURE_ROOT');
end
if ~isempty(literatureRoot)
    literatureRoot = char(java.io.File(literatureRoot).getCanonicalPath());
end

paths = struct();
paths.project_root = projectRoot;
paths.matlab_code = mainFileDir;
paths.src = fullfile(mainFileDir, 'src');
paths.functions = fullfile(projectRoot, 'functions');
paths.apps = fullfile(projectRoot, 'apps');
paths.tests = fullfile(projectRoot, 'tests');
paths.results = fullfile(projectRoot, 'results');
paths.docs = fullfile(projectRoot, 'docs');
paths.literature = literatureRoot;
paths.added = {};
paths.excluded = {};
paths.missing = {};

named = {'src','functions','apps','tests','results','docs','literature'};
for i = 1:numel(named)
    value = paths.(named{i});
    if isempty(value) || ~isfolder(value)
        paths.missing{end+1,1} = named{i}; %#ok<AGROW>
    end
end

if ~ip.Results.add_to_path
    return;
end

candidateDirs = {mainFileDir};
if isfolder(paths.src)
    candidateDirs = [candidateDirs; splitGenpath(paths.src)]; %#ok<AGROW>
end
if isfolder(paths.functions)
    candidateDirs = [candidateDirs; splitGenpath(paths.functions)]; %#ok<AGROW>
end
if isfolder(paths.apps)
    candidateDirs = [candidateDirs; splitGenpath(paths.apps)]; %#ok<AGROW>
end
if ip.Results.include_tests && isfolder(paths.tests)
    candidateDirs = [candidateDirs; splitGenpath(paths.tests)]; %#ok<AGROW>
end

candidateDirs = unique(candidateDirs, 'stable');
keep = false(size(candidateDirs));
for i = 1:numel(candidateDirs)
    if hasExcludedSegment(candidateDirs{i}, projectRoot)
        paths.excluded{end+1,1} = candidateDirs{i}; %#ok<AGROW>
    else
        keep(i) = true;
    end
end
runtimeDirs = candidateDirs(keep);

% Add helper/module directories first, then put matlab_code at the front.
moduleDirs = setdiff(runtimeDirs, {mainFileDir}, 'stable');
if ~isempty(moduleDirs)
    addpath(moduleDirs{:}, '-end');
end
addpath(mainFileDir, '-begin');
paths.added = [{mainFileDir}; moduleDirs(:)];
end

function dirs = splitGenpath(rootDir)
raw = strsplit(genpath(rootDir), pathsep);
dirs = raw(~cellfun('isempty', raw)).';
end

function tf = hasExcludedSegment(folder, projectRoot)
relative = erase(lower(strrep(folder, '/', filesep)), ...
    [lower(strrep(projectRoot, '/', filesep)) filesep]);
segments = strsplit(relative, filesep);
blocked = {'backup','backup_before_codex_optimization','legacy', ...
    'legacy_disabled','old','deprecated','archive','audit','reanalysis', ...
    'reviewed','delivery','results'};
tf = any(ismember(segments, blocked));
if ~tf
    tf = any(contains(segments, {'backup_','_backup','legacy_','_legacy', ...
        'deprecated_','_deprecated','archive_','_archive', ...
        'audit_','_audit','reanalysis_','_reanalysis', ...
        'reviewed_','_reviewed'}));
end
end

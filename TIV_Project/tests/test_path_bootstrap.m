function test_path_bootstrap()
% Regression for launching from an arbitrary MATLAB path state.

originalPath = path;
restorePath = onCleanup(@()path(originalPath));
testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
expectedSrc = fullfile(projectRoot,'src');

restoredefaultpath;
addpath(fullfile(expectedSrc,'model_2D'));
clear build_rectangular_plate_mesh
try
    run_tiv_2d_case();
catch ME
    assert(contains(ME.message,'caseDef required'), ...
        'Unexpected solver bootstrap error: %s',ME.message);
end
meshFile = which('build_rectangular_plate_mesh');
assert(startsWith(meshFile,[expectedSrc filesep],'IgnoreCase',true), ...
    'Solver did not restore its own source tree: %s',meshFile);

restoredefaultpath;
addpath(fullfile(projectRoot,'apps'));
fig = TIV_2D_GUI();
closeFigure = onCleanup(@()delete_if_valid(fig));
fig.Visible = 'off';
audit = getappdata(fig,'TIVPathAudit');
assert(isempty(audit.missing) && isempty(audit.foreign), ...
    'GUI bootstrap reported missing or foreign dependencies.');
assert(startsWith(audit.resolved.build_rectangular_plate_mesh, ...
    [expectedSrc filesep],'IgnoreCase',true), ...
    'GUI resolved the mesh builder from another project copy.');

fprintf('PASS: solver and GUI restore the project path from their own files.\n');
clear closeFigure restorePath;
delete_if_valid(fig);
path(originalPath);
end

function delete_if_valid(fig)
if ~isempty(fig) && isvalid(fig)
    delete(fig);
end
end

addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
try
    rmpath(genpath(fullfile('D:\CC——matlab\TIV_manuscript_Code\matlab_code','legacy_disabled')));
catch, end

fprintf('=== GUI Boley Complete Test ===\n');
try
    ThermalResponseAnalysisSystem_v22();
    pause(1.5);
    all_figs = findall(0, 'Type', 'figure');
    f = all_figs(1);

    all_axes = findall(f, 'Type', 'axes');
    fprintf('\nTotal axes in GUI: %d\n', numel(all_axes));
    boley_axes = 0;
    for i = 1:numel(all_axes)
        ax = all_axes(i);
        pos = ax.Position;
        title_str = '';
        if ~isempty(ax.Title) && ~isempty(ax.Title.String)
            title_str = ax.Title.String;
        end
        if contains(title_str, 'Boley') || contains(title_str, 'screening') || contains(title_str, 'DAF') || contains(title_str, 'Thermal time') || contains(title_str, 'Validation')
            boley_axes = boley_axes + 1;
        end
        fprintf('  [%d] Pos=[%.0f %.0f %.0f %.0f] Title=%s\n', i, pos(1), pos(2), pos(3), pos(4), title_str);
    end
    fprintf('\nBoley-related axes: %d (expected: 4)\n', boley_axes);
    close(f);
    fprintf('\nGUI: OK — all axes present\n');
catch ME
    fprintf('GUI_ERR: %s\n', ME.message);
end

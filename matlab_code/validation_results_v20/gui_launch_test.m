%% GUI launch and capture script
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('Launching GUI...\n');

try
    % Launch the GUI
    ThermalResponseAnalysisSystem_v20();
    fprintf('GUI launched successfully.\n');

    % Wait for GUI to render
    pause(3);

    % Find the figure
    figs = findall(0, 'Type', 'figure');
    fprintf('Number of figures: %d\n', length(figs));

    if ~isempty(figs)
        mainFig = figs(1);
        fprintf('Figure name: %s\n', mainFig.Name);
        fprintf('Figure position: [%d %d %d %d]\n', mainFig.Position);

        % Save GUI info
        valDir = fullfile(workDir, 'validation_results_v20');

        % Try to save screenshot using print (for uifigure)
        try
            print(mainFig, fullfile(valDir, '01_gui_overview', 'GUI_main_window.png'), '-dpng', '-r150');
            fprintf('GUI screenshot saved using print.\n');
        catch e2
            fprintf('Screenshot failed: %s\n', e2.message);
            % Save just the figure info
            fid = fopen(fullfile(valDir, '01_gui_overview', 'GUI_info.txt'), 'w');
            fprintf(fid, 'GUI Name: %s\n', mainFig.Name);
            fprintf(fid, 'Position: [%d %d %d %d]\n', mainFig.Position);
            fclose(fid);
        end

        % Check all tabs
        tabGroups = findall(mainFig, 'Type', 'uitabgroup');
        if ~isempty(tabGroups)
            tabs = tabGroups(1).Children;
            fprintf('Number of tabs: %d\n', length(tabs));
            for i = 1:length(tabs)
                fprintf('  Tab %d: %s\n', i, tabs(i).Title);
            end
        end

        % Count UI controls
        buttons = findall(mainFig, 'Type', 'uibutton');
        fprintf('Number of buttons: %d\n', length(buttons));
        for i = 1:min(length(buttons), 40)
            fprintf('  Button %d: %s\n', i, buttons(i).Text);
        end

        labels = findall(mainFig, 'Type', 'uilabel');
        fprintf('Number of labels: %d\n', length(labels));

        editfields = findall(mainFig, 'Type', 'uieditfield');
        fprintf('Number of edit fields: %d\n', length(editfields));

        dropdowns = findall(mainFig, 'Type', 'uidropdown');
        fprintf('Number of dropdowns: %d\n', length(dropdowns));

        tables = findall(mainFig, 'Type', 'uitable');
        fprintf('Number of tables: %d\n', length(tables));

        % Count axes in uifigure (uiaxes)
        uiaxes_objs = findall(mainFig, 'Type', 'uiaxes');
        fprintf('Number of uiaxes: %d\n', length(uiaxes_objs));

        % Close the GUI
        close(mainFig);
        fprintf('GUI closed.\n');
    else
        fprintf('No figures found.\n');
    end
catch e
    fprintf('GUI launch error: %s\n', e.message);
    fprintf('Stack: %s\n', getReport(e));
end

fprintf('GUI test complete.\n');

%% debug_gui_axes2.m — 修复版
clear; clc;
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

diary('D:\CC——matlab\TIV_manuscript_Code\matlab_code\v20_gui_strict_results\debug_output2.txt');
fprintf('启动GUI...\n');
ThermalResponseAnalysisSystem_v20;
pause(5);
drawnow;

fig = findall(0, 'Name', '一维杆件结构热致响应分析系统 v20');
fprintf('Figure class: %s\n', class(fig));
fprintf('Figure handle count: %d\n', length(fig));

%% 列出所有 axes-like 对象
fprintf('\n=== All children (deep search) ===\n');
all_kids = findall(fig);
for i = 1:min(30, length(all_kids))
    try
        tp = get(all_kids(i), 'Type');
        fprintf('[%d] Type=%s, Class=%s', i, tp, class(all_kids(i)));
        if strcmp(tp, 'axes') || strcmp(tp, 'uiaxes')
            try
                ttl = get(all_kids(i), 'Title');
                if isstruct(ttl); ttl = ttl.String; end
                fprintf(', Title="%s"', ttl);
            catch
            end
            % 查找 line 对象
            ls = findall(all_kids(i), 'Type', 'Line');
            fprintf(', Lines=%d', length(ls));
        end
        fprintf('\n');
    catch ME
        fprintf('[%d] ERROR: %s\n', i, ME.message);
    end
end

%% 尝试触发 Boley callback
fprintf('\n=== Trigger Boley ===\n');
all_btns = findall(fig, 'Type', 'uibutton');
fprintf('Buttons found: %d\n', length(all_btns));
for b = 1:length(all_btns)
    fprintf('  Button: "%s"\n', all_btns(b).Text);
end

boley_btn = [];
for b = 1:length(all_btns)
    if contains(all_btns(b).Text, 'Boley')
        boley_btn = all_btns(b);
        break;
    end
end

if ~isempty(boley_btn)
    fprintf('Triggering Boley callback...\n');
    feval(boley_btn.ButtonPushedFcn, boley_btn, []);
    drawnow; pause(2); drawnow;

    % 检查当前selected tab
    tg = findall(fig, 'Type', 'uitabgroup');
    if ~isempty(tg)
        sel_tab = get(tg(1), 'SelectedTab');
        fprintf('SelectedTab class: %s\n', class(sel_tab));
        try
            fprintf('SelectedTab Title: "%s"\n', get(sel_tab, 'Title'));
        catch
            fprintf('Cannot get Title\n');
        end
        tab_kids = findall(sel_tab);
        fprintf('All children of SelectedTab: %d\n', length(tab_kids));
        for i = 1:length(tab_kids)
            tp = get(tab_kids(i), 'Type');
            fprintf('  [%d] Type=%s, Class=%s\n', i, tp, class(tab_kids(i)));
            if contains(tp, 'axes') || contains(class(tab_kids(i)), 'Axes')
                ls = findall(tab_kids(i), 'Type', 'Line');
                fprintf('    Lines=%d\n', length(ls));
            end
        end
    end
end

fprintf('\n=== Done ===\n');
diary off;

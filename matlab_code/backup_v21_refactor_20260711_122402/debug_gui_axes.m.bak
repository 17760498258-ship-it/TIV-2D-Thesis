%% debug_gui_axes.m — 诊断 UIAxes 查找问题
clear; clc;
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('启动GUI...\n');
ThermalResponseAnalysisSystem_v20;
pause(5);
drawnow;

fig = findall(0, 'Name', '一维杆件结构热致响应分析系统 v20');
fprintf('Figure handle: %s\n', mat2str(fig));
fprintf('Figure Type: %s\n', get(fig, 'Type'));

%% 检查所有子对象类型
fprintf('\n=== Figure Children ===\n');
ch = fig.Children;
for i = 1:length(ch)
    fprintf('[%d] Type=%s, Tag=%s\n', i, get(ch(i),'Type'), get(ch(i),'Tag'));
end

%% 检查 uitabgroup
fprintf('\n=== uitabgroup ===\n');
tg = findall(fig, 'Type', 'uitabgroup');
fprintf('Number of tabgroups: %d\n', length(tg));
if ~isempty(tg)
    tabs = get(tg(1), 'Children');
    fprintf('Number of tabs: %d\n', length(tabs));
    for t = 1:min(5, length(tabs))
        fprintf('  Tab[%d]: Title="%s", Type=%s\n', t, get(tabs(t),'Title'), get(tabs(t),'Type'));
    end
    sel = get(tg(1), 'SelectedTab');
    fprintf('SelectedTab Title: "%s"\n', get(sel, 'Title'));
    fprintf('SelectedTab Type: %s\n', get(sel, 'Type'));

    % 检查 selected tab 的子对象
    sel_ch = get(sel, 'Children');
    fprintf('SelectedTab children: %d\n', length(sel_ch));
    for i = 1:min(10, length(sel_ch))
        fprintf('  Child[%d]: Type=%s\n', i, get(sel_ch(i),'Type'));
    end
end

%% 尝试不同方式查找 UIAxes
fprintf('\n=== UIAxes search methods ===\n');

% Method 1: findall with 'uiaxes'
m1 = findall(fig, 'Type', 'uiaxes');
fprintf('findall(fig, Type, uiaxes): %d found\n', length(m1));

% Method 2: findall with 'axes'
m2 = findall(fig, 'Type', 'axes');
fprintf('findall(fig, Type, axes): %d found\n', length(m2));

% Method 3: findobj
m3 = findobj(fig, 'Type', 'uiaxes');
fprintf('findobj(fig, Type, uiaxes): %d found\n', length(m3));

% Method 4: findobj with '-depth'
m4 = findobj(fig, '-depth', 10, 'Type', 'uiaxes');
fprintf('findobj(fig, -depth 10, Type, uiaxes): %d found\n', length(m4));

% Method 5: grandchild search
m5 = findall(fig, '-property', 'Title');
m5_axes = [];
for i = 1:length(m5)
    if contains(class(m5(i)), 'Axes')
        m5_axes(end+1) = m5(i);
    end
end
fprintf('findall(class contains Axes): %d found\n', length(m5_axes));

%% 尝试触发一个简单的 callback 后再检查
fprintf('\n=== After triggering Boley callback ===\n');
btn = findButtonByText(fig, '执行Boley分析');
if ~isempty(btn)
    feval(btn.ButtonPushedFcn, btn, []);
    drawnow;
    pause(2);
    drawnow;

    % 再检查
    m1b = findall(fig, 'Type', 'uiaxes');
    fprintf('After callback - findall uiaxes: %d\n', length(m1b));
    for i = 1:min(5, length(m1b))
        fprintf('  Axes[%d]: Title="%s", Lines=%d\n', i, ...
            get(m1b(i), 'Title'), length(findall(m1b(i), 'Type', 'Line')));
    end

    % 检查当前选中的tab中的axes
    tg2 = findall(fig, 'Type', 'uitabgroup');
    if ~isempty(tg2)
        sel2 = get(tg2(1), 'SelectedTab');
        fprintf('SelectedTab after callback: "%s"\n', get(sel2, 'Title'));
        try
            ax_in_tab = get(sel2, 'Children');
            fprintf('Tab children count: %d\n', length(ax_in_tab));
            ax_count = 0;
            for i = 1:length(ax_in_tab)
                if contains(class(ax_in_tab(i)), 'Axes')
                    ax_count = ax_count + 1;
                    fprintf('  Axes in tab: %s\n', class(ax_in_tab(i)));
                end
            end
            fprintf('Axes objects in tab: %d\n', ax_count);
        catch ME
            fprintf('Error accessing tab children: %s\n', ME.message);
        end
    end
end

fprintf('\n=== Done ===\n');

function btn = findButtonByText(fig, btn_text)
    all_btns = findall(fig, 'Type', 'uibutton');
    btn = [];
    for b = 1:length(all_btns)
        if contains(all_btns(b).Text, btn_text)
            btn = all_btns(b); return;
        end
    end
end

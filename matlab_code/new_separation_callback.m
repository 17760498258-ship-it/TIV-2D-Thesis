function separationMetricsCallback(~, ~)
% [v22] Compare static/dynamic separation across 4 heat flux models
% Uses transient window for primary metrics (5 structural periods after rise)
% Shows dynamic RMS, displacement mean-square contribution, and DAF

params = getAnalysisParamsSafe();
f1 = compute_theoretical_f1(params);
T1 = 1 / f1;

models = {'constant','linear','sinusoidal','exponential'};
model_labels = {'Step','Linear','Sine','Exp'};
full_labels = {'Step','Linear','Sinusoidal','Exponential'};
nM = length(models);

% Initialize ALL outputs as NaN
eta_arr    = nan(1, nM);
DAF_ext    = nan(1, nM);
DAF_theory = nan(1, nM);
E_dyn_arr  = nan(1, nM);
RMS_st_arr = nan(1, nM);
RMS_dyn_arr= nan(1, nM);
Peak_dyn_arr = nan(1, nM);
Dyn_trans_arr = nan(1, nM);
Dyn_steady_arr = nan(1, nM);
class_arr  = cell(1, nM);
valid_arr  = false(1, nM);
error_msg  = cell(1, nM);

for i = 1:nM
    ps = params;
    ps.heat_flux_mode = models{i};
    ps.t_end = 200;
    ps.analysis_type = 'TIV';

    try
        [~, ~, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);
        di = extra.displacement_info;

        if isfield(di, 'tip_displacement') && isfield(di, 'tip_quasi_static')
            tip_total = di.tip_displacement;
            tip_qs    = di.tip_quasi_static;
            t_vec     = extra.displacement_info.t;

            % Build options for compute_separation_metrics
            opts_sep = struct();
            opts_sep.f1 = f1;
            opts_sep.heat_flux_start_time = ps.heat_flux_start_time;
            opts_sep.heat_flux_rise_time  = ps.heat_flux_rise_time;
            opts_sep.transient_cycles = 5;
            opts_sep.steady_cycles = 5;
            opts_sep.primary_window = 'transient';

            sep = compute_separation_metrics(tip_total, tip_qs, t_vec, NaN, opts_sep);

            % Extract metrics
            if sep.metric_valid
                eta_arr(i)    = sep.transient.RMS_ratio;
                DAF_ext(i)    = sep.transient.DAF_extracted;
                RMS_st_arr(i) = sep.transient.RMS_static * 1000;
                RMS_dyn_arr(i)= sep.transient.RMS_dynamic * 1000;
                Peak_dyn_arr(i) = max(abs(tip_total(t_vec >= sep.window_info.transient_start & ...
                    t_vec <= sep.window_info.transient_end) - ...
                    tip_qs(t_vec >= sep.window_info.transient_start & ...
                    t_vec <= sep.window_info.transient_end)));
                Peak_dyn_arr(i) = Peak_dyn_arr(i) * 1000;
            end
            E_dyn_arr(i)  = sep.energy_dynamic;
            DAF_theory(i) = sep.DAF_theory;
            Dyn_trans_arr(i) = sep.transient.disp_sq_dynamic_fraction * 100;
            Dyn_steady_arr(i)= sep.steady.disp_sq_dynamic_fraction * 100;
            class_arr{i}  = sep.separation_class;
            valid_arr(i)  = sep.metric_valid;

            % Diagnostic output
            fprintf('[v22 Sep] %s: f1=%.4fHz T1=%.2fs ', models{i}, f1, T1);
            fprintf('trans=[%.1f %.1f]s RMS_qs=%.4fmm RMS_dyn=%.4fmm DynShare=%.4f%% valid=%d\n', ...
                sep.window_info.transient_start, sep.window_info.transient_end, ...
                RMS_st_arr(i), RMS_dyn_arr(i), Dyn_trans_arr(i), valid_arr(i));
        else
            valid_arr(i) = false;
            error_msg{i} = 'displacement_info missing tip_displacement or tip_quasi_static';
            warning('TIV:Separation:MissingData', '%s: %s', models{i}, error_msg{i});
        end
    catch ME
        valid_arr(i) = false;
        error_msg{i} = ME.message;
        warning('TIV:Separation:Failed', '%s: %s', models{i}, ME.message);
    end
end

% ==== (a) eta bar chart ====
cla(ax_sep_eta);
cols_s = [0.2,0.3,0.8; 0.2,0.6,0.4; 0.9,0.5,0.1; 0.6,0.2,0.6];
hold(ax_sep_eta, 'on');
for i = 1:nM
    if valid_arr(i) && ~isnan(eta_arr(i))
        bar(ax_sep_eta, i, eta_arr(i), 'FaceColor', cols_s(i,:));
    else
        text(ax_sep_eta, i, 0.5, 'FAIL', 'Color', 'r', 'FontSize', 10, ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
end
yline(ax_sep_eta, 0.1, 'g--', 'eta=0.1 quasi-static', 'LineWidth', 1);
yline(ax_sep_eta, 0.5, 'r--', 'eta=0.5 mixed/dynamic', 'LineWidth', 1.5);
set(ax_sep_eta, 'XTick', 1:nM, 'XTickLabel', full_labels);
title(ax_sep_eta, '(a) Transient RMS Separation Ratio');
grid(ax_sep_eta, 'on'); hold(ax_sep_eta, 'off');

% ==== (b) DAF comparison ====
cla(ax_sep_daf);
hold(ax_sep_daf, 'on');
DAF_plot = [DAF_ext; DAF_theory]';
b2 = bar(ax_sep_daf, 1:nM, DAF_plot, 'grouped');
b2(1).FaceColor = [0.3,0.5,0.8];
b2(2).FaceColor = [0.9,0.6,0.2];
set(ax_sep_daf, 'XTick', 1:nM, 'XTickLabel', full_labels);
legend(ax_sep_daf, {'DAF FEM', 'DAF Theory'}, 'Location', 'nw', 'Box', 'off');
title(ax_sep_daf, '(b) DAF: FEM Extracted vs Theory');
grid(ax_sep_daf, 'on'); hold(ax_sep_daf, 'off');

% ==== (c) Transient Dynamic RMS [v22] ====
cla(ax_sep_energy);
hold(ax_sep_energy, 'on');
for i = 1:nM
    if valid_arr(i) && ~isnan(RMS_dyn_arr(i))
        bar(ax_sep_energy, i, RMS_dyn_arr(i), 'FaceColor', cols_s(i,:));
        if ~isnan(Dyn_trans_arr(i))
            text(ax_sep_energy, i, RMS_dyn_arr(i) + 0.02*max(max(RMS_dyn_arr),0.001), ...
                sprintf('%.4f mm\nDyn=%.4f%%', RMS_dyn_arr(i), Dyn_trans_arr(i)), ...
                'HorizontalAlignment', 'center', 'FontSize', 7);
        end
    else
        text(ax_sep_energy, i, 0.01, 'CALC FAILED', 'Color', 'r', ...
            'FontSize', 9, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
end
set(ax_sep_energy, 'XTick', 1:nM, 'XTickLabel', full_labels);
ylabel(ax_sep_energy, 'Dynamic RMS (mm)');
title(ax_sep_energy, '(c) Transient Dynamic RMS Displacement');
grid(ax_sep_energy, 'on'); hold(ax_sep_energy, 'off');

% ==== (d) Summary table [v22] ====
Tbl = cell(nM, 10);
for i = 1:nM
    Tbl{i,1} = full_labels{i};
    Tbl{i,2} = sprintf('%.6f', RMS_st_arr(i));
    Tbl{i,3} = sprintf('%.6f', RMS_dyn_arr(i));
    Tbl{i,4} = sprintf('%.6f', Peak_dyn_arr(i));
    Tbl{i,5} = sprintf('%.6f', eta_arr(i));
    Tbl{i,6} = sprintf('%.6f', DAF_ext(i));
    Tbl{i,7} = sprintf('%.6f%%', Dyn_trans_arr(i));
    Tbl{i,8} = sprintf('%.6f%%', Dyn_steady_arr(i));
    Tbl{i,9} = iif_str(valid_arr(i), 'OK', 'FAIL');
    if ~valid_arr(i) && ~isempty(error_msg{i})
        Tbl{i,10} = error_msg{i}(1:min(40,end));
    else
        Tbl{i,10} = '';
    end
end
sepResultTable.Data = Tbl;

% ==== (e) Analysis text ====
sepDetailText.Value = {
    '===== Displacement Separation Metrics (v22) ====='; '';
    sprintf('f1 = %.6f Hz | T1 = %.3f s', f1, T1); '';
    '--- Windows ---';
    'Transient: 0 to rise_end + 5*T1';
    'Steady: last 5*T1 of simulation'; '';
    '--- Columns ---';
    'RMS_qs: quasi-static RMS (mm)';
    'RMS_dyn: dynamic RMS (mm)';
    'Peak_dyn: peak dynamic (mm)';
    'eta: RMS_dyn/RMS_qs';
    'DAF: peak_total/peak_qs';
    'DynShare_trans: transient dynamic MS fraction (%)';
    'DynShare_steady: steady dynamic MS fraction (%)'; '';
    '--- Note ---';
    'Displacement mean-square shares are NOT mechanical energy.';
};

tabGroup.SelectedTab = sepMetricsTab;
statusText.Value = {sprintf('[Separation v22] %d/%d models valid', sum(valid_arr), nM)};
end

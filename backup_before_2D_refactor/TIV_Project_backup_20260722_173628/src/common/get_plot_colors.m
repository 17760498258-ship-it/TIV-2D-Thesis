%% get_plot_colors.m — 色盲友好的期刊配色
function journal_colors = get_plot_colors()
journal_colors = {
    [0.00 0.00 0.00],   % Black: Step
    [0.00 0.45 0.74],   % Blue: Linear / Ramp
    [0.85 0.33 0.10],   % Red: Sinusoidal
    [0.00 0.62 0.45]    % Teal: Exponential
};
end

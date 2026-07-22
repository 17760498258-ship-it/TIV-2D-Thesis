%% test_heatFluxModel.m — 四类热流模型测试与可视化
clear; clc; addpath('matlab_code');

t = 0:0.05:30;
p.qMax = 1372;  p.t0 = 1;  p.tauRise = 8;  p.theta = 60;
p.useCosTheta = true;  p.expRatio = 0.982;

models = {'step','ramp','sinusoidal','exponential'};
names  = {'Step','Linear Ramp','Sinusoidal','Exponential'};
colors = {[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
styles = {'-','--','-.',':'};

figure('Position',[50 50 1000 400],'Color','w');
hold on;
for im = 1:4
    q = heatFluxModel(t, models{im}, p);
    plot(t, q, 'Color', colors{im}, 'LineStyle', styles{im}, ...
        'LineWidth', 2, 'DisplayName', names{im});
    fprintf('  %-12s: max=%.1f, min=%.1f, hasNaN=%d, hasInf=%d\n', ...
        names{im}, max(q), min(q), any(isnan(q)), any(isinf(q)));
end
hold off;
legend('Location','best','FontSize',12);
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Heat Flux (W/m^2)','FontSize',14,'FontName','Times New Roman');
title('Four Heat Flux Models (I_{max}=1372, \tau_r=8s, \theta=60°)',...
    'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on'); grid on;

saveas(gcf, 'test_heatFluxModels.png');
fprintf('\nTest complete. Image saved: test_heatFluxModels.png\n');

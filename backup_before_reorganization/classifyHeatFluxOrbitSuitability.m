function report = classifyHeatFluxOrbitSuitability()
% classifyHeatFluxOrbitSuitability — 四类热流模型轨道适用性判断
%  基于 v20 代码分析和轨道热环境理论，输出结构化判断结果
%
% 输出:
%   report — 结构体, 含 .table (cell矩阵), .text (说明文字), .recommendation

fprintf('══════════════════════════════════════════\n');
fprintf('  四类热流模型 — 轨道适用性分类\n');
fprintf('══════════════════════════════════════════\n\n');

%% ── 定义评估矩阵 ────────────────────────────────────────────
models   = {'Step','Ramp','Sinusoidal','Exponential'};
orbits   = {'LEO (500km)','GEO (36000km)','HEO (Molniya)','DRO (月球)','Deep Space'};
orbit_tau = [8, 120, 600, 2196, Inf];  % 半影时间 (s)

% 适用性评分: 5=最推荐, 4=适合, 3=可用, 2=勉强, 1=不适合
% [LEO, GEO, HEO, DRO, DeepSpace]
scores = [
    2, 2, 2, 2, 1;   % Step: 仅保守对照, 不适合任何真实场景
    4, 3, 3, 3, 1;   % Ramp: LEO工程简化, GEO/HEO粗略
    5, 5, 5, 4, 1;   % Sinusoidal: 所有地影场景的首选
    3, 3, 3, 4, 5;   % Exponential: 热惯性拟合, 深空可用
];

roles = {
    '极端保守对照 — 界定不可超越的位移/DAF上界';
    'LEO工程简化 — 半影时间短时的线性近似';
    '平滑半影过渡 — 最接近物理真实的地影热流模型';
    '热惯性等效 — 材料热容平滑效应, 非轨道几何模型';
};

%% ── 打印评估表 ──────────────────────────────────────────────
fprintf('%-14s', '模型\\轨道');
for jo = 1:length(orbits), fprintf(' %-18s', orbits{jo}); end
fprintf('  %-50s\n', '论文角色');
fprintf('%s\n', repmat('-',1,150));

for im = 1:4
    fprintf('%-14s', models{im});
    for jo = 1:length(orbits)
        star = repmat('★',1,scores(im,jo));
        blank = repmat('☆',1,5-scores(im,jo));
        fprintf(' %-18s', [star blank]);
    end
    fprintf('  %-50s\n', roles{im});
end

%% ── 推荐配置 ────────────────────────────────────────────────
fprintf('\n=== 论文推荐配置 ===\n');
fprintf('  主分析模型:      Sinusoidal (C¹连续, 最接近半影物理)\n');
fprintf('  保守上界对照:    Step (理论最坏情况, Boley基准)\n');
fprintf('  工程简化对照:    Ramp (展示简化带来的误差)\n');
fprintf('  热惯性补充:      Exponential (区别于几何模型的热响应等效)\n');

fprintf('\n  DAF-α 曲线:      四类模型全部保留, 通过 α 扫描展示差异\n');
fprintf('  二维板主分析:    Sinusoidal + 全板均匀受热 (默认)\n');
fprintf('                   Sinusoidal + gradient_x (展开方向, 进阶)\n');

%% ── 轨道专用推荐 ────────────────────────────────────────────
fprintf('\n=== 各轨道推荐热流模型 ===\n');
fprintf('  LEO (τr≈8s):    主=Sinusoidal, 对照=Step, 简化=Ramp\n');
fprintf('  GEO (τr≈120s):  主=Sinusoidal, 对照=Step (Ramp失真较大)\n');
fprintf('  HEO (τr≈600s):  主=Sinusoidal, 对照=Step, 拟合=Exponential\n');
fprintf('  DRO (τr≈2196s): 主=Sinusoidal, 热惯性=Exponential\n');
fprintf('  Deep Space:      Exponential (无地影, 仅姿态/热控变化)\n');

%% ── 打包输出 ────────────────────────────────────────────────
report = struct();
report.models = models;
report.orbits = orbits;
report.orbit_tau = orbit_tau;
report.scores = scores;
report.roles = {roles};
report.recommendation = struct(...
    'primary',    'Sinusoidal',...
    'conservative','Step',...
    'engineering','Ramp',...
    'inertia',    'Exponential');
report.text = sprintf([...
    '热流模型-轨道适用性分类报告\n',...
    '==============================\n',...
    'Step:        极端保守对照, 界定上界, 不适合作为真实场景主模型\n',...
    'Ramp:        LEO工程简化, 半影时间<30s时可接受, 需标注简化假设\n',...
    'Sinusoidal:  推荐主模型, C1连续最接近真实半影几何, 适用于所有地影轨道\n',...
    'Exponential: 热惯性等效模型, 描述材料热容平滑效应, 非轨道几何描述\n\n',...
    '论文推荐: Sinusoidal主模型 + Step保守对照 + Ramp工程对比 + Exponential补充\n']);

fprintf('\n══════════════════════════════════════════\n');
fprintf('  分类完成\n');
fprintf('══════════════════════════════════════════\n');
end

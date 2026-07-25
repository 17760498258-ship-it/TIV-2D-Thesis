%% audit_units.m — 单位制检查工具
%  验证输入参数的单位一致性和物理范围

function [ok, report] = audit_units(pp)
% audit_units — 二维板参数单位制检查
%
% 检查项:
%   1. 几何参数范围
%   2. 材料属性合理性
%   3. 热学参数物理范围
%   4. 求解参数稳定性

ok = true;
report = {};

%% ── 几何检查 ────────────────────────────────────────────────────────
g = pp.geom;
if g.Lx < 0.01 || g.Lx > 100
    ok = false; report{end+1} = sprintf('⚠ Lx=%.3f m 超出合理范围 [0.01, 100]', g.Lx);
end
if g.Ly < 0.01 || g.Ly > 100
    ok = false; report{end+1} = sprintf('⚠ Ly=%.3f m 超出合理范围 [0.01, 100]', g.Ly);
end
if g.h < 1e-5 || g.h > 0.5
    ok = false; report{end+1} = sprintf('⚠ h=%.4f m 超出合理范围 [1e-5, 0.5]', g.h);
end
if g.nx < 2 || g.ny < 2
    ok = false; report{end+1} = sprintf('⚠ 网格太粗: nx=%d, ny=%d (最少 2)', g.nx, g.ny);
end

%% ── 材料检查 ────────────────────────────────────────────────────────
m = pp.matl;
if m.E < 1e6 || m.E > 1e12
    ok = false; report{end+1} = sprintf('⚠ E=%.1e Pa 超出合理范围', m.E);
end
if m.rho < 10 || m.rho > 50000
    ok = false; report{end+1} = sprintf('⚠ ρ=%.0f kg/m³ 超出合理范围', m.rho);
end
if m.nu < 0 || m.nu > 0.5
    ok = false; report{end+1} = sprintf('⚠ ν=%.3f 超出 [0, 0.5]', m.nu);
end
if m.alpha < 1e-9 || m.alpha > 1e-3
    ok = false; report{end+1} = sprintf('⚠ α=%.1e /K 超出合理范围', m.alpha);
end

%% ── 热学参数检查 ────────────────────────────────────────────────────
th = pp.thermal;
if th.a_sr < 0 || th.a_sr > 1
    ok = false; report{end+1} = sprintf('⚠ α_sr=%.3f 不在 [0,1]', th.a_sr);
end
if m.epsilon < 0.01 || m.epsilon > 1
    ok = false; report{end+1} = sprintf('⚠ ε=%.3f 不在 [0.01, 1]', m.epsilon);
end
if th.I_max < 0 || th.I_max > 10000
    ok = false; report{end+1} = sprintf('⚠ I_max=%.0f W/m² 超出合理范围', th.I_max);
end

%% ── 求解参数检查 ────────────────────────────────────────────────────
s = pp.solver;
if s.dt <= 0 || s.dt > 10
    ok = false; report{end+1} = sprintf('⚠ dt=%.4f s 不合理', s.dt);
end
if s.t_end <= 0 || s.t_end > 10000
    ok = false; report{end+1} = sprintf('⚠ t_end=%.1f s 不合理', s.t_end);
end

%% ── 输出 ─────────────────────────────────────────────────────────────
if ok
    report{end+1} = '✅ 所有单位检查通过';
    fprintf('  [audit_units] ✅ PASS\n');
else
    fprintf('  [audit_units] ❌ FAIL:\n');
    for i = 1:length(report)
        fprintf('    %s\n', report{i});
    end
end
end

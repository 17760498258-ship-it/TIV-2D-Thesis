function orb = orbit_presets(orbit_name)
% orbit_presets — 航天器轨道预设数据库 (v21 新增)
%
% 输入:
%   orbit_name — 轨道名称: 'LEO','GEO','DRO','SSO','MEO'
%
% 输出:
%   orb — 结构体:
%     .name, .altitude_km, .period_s,
%     .umbra_s, .penumbra_s, .shadow_ratio,
%     .solar_flux, .earth_ir, .albedo_flux,
%     .tau_r_equiv, .boley_note
%
% 参考文献:
%   Jiang G, et al. Thermally Induced Satellite Vibrations:
%   Rigid-Flexible-Thermal Coupling in LEO, GEO, and DRO.
%   Aerospace Science and Technology, 2025.
%   (s42405-025-01029-y)

switch lower(orbit_name)
    case {'leo', '低地球轨道'}
        orb.name          = 'LEO (低地球轨道)';
        orb.altitude_km   = 508;
        orb.period_s      = 5687;       % ~95 min
        orb.umbra_s       = 2146;       % 本影 ~36 min
        orb.penumbra_s    = 9;          % 半影 ~9 s
        orb.shadow_ratio  = 2146/5687;  % ≈0.377
        orb.solar_flux    = 964.4;      % W/m² (Jiang 2025)
        orb.earth_ir      = 165.2;      % W/m² 地球红外辐射
        orb.albedo_flux   = 280.7;      % W/m² 地球反照辐射
        orb.tau_r_equiv   = 9;          % 半影时长 ≈ 热流上升时间
        orb.boley_note    = 'B≈3 — 动态效应最显著, TIV风险最高';
        orb.tiv_severity  = '严重';

    case {'geo', '地球同步轨道'}
        orb.name          = 'GEO (地球同步轨道)';
        orb.altitude_km   = 36000;
        orb.period_s      = 86400;      % 24 h
        orb.umbra_s       = 3860;       % 本影 ~64 min
        orb.penumbra_s    = 150;        % 半影 ~2.5 min
        orb.shadow_ratio  = 3860/86400; % ≈0.045
        orb.solar_flux    = 964.4;
        orb.earth_ir      = 1.0;        % 远小于 LEO
        orb.albedo_flux   = 0.5;
        orb.tau_r_equiv   = 150;        % 半影时长
        orb.boley_note    = 'B≈30 — 过渡区域, TIV中等';
        orb.tiv_severity  = '中等';

    case {'dro', '远距逆行轨道'}
        orb.name          = 'DRO (远距逆行轨道)';
        orb.altitude_km   = 70000;
        orb.period_s      = 1209600;    % 14 days
        orb.umbra_s       = 17280;      % 本影 ~4.8 h
        orb.penumbra_s    = 2196;       % 半影 ~36 min
        orb.shadow_ratio  = 17280/1209600; % ≈0.014
        orb.solar_flux    = 964.4;
        orb.earth_ir      = 0.01;
        orb.albedo_flux   = 0.01;
        orb.tau_r_equiv   = 2196;
        orb.boley_note    = 'B≈439 — 准静态主导, TIV可忽略';
        orb.tiv_severity  = '可忽略';

    case {'sso', '太阳同步轨道'}
        orb.name          = 'SSO (太阳同步轨道)';
        orb.altitude_km   = 600;
        orb.period_s      = 5800;       % ~97 min
        orb.umbra_s       = 2100;
        orb.penumbra_s    = 10;
        orb.shadow_ratio  = 2100/5800;
        orb.solar_flux    = 1367;       % 标准太阳常数
        orb.earth_ir      = 150;
        orb.albedo_flux   = 250;
        orb.tau_r_equiv   = 10;
        orb.boley_note    = 'B≈3 — 类似LEO, 动态效应显著';
        orb.tiv_severity  = '严重';

    case {'meo', '中地球轨道'}
        orb.name          = 'MEO (中地球轨道/GPS)';
        orb.altitude_km   = 20200;
        orb.period_s      = 43200;      % 12 h
        orb.umbra_s       = 4500;
        orb.penumbra_s    = 45;
        orb.shadow_ratio  = 4500/43200;
        orb.solar_flux    = 1367;
        orb.earth_ir      = 10;
        orb.albedo_flux   = 5;
        orb.tau_r_equiv   = 45;
        orb.boley_note    = 'B≈15 — 过渡区域';
        orb.tiv_severity  = '中低';

    otherwise
        warning('orbit_presets: 未知轨道 "%s"，返回 LEO 默认值。', orbit_name);
        orb = orbit_presets('LEO');
end
end

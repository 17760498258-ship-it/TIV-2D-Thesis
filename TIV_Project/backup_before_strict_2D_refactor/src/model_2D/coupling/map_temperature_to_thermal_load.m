%% map_temperature_to_thermal_load.m — 温度→热载荷映射 (别名)
%  委托到 computeThermalStress2D.m (Kirchhoff 板热应力计算)
function varargout = map_temperature_to_thermal_load(varargin)
    [varargout{1:nargout}] = computeThermalStress2D(varargin{:});
end

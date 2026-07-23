%% solve_thermal_buckling.m — 热屈曲求解 (别名)
%  委托到 evaluateThermalBuckling2D.m (热屈曲风险评估)
function varargout = solve_thermal_buckling(varargin)
    [varargout{1:nargout}] = evaluateThermalBuckling2D(varargin{:});
end

%% build_surface_heat_flux.m — 表面热流构建 (别名)
%  委托到 heatFluxModel.m (维度无关的四类太阳热流模型)
function varargout = build_surface_heat_flux(varargin)
    [varargout{1:nargout}] = heatFluxModel(varargin{:});
end

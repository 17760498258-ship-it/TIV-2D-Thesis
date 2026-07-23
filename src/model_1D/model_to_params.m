function params = model_to_params(model)
% model_to_params — 将统一 model 结构体转换为 performThermalAnalysis_Enhanced 的 params 格式
%
% 此函数确保现有核心求解器不需任何修改即可接受新接口
%
% 输入:
%   model — TIV_Model 返回的统一模型结构体
%
% 输出:
%   params — performThermalAnalysis_Enhanced 所需的扁平 params 结构体
%
% 参见: TIV_Model, TIV_solve, performThermalAnalysis_Enhanced

if ~strcmp(model.type, '1D_beam')
    error('model_to_params: 仅支持 1D_beam 模型。其他类型请使用各自专用求解器。');
end

g = model.geometry;
m = model.material;
t = model.thermal;
b = model.boundary;
h = model.heat_flux;
s = model.solver;

params = struct();
params.l        = g.L;
params.d        = g.d;
params.thick    = g.t;
params.ne       = g.ne;
params.A        = g.A;
params.Mtip     = b.Mtip;
params.Jtip     = b.Jtip;
params.E        = m.E;
params.rho      = m.rho;
params.nu       = m.nu;
params.mu       = m.mu;
params.G        = m.G;
params.c        = t.c;
params.k        = t.k;
params.alpha    = t.alpha;
params.epsilon  = t.epsilon;
params.T0       = t.T0;
params.dt       = s.dt;
params.t_end    = s.t_end;
params.is_coupled      = s.coupled;
params.analysis_type   = s.analysis;
params.vsun            = h.vsun;
params.heat_flux_mode  = h.mode;
params.heat_flux_max   = h.I_max;
params.heat_flux_rise_time  = h.rise_time;
params.heat_flux_start_time = h.start_time;
params.heat_flux_cyclic     = h.cyclic;
params.include_gravity = b.has_gravity;
params.g               = b.g_value;
params.gravity_direction = b.gravity_dir;

end

%% stable_solve.m — 稳定线性求解 (别名, 委托到 stable_linear_solve)
function varargout = stable_solve(varargin)
    [varargout{1:nargout}] = stable_linear_solve(varargin{:});
end

%% compute_2d_daf_zones.m — 二维 DAF 区间分类 (别名)
%  委托到 classifyDAFAlphaRegime2D.m (DAF-α 三区间判据)
function varargout = compute_2d_daf_zones(varargin)
    [varargout{1:nargout}] = classifyDAFAlphaRegime2D(varargin{:});
end

%% postprocess_2D_response.m — 二维板后处理 (Block 6: FFT + 位移分解)

function result = postprocess_2D_response(t_vec, W_field, T_field, pp, dt_val)
% 输入:
%   t_vec   — 时间向量 (s)
%   W_field — 挠度场 (nNodes × nSteps, m)
%   T_field — 温度场 (nNodes × nSteps, K)
%   pp      — create_2D_plate_model 输出
%   dt_val  — 时间步长 (s)
%
% 输出 result 补充字段:
%   .w_center, .w_corner, .w_mid, .w_max — 观测点时程 (mm)
%   .qs_corner, .dyn_amp, .max_total     — 位移分解 (mm)
%   .f_main, .f_fft, .P1                 — FFT 结果
%   .f1_FEM                              — FEM 特征值基频 (Hz)

obs  = pp.obs;
nSteps = length(t_vec);

% 观测点提取
w_center = W_field(obs.center, :) * 1000;
w_corner = W_field(obs.corner, :) * 1000;
w_mid    = W_field(obs.mid_edge, :) * 1000;
w_max    = max(abs(W_field), [], 1) * 1000;

% 位移分解
stable_idx = max(1, round(nSteps*0.6)):nSteps;
qs_corner  = mean(w_corner(stable_idx));
dyn_amp    = (max(w_corner(stable_idx)) - min(w_corner(stable_idx))) / 2;
max_total  = max(w_max(stable_idx));

% FFT (复用 src/common/fft_analysis)
% 注: 简化的局部 FFT 实现，完整版使用 fft_analysis()
w_detrend = w_corner(stable_idx) - mean(w_corner(stable_idx));
nFFT = max(4096, 2^nextpow2(length(w_detrend)*8));
Y = fft(w_detrend .* hann(length(w_detrend))', nFFT);
P2 = abs(Y / length(w_detrend));
P1 = P2(1:floor(nFFT/2)+1);
P1(2:end-1) = 2*P1(2:end-1);
Fs = 1/dt_val;
f_fft = Fs * (0:floor(nFFT/2)) / nFFT;
[~, pk] = max(P1(2:end));
f_main = f_fft(pk+1);

% FEM 特征值 (如果 K 和 M 可用)
f1_FEM = NaN;

fprintf('  [postprocess] qs=%.4f mm, dyn=%.4f mm, f_main=%.4f Hz\n', ...
    qs_corner, dyn_amp, f_main);

% 打包
result = struct();
result.w_center  = w_center;
result.w_corner  = w_corner;
result.w_mid     = w_mid;
result.w_max     = w_max;
result.qs_corner = qs_corner;
result.dyn_amp   = dyn_amp;
result.max_total = max_total;
result.f_main    = f_main;
result.f_fft     = f_fft;
result.P1        = P1;
result.pk_idx    = pk;
result.f1_FEM    = f1_FEM;
result.T_max     = max(T_field(:,end));
result.T_field   = T_field;
result.W_field   = W_field;
result.t         = t_vec;
end

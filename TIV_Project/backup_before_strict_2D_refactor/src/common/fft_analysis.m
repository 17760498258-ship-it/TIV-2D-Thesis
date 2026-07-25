%% fft_analysis.m — FFT 频谱分析 + 位移分解 (公共模块)
% 一维/二维/三维 均可直接调用
% 提取自 performThermalAnalysis_Enhanced.m 的 extract_frequency_high_precision

function freq_info = fft_analysis(t, signal, dt, f_theory)
% fft_analysis — 高精度 FFT 频谱提取
%
% 输入:
%   t        — 时间向量 (s)
%   signal   — 位移信号 (任意单位)
%   dt       — 时间步长 (s)
%   f_theory — 理论基频 (Hz, 可选, 用于搜索范围)
%
% 输出:
%   freq_info.f_main       — FFT 主频 (Hz)
%   freq_info.f_fft        — 频率向量
%   freq_info.P1           — 单边振幅谱
%   freq_info.f_theory     — 理论基频

freq_info = struct();
tlen = length(t);
Fs = 1 / dt;

% 稳态段 (后 60%)
stable_start = max(1, round(tlen * 0.4));
stable_data = signal(stable_start:end);
N = length(stable_data);

% 去趋势
try
    p_coef = polyfit((1:N)', stable_data(:), 2);
    trend = polyval(p_coef, (1:N)');
    data_detrend = stable_data(:) - trend;
catch
    data_detrend = stable_data(:) - mean(stable_data);
end
data_detrend = data_detrend - mean(data_detrend);

% FFT
window = hann(N);
data_windowed = data_detrend .* window;
nfft = max(4096, 2^nextpow2(N * 8));
Y = fft(data_windowed, nfft);
P2 = abs(Y / N);
P1 = P2(1:floor(nfft/2)+1);
P1(2:end-1) = 2 * P1(2:end-1);
f = Fs * (0:floor(nfft/2)) / nfft;

% 峰值搜索
if nargin >= 4 && f_theory > 0
    f_min = f_theory * 0.2;
    f_max = min(f_theory * 5, Fs/2 * 0.9);
else
    f_min = f(2) * 2;
    f_max = Fs/2 * 0.9;
end

valid_idx = (f >= f_min) & (f <= f_max);
if any(valid_idx)
    [max_amp, max_idx] = max(P1(valid_idx));
    f_valid = f(valid_idx);
    fft_raw_freq = f_valid(max_idx);
    % 抛物线插值
    abs_idx = find(valid_idx, 1) + max_idx - 1;
    if abs_idx > 1 && abs_idx < length(P1)
        y1 = P1(abs_idx-1); y2 = P1(abs_idx); y3 = P1(abs_idx+1);
        denom = 2*(2*y2 - y1 - y3);
        if abs(denom) > 1e-15
            delta_f = (f(2)-f(1)) * (y3 - y1) / denom;
            f_main = fft_raw_freq + delta_f;
        else
            f_main = fft_raw_freq;
        end
    else
        f_main = fft_raw_freq;
    end
else
    f_main = f_theory;
    max_amp = 0;
end

freq_info.f_main     = f_main;
freq_info.f_fft      = f;
freq_info.P1         = P1;
freq_info.peak_amp   = max_amp;
freq_info.f_theory   = f_theory;
freq_info.nfft       = nfft;
freq_info.df         = f(2) - f(1);
end

%% ========================================================================

function disp_info = decompose_displacement(t, signal, dt)
% decompose_displacement — 位移分解: 稳态热挠度 + 动态振幅 + 总位移
%
% 输出:
%   disp_info.qs     — 稳态热挠度 (准静态分量)
%   disp_info.dyn    — 动态振动振幅 (峰-峰/2)
%   disp_info.max_total — 最大总位移
%   disp_info.DAF    — 动态放大因子

tlen = length(t);
stable_start = max(1, round(tlen * 0.6));
seg = signal(stable_start:end);

qs  = mean(seg);
dyn = (max(seg) - min(seg)) / 2;
max_total = max(abs(seg));

if abs(qs) > 1e-10
    DAF = max_total / abs(qs);
else
    DAF = 1;
end

disp_info = struct('qs', qs, 'dyn', dyn, 'max_total', max_total, 'DAF', DAF);
end

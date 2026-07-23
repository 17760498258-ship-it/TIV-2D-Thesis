function freqResult = computeFrequencyEnergy2D(signalData, modalParams, options)
% computeFrequencyEnergy2D — 二维板结构频域能量分析
%  基于 v20 displayFrequencyDomainAnalysis 的 |R|=|Q|·|H| 框架
%  扩展为: 对真实 FEM 时域信号做 FFT + 模态频带能量占比计算
%
% 输入:
%   signalData — 时域信号结构体:
%     .t           — 时间向量 (s)
%     .q_heatFlux  — 热流时间序列 (W/m²), 可选
%     .w_center    — 板中心挠度 (mm)
%     .w_corner    — 角点挠度 (mm), 可选
%     .modelType   — 热流模型类型字符串
%   modalParams — 模态参数:
%     .naturalFrequencies — [f1, f2, f3, ...] (Hz)
%     .dampingRatio       — 阻尼比 ξ
%   options — 选项:
%     .deltaF_method — 'resolution'|'fraction'|'damping' (默认 'fraction')
%     .deltaF_frac   — fi 的分数 (默认 0.15, 即 ±15%)
%     .verbose       — 打印详细信息 (默认 true)
%
% 输出 freqResult:
%   .f_axis          — FFT 频率轴 (Hz)
%   .spectrum_q      — 热流频谱 (如果提供了 q_heatFlux)
%   .spectrum_wc     — 中心挠度频谱
%   .E_total_input   — 输入信号总能量 (Parseval)
%   .E_near_fi_input — 各模态频带输入能量
%   .energyRatio_input_near_fi  — 输入能量占比 (%)
%   .energyRatio_response_near_fi — 响应能量占比 (%)
%   .naturalFrequencies — 回传模态频率
%   .modelType — 热流模型类型

if nargin < 3, options = struct(); end
if ~isfield(options,'deltaF_method'), options.deltaF_method = 'fraction'; end
if ~isfield(options,'deltaF_frac'),   options.deltaF_frac = 0.15; end
if ~isfield(options,'verbose'),       options.verbose = true; end

fn = modalParams.naturalFrequencies(:)';  % 行向量
xi = modalParams.dampingRatio;
nModes = length(fn);

%% ── 参数检查 ──────────────────────────────────────────────────
t  = signalData.t(:)';
dt = t(2) - t(1);
Fs = 1/dt;
N  = length(t);

% 频率分辨率
df = Fs / N;
if options.verbose
    fprintf('[computeFrequencyEnergy2D] Fs=%.2f Hz, N=%d, df=%.4f Hz\n', Fs, N, df);
end

% 检查 Nyquist
for i = 1:nModes
    if fn(i) > Fs/2
        warning('模态 f%d=%.3f Hz 超过 Nyquist 频率 %.3f Hz!', i, fn(i), Fs/2);
    end
end

% 检查频率分辨率 vs 模态间距
for i = 1:nModes-1
    if (fn(i+1) - fn(i)) < 3*df
        warning('模态 f%d=%.3f 和 f%d=%.3f 间距过小 (%.4f < 3·df=%.4f), 频带可能重叠',...
            i, fn(i), i+1, fn(i+1), fn(i+1)-fn(i), 3*df);
    end
end

%% ── 频带定义 ──────────────────────────────────────────────────
bandLo = zeros(1, nModes);
bandHi = zeros(1, nModes);
for i = 1:nModes
    switch options.deltaF_method
        case 'resolution'
            deltaF = 3 * df;
        case 'damping'
            deltaF = 2 * xi * fn(i);
        case 'fraction'
            deltaF = options.deltaF_frac * fn(i);
        otherwise
            deltaF = 0.15 * fn(i);
    end
    deltaF = max(deltaF, 2*df);  % 至少覆盖 2 个 FFT bin
    bandLo(i) = max(0.01, fn(i) - deltaF);
    bandHi(i) = min(Fs/2, fn(i) + deltaF);
end

%% ── FFT 函数 ──────────────────────────────────────────────────
    function [f_ax, spec] = computeSpectrum(signal, label)
        % 去趋势 + Hanning 窗 + 零填充到 8×
        sig = signal(:) - mean(signal);
        nFFT = max(4096, 2^nextpow2(length(sig)*4));
        win = hann(length(sig));
        Y = fft(sig .* win, nFFT);
        spec = abs(Y(1:floor(nFFT/2)+1)) / length(sig);
        spec(2:end-1) = 2 * spec(2:end-1);
        f_ax = Fs * (0:floor(nFFT/2))' / nFFT;
    end

    function E_band = bandEnergy(f_ax, spec, lo, hi)
        idx = f_ax >= lo & f_ax <= hi;
        if any(idx)
            E_band = trapz(f_ax(idx), spec(idx).^2);
        else
            E_band = 0;
        end
    end

%% ── 热流频谱 (如果提供) ──────────────────────────────────────
if isfield(signalData, 'q_heatFlux') && ~isempty(signalData.q_heatFlux)
    [f_ax, spec_q] = computeSpectrum(signalData.q_heatFlux, 'HeatFlux');
    E_total_q = trapz(f_ax, spec_q.^2);
    E_near_fi_q = zeros(1, nModes);
    for i = 1:nModes
        E_near_fi_q(i) = bandEnergy(f_ax, spec_q, bandLo(i), bandHi(i));
    end
    energyRatio_input = 100 * E_near_fi_q / max(E_total_q, 1e-20);
else
    f_ax = (0:floor(N/2))' * df;
    spec_q = [];
    E_total_q = NaN;
    E_near_fi_q = NaN(1, nModes);
    energyRatio_input = NaN(1, nModes);
end

%% ── 中心挠度频谱 ──────────────────────────────────────────────
if isfield(signalData, 'w_center') && ~isempty(signalData.w_center)
    [~, spec_wc] = computeSpectrum(signalData.w_center, 'w_center');
    E_total_wc = trapz(f_ax, spec_wc.^2);
    E_near_fi_wc = zeros(1, nModes);
    for i = 1:nModes
        E_near_fi_wc(i) = bandEnergy(f_ax, spec_wc, bandLo(i), bandHi(i));
    end
    energyRatio_response = 100 * E_near_fi_wc / max(E_total_wc, 1e-20);
else
    spec_wc = [];
    energyRatio_response = NaN(1, nModes);
end

%% ── 模态激发效率 (频域解析, 复用 daf_f_spectral) ────────────
% 这是 v20 频域分析的核心: 计算 |Q(ω_i)| 相对于 Step 的衰减
modalEfficiency = zeros(1, nModes);
if isfield(signalData, 'modelType')
    mt = signalData.modelType;
    for i = 1:nModes
        omega_i = 2 * pi * fn(i);
        tau_r_eff = 8.0;  % 默认 τr, TODO: 从 params 传入
        x_val = omega_i * tau_r_eff;
        modalEfficiency(i) = daf_f_spectral(x_val, mt, xi);
    end
end

%% ── 打包输出 ──────────────────────────────────────────────────
freqResult = struct();
freqResult.f_axis = f_ax;
freqResult.spectrum_q = spec_q;
freqResult.spectrum_wc = spec_wc;
freqResult.E_total_input = E_total_q;
freqResult.E_near_fi_input = E_near_fi_q;
freqResult.energyRatio_input_near_fi = energyRatio_input;
freqResult.energyRatio_response_near_fi = energyRatio_response;
freqResult.modalEfficiency = modalEfficiency;
freqResult.naturalFrequencies = fn;
freqResult.bandLo = bandLo;
freqResult.bandHi = bandHi;
freqResult.df = df;
freqResult.Fs = Fs;
freqResult.modelType = signalData.modelType;
freqResult.description = sprintf([...
    '2D Plate Frequency Energy Analysis\n',...
    '  fn = [%s] Hz\n',...
    '  Fs=%.2f Hz, df=%.4f Hz\n',...
    '  energyRatio_input_near_f1 = %.2f%%\n',...
    '  energyRatio_response_near_f1 = %.2f%%'],...
    num2str(fn,'%.3f '), Fs, df, energyRatio_input(1), energyRatio_response(1));

if options.verbose
    fprintf('  fn = [%s] Hz\n', num2str(fn,'%.3f '));
    fprintf('  energyRatio_input_near_f1  = %.2f%%\n', energyRatio_input(1));
    fprintf('  energyRatio_response_near_f1 = %.2f%%\n', energyRatio_response(1));
end
end

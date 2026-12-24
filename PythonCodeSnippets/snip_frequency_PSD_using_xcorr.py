import numpy as np
from scipy import signal

rng = np.random.default_rng(0)
N = 3000  # total number of signal samples
L = 4  # number of non-zero samples of h[n]
power_x = 600.0  # noise power in Watts
x = np.sqrt(power_x) * rng.standard_normal(N)  # Gaussian white noise
h = np.ones(L)  # FIR moving average filter impulse response
y = np.convolve(h, x)  # filtered signal y[n] = x[n] * h[n]

H = np.fft.fft(h, 4 * N)  # DTFT (sampled) of the impulse response
Sy_th = power_x * (np.abs(H) ** 2)  # theoretical PSD via sampling DTFT

M = 256  # maximum lag chosen as M < N
Ry_full = signal.correlate(y, y, mode="full") / len(y)  # biased autocorr
lags_full = signal.correlation_lags(len(y), len(y), mode="full")
mask = (lags_full >= -M) & (lags_full <= M)
Ry = Ry_full[mask]
lags = lags_full[mask]

Sy_corr = np.abs(np.fft.fft(Ry))  # PSD estimate via autocorrelation

print("len(Ry) =", len(Ry), "lag range =", (lags[0], lags[-1]))
print("Ry[0] =", Ry[M], "mean(Sy_th) =", np.mean(Sy_th), "mean(Sy_corr) =", np.mean(Sy_corr))

import numpy as np
from scipy import signal

rng = np.random.default_rng(0)
N = 3000  # número total de amostras do sinal
L = 4  # número de amostras não nulas de h[n]
power_x = 600.0  # potência do ruído em Watts
x = np.sqrt(power_x) * rng.standard_normal(N)  # Ruído branco gaussiano
h = np.ones(L)  # Resposta ao impulso do filtro FIR de média móvel
y = np.convolve(h, x)  # sinal filtrado y[n] = x[n] * h[n]

H = np.fft.fft(h, 4 * N)  # DTFT (amostrada) da resposta ao impulso
Sy_th = power_x * (np.abs(H) ** 2)  # PSD teórica via amostragem da DTFT

M = 256  # defasagem (lag) máxima escolhida como M < N
Ry_full = signal.correlate(y, y, mode="full") / len(y)  # autocorr polarizada
lags_full = signal.correlation_lags(len(y), len(y), mode="full")
mask = (lags_full >= -M) & (lags_full <= M)
Ry = Ry_full[mask]
lags = lags_full[mask]

Sy_corr = np.abs(np.fft.fft(Ry))  # Estimativa da PSD via autocorrelação

print("len(Ry) =", len(Ry), "lag range =", (lags[0], lags[-1]))
print("Ry[0] =", Ry[M], "mean(Sy_th) =", np.mean(Sy_th), "mean(Sy_corr) =", np.mean(Sy_corr))

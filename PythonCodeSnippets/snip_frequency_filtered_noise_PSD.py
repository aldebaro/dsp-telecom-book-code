import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import welch, windows

rng = np.random.default_rng(0)
N = 3000  # número total de amostras do sinal
L = 4  # número de amostras não nulas de h[n]
power_x = 600.0  # potência do ruído em Watts
x = np.sqrt(power_x) * rng.standard_normal(N)  # Ruído branco gaussiano
h = np.ones(L)  # pulso formatador com forma de onda quadrada
y = np.convolve(h, x)  # filtrar o sinal x com o filtro

Nfft = 256  # comprimento do segmento M e também dimensão da FFT
Fs = 2.0 * np.pi  # frequência de amostragem para PSD em tempo discreto
w, Sy_pwelch = welch(
    y,
    window=windows.hamming(Nfft),
    nperseg=Nfft,
    fs=Fs,
    detrend=False,
    return_onesided=False,
)
w = np.mod(w, Fs)
idx = np.argsort(w)
w, Sy_pwelch = w[idx], Sy_pwelch[idx]

H = np.fft.fft(h, 4 * N)  # DTFT (amostrada) da resposta ao impulso
Sy_th = power_x * (np.abs(H) ** 2)  # Expressão teórica da PSD

plt.figure()
plt.plot(w, 2.0 * np.pi * Sy_pwelch, label="Welch")  # escalar por 2*pi para PSD em tempo discreto
plt.plot(np.linspace(0.0, 2.0 * np.pi, len(H), endpoint=False), Sy_th, "r", label="Theoretical")
plt.xlabel("Angular frequency (rad)")
plt.ylabel("PSD")
plt.legend()
plt.show()

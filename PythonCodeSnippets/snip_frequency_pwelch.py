import numpy as np
from scipy.signal import welch, windows
import matplotlib.pyplot as plt

N = 3000  # número total de amostras do sinal
Nfft = 32  # comprimento do segmento M e também comprimento da FFT
Fs = 1  # largura de banda assumida para sinal em tempo discreto
power_x = 600  # potência do ruído em Watts

# Ruído branco gaussiano
x = np.sqrt(power_x) * np.random.randn(N)

# Parâmetro [] é porque no Matlab é núm. de amostras enquanto no Octave é porcentagem (%)
f, Sk = welch(x, window=windows.hamming(Nfft), nperseg=Nfft, fs=Fs, detrend=False, return_onesided=False)
f = np.mod(f, Fs)
idx = np.argsort(f)
f, Sk = f[idx], Sk[idx]

print("Periodogram standard deviation=", np.std(Sk))

# periodograma com Fs=1 é a PSD em tempo discreto
plt.plot(2 * np.pi * f, Sk)

# Valor teórico da PSD
plt.plot(2 * np.pi * f, power_x * np.ones_like(f), "r")
plt.show()

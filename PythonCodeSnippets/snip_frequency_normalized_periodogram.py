import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram
from scipy.signal.windows import boxcar

N = 1024
A = 10
x = A * np.cos(2 * np.pi / 64 * np.arange(N))  # gerar cosseno
Fs = 8000  # frequência de amostragem em Hz
rectWindow = boxcar(N)  # janela retangular
f, P = periodogram(x, window=rectWindow, nfft=N, fs=Fs, detrend=False)  # periodograma
df = Fs / N  # Largura do bin da FFT a ser usada no cálculo de potência
Power = np.sum(P) * df  # calcular a potência média
print("Power:", Power)
plt.plot(f / 1000, 10 * np.log10(P))  # converter para dBW/Hz
plt.grid()
plt.show()

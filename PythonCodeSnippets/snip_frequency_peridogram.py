import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 1024
A = 10
x = A * np.cos(2 * np.pi / 64 * np.arange(N))  # gerar cosseno
dw = 2 * np.pi / N  # Largura do bin da FFT

# Primeira alternativa: usar a definição
S = np.abs(np.fft.fft(x)) ** 2 / N  # Periodograma (|FFT{x}|^2)/N
Power = 1 / (2 * np.pi) * (np.sum(S) * dw)  # Alternativa: potência a partir da PSD

w, P = periodogram(x, fs=2*np.pi, scaling='spectrum')  # Usa a função periodogram
Power2 = sum(P)*dw # calcular novamente, para comparar com Power

# escala linear, depois dB x w:
plt.figure()
plt.subplot(211)
plt.plot(P)
plt.ylabel('S[k]')  
plt.subplot(212)
plt.plot(w, 10 * np.log10(P))
plt.ylabel('S[k] (dB)')
plt.xlabel('k')
plt.show()
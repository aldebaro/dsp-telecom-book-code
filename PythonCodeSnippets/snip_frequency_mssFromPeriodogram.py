import numpy as np
from scipy.fft import fft

N = 1024  # número N de amostras
n = np.arange(N)
A = 10
x = A * np.cos((2 * np.pi / 64) * n)  # gerar cosseno com período 64
Sms = np.abs(fft(x) / N) ** 2  # Espectro MS |DTFS{x}|^2
BW = 1  # a largura de banda assumida é 1 Hz
S = np.abs(fft(x)) ** 2 / (BW * N)  # Periodograma (|FFT{x}|^2)/(BW * N)
Sms2 = BW * S / N  # Exemplo de obtenção do espectro MS a partir do periodograma
Power = np.sum(Sms)  # Obtendo potência a partir do espectro MS
Power2 = np.sum(S) * BW / N  # Obtendo potência a partir do periodograma

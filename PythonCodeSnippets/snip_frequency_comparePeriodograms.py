import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 1024
n = np.arange(N)  # Vetor coluna no MATLAB, mas o numpy não faz distinção
A = 10
x = A * np.cos((2 * np.pi / 64) * n)  # Gera cosseno com período 64

BW = 2 * np.pi  # Largura de banda assumida
S = np.abs(np.fft.fft(x)) ** 2 / (BW * N)  # Periodograma

# Evita preenchimento com zeros (zero-padding) no periodograma:
Nfft = N
f, H = periodogram(x, fs=BW, nfft=Nfft, scaling="density")

Power = np.sum(H) * BW / N  # Potência a partir do periodograma unilateral
Power2 = np.sum(S) * BW / N  # Potência a partir do periodograma bilateral

# Conversão de bilateral para unilateral:
Sunilateral = np.concatenate(([S[0]], 2 * S[1 : N // 2], [S[N // 2]]))

print(f"Power from unilateral periodogram: {Power}")
print(f"Power from bilateral periodogram: {Power2}")

# Comparação de periodogramas
plt.plot(f, H, "-o", label="Periodogram")
plt.plot(f, Sunilateral, "-x", label="Bilateral to Unilateral Conversion")
plt.legend()
plt.show()

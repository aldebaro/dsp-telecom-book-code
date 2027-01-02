import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 300  # número de amostras e tamanho da FFT
power_x = 600  # potência de ruído desejada em Watts
Fs = 1  # frequência de amostragem = BW = 1 Hertz

# Ruído branco gaussiano
x = np.sqrt(power_x) * np.random.randn(N)

# Potência real obtida
actual_power = np.mean(x**2)
print(f'The actual obtained power: {actual_power}')

# Periodograma (bilateral, janela retangular)
F, Sk = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, return_onesided=False)
F = np.mod(F, Fs)

# Plotar periodograma
plt.subplot(211)
plt.plot(2 * np.pi * F, Sk)

# PSD teórica
Sx_th = power_x * np.ones(len(F))

# Média de Sk (coincide com actual_power)
print(f'Mean of Sk: {np.mean(Sk)}')

# Desvio padrão do periodograma
print(f'Periodogram standard deviation: {np.std(Sk)}')

# Plotar a PSD teórica
plt.plot(2 * np.pi * F, Sx_th, 'r:', linewidth=3)
plt.xlabel('Angular frequency (rad)')
plt.ylabel('PSD (W/DHz)')
plt.show()

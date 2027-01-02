import numpy as np
import matplotlib.pyplot as plt

power = 8  # Watts
N = 10000  # número de amostras
x = np.sqrt(power) * np.random.randn(N)  # sinal de ruído branco
Fs = 40
maxLag = 100  # defasagem (lag) máxima

# Autocorrelação enviesada
R = np.correlate(x, x, mode='full') / N  # dividir por N para autocorrelação polarizada
l = np.arange(-maxLag, maxLag + 1)  # valores de defasagem (lag) correspondentes a R

# Plotagem
center = int((len(R) - 1) / 2)
plt.stem(l, R[center - maxLag:center + maxLag + 1])  # Ajustar a indexação aqui
plt.xlabel('lag l')
plt.ylabel('autocorrelation R[l]')
plt.show()

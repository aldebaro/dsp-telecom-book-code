import matplotlib.pyplot as plt
import numpy as np

D = np.array([13, 126, 3, 34, 254])  # sinal como 8 bits sem sinal [0, 255]
n = np.arange(5)  # instantes de amostragem no domínio digital
Fs = 8000  # frequência de amostragem
delta = 0.78e-3  # tamanho do passo em Volts
A = (D - 128) * delta  # subtrai offset=128 e normaliza por delta
Ts = 1 / Fs  # intervalo de amostragem em segundos
time = n * Ts  # normalizar a abscissa

plt.stem(time, A)  # comparar com stem(n,D)
plt.xlabel('time (s)')
plt.ylabel('amplitude (V)')
plt.show()

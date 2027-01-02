import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import butter, convolve, lfilter

# Sinal de entrada a ser filtrado, em Volts
x = np.concatenate((np.arange(1, 21), np.arange(20, 0, -1)))
B, A = butter(8, 0.3)  # Filtro IIR

# Calcula a resposta ao impulso do filtro
impulse = np.zeros(50)
impulse[0] = 1
h = lfilter(B, A, impulse)  # truncar h[n] usando 50 amostras
y = convolve(x, h, mode="full")  # convolução y=x*h

# Força x e y a serem vetores coluna
x = x[:, np.newaxis]
y = y[:, np.newaxis]

meanGroupDelay = 5  # "melhor" atraso estimado do filtro
y = y[meanGroupDelay:]  # compensar o atraso do filtro
y = y[: len(x)]  # eliminar a cauda da convolução
mse = np.mean((x - y) ** 2)  # calcular o erro quadrático médio

# Estimar a relação sinal/ruído
SNR = 10 * np.log10(np.mean(x.astype(float) ** 2) / mse.astype(float))

# Plotar a entrada, a saída e o erro
plt.stem(np.arange(len(x)), x, linefmt="b-", markerfmt="bo", basefmt=" ")
plt.stem(np.arange(len(y)), y, linefmt="r-", markerfmt="ro", basefmt=" ")
plt.stem(np.arange(len(y)), x - y, linefmt="k-", markerfmt="ko", basefmt=" ")
plt.show()

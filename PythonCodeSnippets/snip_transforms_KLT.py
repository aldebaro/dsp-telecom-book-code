import numpy as np
from numpy.random import default_rng
import matplotlib.pyplot as plt

rng = default_rng()  # Gerador de números aleatórios
N = 100# Número de vetores
K = 4# Dimensão do vetor
line = np.arange(N * K) + 1  # Linha reta
noisePower = 2 # Potência do ruído em Watts

temp = np.transpose(np.reshape(line, (K, N), order="F"))  # Sinal em blocos
x = temp + np.sqrt(noisePower) * rng.standard_normal(temp.shape) # Adicionar ruído (AWGN)

z = np.transpose(x)
plt.plot(z.ravel(order="F"))  # Preparar para o gráfico
plt.show()

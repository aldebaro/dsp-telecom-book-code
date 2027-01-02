import numpy as np
from scipy.linalg import toeplitz
from scipy.signal import convolve
import matplotlib.pyplot as plt

x = np.arange(1, 1001)  # sinal de entrada (eventualmente longo)
h = np.ones(3)  # amostras não nulas da resposta ao impulso de comprimento finito
Nh = len(h)  # número de amostras não nulas da resposta ao impulso
Nb = 5  # comprimento do bloco (segmento)
Nbout = Nb + Nh - 1  # número de amostras na saída de cada bloco
Nx = len(x)  # número de amostras de entrada

# resposta ao impulso em notação matricial
hmatrix = toeplitz(np.concatenate([h, np.zeros(Nb - 1)]), np.zeros(Nb))

y = np.zeros(Nh + Nx - 1)  # pré-alocar espaço para a saída da convolução

for beginNdx in range(0, Nx, Nb):  # laço sobre todos os blocos
    endIndex = beginNdx + Nb  # índice final do bloco atual
    xblock = x[beginNdx:endIndex]  # amostras do bloco
    yblock = hmatrix @ xblock  # realiza a convolução para este bloco
    y[beginNdx:beginNdx + Nbout] += yblock  # adicionar resultado parcial

# comparar o erro com o resultado de conv
plt.plot(y - convolve(x, h, mode='full'))
plt.show()  
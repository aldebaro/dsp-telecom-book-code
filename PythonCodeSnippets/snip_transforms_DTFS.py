import numpy as np
from numpy.fft import fft
from lasse.transforms.dft import ak_fftmtx

N = 12# Período em amostras
n = np.arange(N)  # Vetor coluna representando a abscissa
Vp = 10
x = Vp * np.cos(np.pi / 6 * n + np.pi / 3)# Cosseno com amplitude de 10 V
X = (1 / N) * fft(x)# Calcular a DFT e normalizar para obter a DTFS
A = ak_fftmtx(N, 2)[0]# Matriz DFT com a normalização da DTFS
X2 = np.dot(A, x)# Calcula a DTFS por meio da matriz DFT normalizada


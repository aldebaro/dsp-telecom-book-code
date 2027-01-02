import numpy as np
from numpy.fft import fft

N = 32  # Número de pontos da DFT

n = np.arange(N)  # Abscissa para gerar o sinal abaixo
x = (
    2
    + 3 * np.cos(2 * np.pi * 6 / 32 * n)
    + 8 * np.sin(2 * np.pi * 12 / 32 * n)
    - +4 * np.cos(2 * np.pi * 7 / 32 * n)
    + 6 * np.sin(2 * np.pi * 7 / 32 * n)
)
X = fft(x) / N  # Calcular o espectro DTFS via DFT

X[abs(X) < 1e-12] = 0  # Mascara erros numéricos

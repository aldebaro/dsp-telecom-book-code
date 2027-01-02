import numpy as np
from numpy.fft import fft

# Definir durações e k
N = 10
N1 = 5
k = np.arange(N)
            
# Obter a DTFS diretamente
Xk = (
    (1 / N)
    * (np.sin(k * N1 * np.pi / N) / np.sin(k * np.pi / N))
    * np.exp(-1j * k * np.pi / N * (N1 - 1))
)
Xk[0] = N1 / N  # Eliminar o NaN (not a number) em Xk[0]

# Segunda alternativa, via DFT. Gerar x[n]:
xn = np.concatenate((np.ones(N1), np.zeros(N - N1)))  # Um único período de x[n]
Xk2 = fft(xn) / N  # DTFS via DFT, Xk2 é igual a Xk

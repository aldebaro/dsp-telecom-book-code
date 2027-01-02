import numpy as np
from scipy.signal import lfilter
from spectrum import aryule

N = 100
x = np.random.randn(N)  # WGN com média zero e variância unitária
y = lfilter([4], [1, 0.5, 0.98], x)  # realização de um processo AR(2)

Py = np.mean(y**2)  # potência do sinal

A, Perror, _ = aryule(y, 2)  # estimar o filtro via LPC

# resposta ao impulso de 1/A(z)
z = lfilter([1], A, np.concatenate(([1], np.zeros(499))))

Eh = np.sum(z**2)  # energia da resposta ao impulso

print("Py = ", Py)
print("A = ", A)
print("Perror = ", Perror)
print("Eh = ", Eh)
print(Py - (Perror * Eh))

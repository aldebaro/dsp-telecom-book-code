import numpy as np
from scipy import signal

Gs = 20 * np.log10(0.01)
Gp = 20 * np.log10(0.95)
Wp = 1 / 4
Ws = 2 / 3

# Nota: SciPy buttord seleciona Wc para corresponder exatamente à borda da banda passante Wp,
# enquanto o buttord do MATLAB seleciona Wc para coincidir com a borda da banda de rejeição Ws.
n, Wc = signal.buttord(Wp, Ws, -Gp, -Gs)
b, a = signal.butter(n, Wc)

print(f"n = {n}")
print(f"Wc = {Wc}")
print("b =", b)
print("a =", a)

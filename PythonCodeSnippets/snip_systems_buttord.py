import numpy as np
from scipy import signal

Gs = 20 * np.log10(0.01)
Gp = 20 * np.log10(0.95)
Wp = 1 / 4
Ws = 2 / 3

# Note: SciPy buttord selects Wc to match the passband edge Wp exactly,
# whereas MATLAB buttord selects Wc to match the stopband edge Ws.
n, Wc = signal.buttord(Wp, Ws, -Gp, -Gs)
b, a = signal.butter(n, Wc)

print(f"n = {n}")
print(f"Wc = {Wc}")
print("b =", b)
print("a =", a)

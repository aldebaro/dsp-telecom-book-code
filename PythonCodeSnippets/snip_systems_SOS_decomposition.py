import numpy as np
from scipy import signal

B = np.array([0.6, 0.1, 2.3, 4.5])  # numerador
A = np.array([1, -1.2, 0.4, 5.2, 1.1])  # denominador

z, p, k = signal.tf2zpk(B, A)  # converter para zero-polo
sos = signal.zpk2sos(z, p, k)  # para SOS

print("Zeros:", z)
print("Poles:", p)
print("Gain:", k)
print("Second-Order Sections:", sos)

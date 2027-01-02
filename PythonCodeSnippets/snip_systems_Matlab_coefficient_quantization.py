import numpy as np
from scipy import signal
import matplotlib.pyplot as plt

bi = 7  # número de bits para a parte inteira
bf = 8  # número de bits para a parte decimal
b = bi + bf + 1  # número total de bits, incluindo o bit de sinal
signed = 1  # use números com sinal (isto é, não "unsigned")

Bq = np.around(B, decimals=bf)  # quantizar coeficientes de B(z) usando Q7.8
Aq = np.around(A, decimals=bf)  # quantizar coeficientes de A(z) usando Q7.8

# Obter os polos e zeros
zeros, poles, _ = signal.tf2zpk(Bq, Aq)

# Plotar os polos e zeros
plt.figure()
plt.plot(np.real(zeros), np.imag(zeros), "o")
plt.plot(np.real(poles), np.imag(poles), "x")

# Adicionar um círculo unitário para referência
unit_circle = plt.Circle((0, 0), 1, color="black", fill=False)
plt.gca().add_artist(unit_circle)

plt.title("Poles and Zeros")
plt.xlabel("Real")
plt.ylabel("Imaginary")
plt.axis("equal")
plt.grid()
plt.show()

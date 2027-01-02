import numpy as np

# Definir os polos complexos
p1 = -300 + 1j * 4000
p2 = -300 - 1j * 4000

# Converter os polos em um polinômio A(s)
A = np.poly([p1, p2])

# Calcula a frequência natural e o fator de amortecimento
omega_n = np.sqrt(A[2])
alpha = A[1] / 2

# Calcula o fator Q
Q = omega_n / (2 * alpha)

# Imprimir o fator Q
print(Q)
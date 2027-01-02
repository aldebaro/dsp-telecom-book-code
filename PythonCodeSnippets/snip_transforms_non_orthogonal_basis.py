import numpy as np
from numpy.linalg import inv

# Não ortogonal
i = np.transpose([[1, 1]])
j = np.transpose([[0, 1]])  

x = 3 * i + 2 * j  # Criar um vetor arbitrário x para ser analisado
A = np.concatenate((i, j), axis=1)# Organizar vetores da base como uma matriz

temp = np.dot(inv(A), x)
# Coeficientes
alpha = temp[0]
beta = temp[1]

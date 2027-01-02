import numpy as np
from scipy.linalg import toeplitz

Nx = 10  # número de amostras da sequência de treinamento de entrada
x = np.random.randn(Nx, 1)  # sinal de entrada arbitrário, como um vetor coluna

# canal arbitrário, também como um vetor coluna
h = np.array([1, 0.4, 0.3, -0.2, 0.1]).reshape(-1, 1)

# preparar para convolução como matriz
first_col = np.r_[x.flatten(), np.zeros(len(h) - 1)]
first_row = np.r_[x[0], np.zeros(len(h) - 1)]
X = toeplitz(first_col, first_row)

y = np.dot(X, h)  # passa o sinal de entrada pelo canal
y = y + 0.3 * np.random.randn(*y.shape)  # adicionar algum ruído aleatório

# Estimativa LS via pseudoinversa de M-P usando pinv
h_est = np.dot(np.linalg.pinv(X), y)

# estimativa LS alternativa via pseudoinversa de M-P
h_est2 = np.dot(np.dot(np.linalg.inv(np.dot(X.T, X)), X.T), y)

# erro quadrático médio com pinv
MSE = np.mean(np.abs(h - h_est) ** 2)

# erro quadrático médio via propriedade
MSE2 = np.mean(np.abs(h - h_est2) ** 2)

# MSE normalizado em dB
NMSE = 10 * np.log10(MSE / np.mean(np.abs(h) ** 2))

print("MSE = ", MSE)
print("MSE2 = ", MSE2)
print("NMSE = ", NMSE)

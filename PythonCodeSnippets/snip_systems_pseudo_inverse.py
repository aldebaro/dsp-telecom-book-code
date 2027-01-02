import numpy as np
from numpy.linalg import LinAlgError, matrix_rank, inv
from scipy.linalg import pinv

# Escolhe o caso abaixo
test = 3

if test == 1:  # m > n (sobredeterminado/alto) e colunas linearmente indep.
    X = np.matrix(
        [[1, 2, 3], [-4 + 1j, -5 + 1j, -6 + 1j], [1, 0, 0], [0, 1, 0]]
    )
elif test == 2:  # n > m (subdeterminado/largo) e linhas linearmente independentes
    X = np.matrix([[1, 2, 3], [-4 + 1j, -5 + 1j, -6 + 1j]])
elif test == 3:  # nem as linhas nem as colunas de X são linearmente independentes
    X = np.matrix(
        [[1, 2, 3, 3], [2, 4, 6, 6], [-4 + 1j, -5 + 1j, -6 + 1j, -12 + 3 * 1j]]
    )

# Pseudoinversa via decomposição SVD
Xp_svd = pinv(X)
# Pseudoinversa quando as colunas são linearmente independentes
Xp_over = inv(X.H @ X) @ X.H

# Pseudoinversa quando as linhas são linearmente independentes
try:
    Xp_under = X.H @ inv(X @ X.H)
except LinAlgError:
    Xp_under = np.full(X.H.shape, np.nan)

print(matrix_rank(X.H @ X))  # X.H @ X é quadrada, mas pode não ter posto completo
print(matrix_rank(X @ X.H))  # X @ X.H é quadrada, mas pode não ter posto completo
Xhermitian = X.H @ X @ pinv(X)  # igual a X.H (esta propriedade é sempre válida)
Xhermitian2 = pinv(X) @ X @ X.H  # igual a X.H (a propriedade em si é válida)
maxError_over = np.max(np.abs(Xp_svd - Xp_over))  # para subdeterminado
maxError_under = np.max(np.abs(Xp_svd - Xp_under))  # erro para sobredeterminado

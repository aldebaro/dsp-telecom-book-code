import numpy as np
from scipy.fft import dct


def ak_dctmtx(N):
    """Calcula as matrizes DCT-II unitárias A (direta) e Ainverse (inversa)."""
    Ainverse = np.zeros((N, N), dtype=float)  # pré-aloca espaço em memória
    scaling_factor = np.sqrt(2.0 / N)  # fazer os vetores de base terem norma unitária
    for n in range(N):
        for k in range(N):
            Ainverse[n, k] = scaling_factor * np.cos(
                (np.pi * (2 * n + 1) * k) / (2.0 * N)
            )
    Ainverse[:, 0] = Ainverse[:, 0] / np.sqrt(2.0)  # escala para k=0
    # Transformada unitária: a transformada direta é a transposta da inversa
    A = Ainverse.T  # a matriz é real, então a transposta é hermitiana
    return A, Ainverse


if __name__ == "__main__":
    N = 4
    A, Ainverse = ak_dctmtx(N)
    x = np.array([1.0, 2.0, 3.0, 4.0])
    X_mtx = A @ x
    X_scipy = dct(x, type=2, norm="ortho")
    ortho_err = np.max(np.abs(A @ A.T - np.eye(N)))
    dct_err = np.max(np.abs(X_mtx - X_scipy))
    print("A @ x =", X_mtx)
    print("max(|A @ A.T - I|) =", ortho_err)
    print("max(|A @ x - dct(x, norm='ortho')|) =", dct_err)
    assert ortho_err < 1e-14
    assert dct_err < 1e-14

import numpy as np


def convolution(x: np.ndarray, h: np.ndarray) -> np.ndarray:
    """Convolução entre as sequências x e h usando propriedades LIT."""
    Nx = len(x)              # número de amostras em x
    Nh = len(h)              # número de amostras em h
    N = Nx + Nh - 1          # número de amostras na saída y
    y = np.zeros(N)          # pré-alocar espaço para y[n]
    for k in range(Nx):
        # criar índices n = k, k+1, ..., k+Nh-1 para imitar h[n-k]
        n_range_with_delay_k = np.arange(k, k + Nh)
        # adicionar a contribuição de x[k] * h[n-k] a y[n]
        y[n_range_with_delay_k] += x[k] * h  # y[n] += x[k] h[n-k]
    return y


if __name__ == "__main__":  # Exemplo de uso
    x = np.array([2, -3, 4])
    h = np.array([-2, 1, 2])
    y = convolution(x, h)
    print("x =", x), print("h =", h), print("y =", y)

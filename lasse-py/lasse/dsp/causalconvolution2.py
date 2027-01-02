import numpy as np


def causal_convolution2(x: np.ndarray, h: np.ndarray) -> np.ndarray:
    """ Convolução assumindo sequências causais de comprimento finito."""
    Nx = len(x)              # número de amostras em x
    Nh = len(h)              # número de amostras em h
    N = Nx + Nh - 1          # número de amostras na saída y
    y = list()        # inicializa uma lista vazia para armazenar a convolução
    for n in range(N):
        # determina a faixa válida de k para cada valor de n
        kmin = max(0, n - (Nx - 1))
        kmax = min(Nh - 1, n)
        acc = 0  # variável acumuladora para calcular y[n]
        for k in range(kmin, kmax + 1):
            acc += h[k] * x[n - k]
        y.append(acc)  # adiciona o valor calculado de y[n] ao final da lista y
    return np.array(y)


if __name__ == "__main__":  # Exemplo de uso
    x = np.array([2, -3, 4, 5, 1])
    h = np.array([-2, 1])
    y = causal_convolution2(x, h)
    print("x =", x), print("h =", h), print("y =", y)

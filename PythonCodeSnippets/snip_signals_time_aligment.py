import matplotlib.pyplot as plt
import numpy as np
import scipy.signal as sp
from typing import Tuple


def delete_samples(L: sp.correlation_lags, x: np.ndarray,
                   y: np.ndarray) -> Tuple[np.ndarray]:
    # Remove os L primeiros itens de dois arrays de sinal 1D
    return (x[L:], y) if L > 0 else (x, y[-L:])


def set_same_length(x: np.ndarray, y: np.ndarray) -> np.ndarray:
    # Calcula o comprimento mínimo entre dois arrays de sinais 1D
    # e retornar ambos com o mesmo tamanho
    min_length = min(len(x), len(y))
    return x[:min_length], y[:min_length]


def main():
    # Sinais
    x = np.array([1, -2, 3, 4, 5, -1])
    y = np.array([3, 1, -2, -2, 1, -4, -3, -5, -10])

    # Calcula a correlação cruzada e o array de defasagens (lags)
    c = sp.correlate(x, y)
    lags = sp.correlation_lags(len(x), len(y))

    # Encontrar a posição da defasagem (lag) máxima
    index_max = max(range(len(c)), key=np.abs(c).__getitem__)
    L = lags[index_max]

    # Reorganiza os tamanhos dos sinais com base na defasagem (lag) máxima
    x, y = delete_samples(L=L, x=x, y=y)
    x, y = set_same_length(x=x, y=y)

    # Plotar resultados
    plt.plot(np.array(x - y))
    plt.title("Error between aligned x and y")
    plt.show()


if __name__ == "__main__":
    main()


import numpy as np


def ak_quantizer(x, delta, b):
    """Quantizador uniforme bipolar com degrau central (mid-tread) e saturação em complemento de dois.

    Aloca 2^(b-1) níveis para valores negativos, um nível para zero,
    e 2^(b-1) - 1 níveis para valores positivos.
    Retorna (x_q, x_i), onde x_i são os níveis inteiros e x_q = x_i * delta.
    """
    x_arr = np.asarray(x, dtype=float)
    x_i = np.round(x_arr / delta)  # nível inteiro mais próximo
    max_level = 2 ** (b - 1) - 1
    min_level = -(2 ** (b - 1))
    x_i = np.clip(x_i, min_level, max_level)
    x_q = x_i * delta  # saída quantizada e decodificada
    return x_q, x_i


if __name__ == "__main__":
    delta = 0.5
    b = 3
    x = np.arange(-5.0, 4.01, 0.01)
    x_q, x_i = ak_quantizer(x, delta, b)
    print("Integer level range:", int(np.min(x_i)), "to", int(np.max(x_i)))
    print("Quantized value range:", float(np.min(x_q)), "to", float(np.max(x_q)))
    assert int(np.min(x_i)) == -4 and int(np.max(x_i)) == 3
    assert np.isclose(np.min(x_q), -2.0) and np.isclose(np.max(x_q), 1.5)

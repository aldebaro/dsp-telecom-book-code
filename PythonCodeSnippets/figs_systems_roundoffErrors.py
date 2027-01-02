import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import butter, lfilter


def fi_quantize(val, total_bits, frac_bits, signed=True):
    """Quantizar val para ponto fixo com/sem sinal (Mais próximo, Saturar)."""
    step = 2.0 ** (-frac_bits)
    if signed:
        min_val = -(2 ** (total_bits - 1)) * step
        max_val = ((2 ** (total_bits - 1)) - 1) * step
    else:
        min_val = 0.0
        max_val = ((2 ** total_bits) - 1) * step
    arr = np.asarray(val, dtype=np.float64)
    q = np.floor(arr / step + 0.5) * step
    q = np.clip(q, min_val, max_val)
    if np.ndim(val) == 0:
        return float(q)
    return q


def myFilter(Bq, Aq, xn, yn, out_bits=None, acc_bits=None):
    """Filtro na Forma Direta I começando em n = N (pulando o transitório inicial)."""
    M = len(Bq) - 1
    N = len(Aq) - 1
    yn = np.array(yn, dtype=np.float64, copy=True)
    for n in range(N, len(xn)):
        acc = 0.0
        for i in range(M + 1):
            acc = acc + Bq[i] * xn[n - i]
            if acc_bits is not None:
                acc = fi_quantize(acc, acc_bits[0], acc_bits[1])
        for i in range(1, N + 1):
            acc = acc - Aq[i] * yn[n - i]
            if acc_bits is not None:
                acc = fi_quantize(acc, acc_bits[0], acc_bits[1])
        if out_bits is not None:
            yn[n] = fi_quantize(acc, out_bits[0], out_bits[1])
        else:
            yn[n] = acc
    return yn


def figs_systems_roundoffErrors(x=None):
    """Compara a filtragem em ponto fixo Q2.3 com a filtragem em precisão dupla."""
    N = 30  # número de amostras
    if x is None:
        rng = np.random.default_rng(0)
        x = 7.0 * rng.standard_normal(N)
    else:
        x = np.asarray(x, dtype=np.float64).ravel()
    y = np.zeros_like(x)
    M = 4  # ordem do filtro
    B, A = butter(M, 0.3)

    bi = 2  # número de bits para a parte inteira
    bf = 3  # número de bits para a parte fracionária
    b = bi + bf + 1  # número total de bits, incluindo o bit de sinal (Q2.3)

    xf = fi_quantize(x, b, bf)
    yf = fi_quantize(y, b, bf)
    Bq = fi_quantize(B, b, bf)
    Aq = fi_quantize(A, b, bf)
    if np.sum(np.abs(Bq)) == 0 or np.sum(np.abs(Aq)) == 0:
        raise ValueError("Quantized filter has B(z) or A(z) only with zero values!")

    # 1) Tudo quantizado: operandos Q2.3 e acumulador Q4.7 (2*b=12, 2*bf+1=7)
    yq_my = myFilter(Bq, Aq, xf, yf, out_bits=(b, bf), acc_bits=(2 * b, 2 * bf + 1))
    # 2) Sem quantização, usando myFilter em precisão dupla
    y_my = myFilter(B, A, x, y)
    # 3) Sem quantização, usando lfilter do SciPy
    y_scipy = lfilter(B, A, x)
    return yq_my, y_my, y_scipy


if __name__ == "__main__":
    yq_my, y_my, y_scipy = figs_systems_roundoffErrors()
    M = 4
    # y_my começa com yn[:M] = 0, portanto difere de lfilter durante o transitório,
    # então converge conforme o transitório IIR decai.
    tail_diff = float(np.abs(y_my[-1] - y_scipy[-1]))
    print(f"Tail |y_my[-1] - y_scipy[-1]| = {tail_diff:.3e}")
    assert tail_diff < 1e-2

    n = np.arange(len(y_my))
    plt.figure()
    plt.plot(n, yq_my, linewidth=3, label="Quantized (myFilter)")
    plt.plot(n, y_my, "r-o", label="Not quant. (myFilter)")
    plt.plot(n, y_scipy, "k-x", label="Not quant. (SciPy lfilter)")
    plt.legend()
    plt.xlabel("n")
    plt.ylabel("Filter outputs y[n]")
    plt.tight_layout()
    plt.show()

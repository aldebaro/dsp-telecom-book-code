'''
Este módulo implementa filtragem IIR em ponto fixo e quantização de coeficientes de filtros.
Inclui funções para:
- Quantizar os coeficientes do filtro e o sinal de entrada para representação em ponto fixo.
- Aplicar o filtro IIR em ponto fixo a um sinal de entrada.
- Comparar as respostas em frequência de filtros não quantizados e quantizados.
'''

import numpy as np
import numpy.typing as npt
from scipy.signal import butter, lfilter, freqz
import matplotlib.pyplot as plt
from typing import Literal

from lasse.dsp.fixed_point_quantization import fixed_point_conversion, quantize_array


def saturate_int16(x: float | int | np.integer | np.floating) -> np.int16:
    """Limita um valor numérico ao intervalo de int16 com sinal e retorna int16."""
    return np.int16(np.clip(x, -32768, 32767))


def saturate_int8(x: float | int | np.integer | np.floating) -> np.int8:
    """Limita um valor numérico ao intervalo de int8 com sinal e retorna int8."""
    return np.int8(np.clip(x, -128, 127))


def int8_fixed_to_float(x_i: npt.ArrayLike, frac_bits: int) -> npt.NDArray[np.float64]:
    """
    Converter a representação de ponto fixo int8 com sinal de volta para float.
    """
    return np.asarray(x_i, dtype=np.float64) / (2 ** frac_bits)


def compare_frequency_responses(
        B: npt.ArrayLike,
        A: npt.ArrayLike,
        Bq: npt.ArrayLike,
        Aq: npt.ArrayLike,
        worN: int = 1024) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """
    Comparar as respostas em frequência de filtros IIR não quantizados e quantizados.

    B, A   : numerador e denominador não quantizados
    Bq, Aq : numerador e denominador quantizados
    worN   : número de amostras de frequência
    """

    w, H = freqz(B, A, worN=worN)
    _, Hq = freqz(Bq, Aq, worN=worN)

    f = w / np.pi  # frequência normalizada, onde 1 corresponde a Nyquist

    mag_db = 20 * np.log10(np.maximum(np.abs(H), 1e-12))
    magq_db = 20 * np.log10(np.maximum(np.abs(Hq), 1e-12))

    phase = np.unwrap(np.angle(H))
    phaseq = np.unwrap(np.angle(Hq))

    plt.figure()
    plt.plot(f, mag_db, label="Unquantized")
    plt.plot(f, magq_db, "--", label="Quantized")
    plt.xlabel(r"Normalized frequency $\omega/\pi$")
    plt.ylabel("Magnitude (dB)")
    plt.title("Magnitude response")
    plt.grid(True)
    plt.legend()

    plt.figure()
    plt.plot(f, phase, label="Unquantized")
    plt.plot(f, phaseq, "--", label="Quantized")
    plt.xlabel(r"Normalized frequency $\omega/\pi$")
    plt.ylabel("Phase (rad)")
    plt.title("Phase response")
    plt.grid(True)
    plt.legend()

    plt.figure()
    plt.plot(f, magq_db - mag_db)
    plt.xlabel(r"Normalized frequency $\omega/\pi$")
    plt.ylabel("Magnitude error (dB)")
    plt.title("Quantization error in magnitude response")
    plt.grid(True)

    plt.show()

    return w, H, Hq


def apply_fixed_point_filter(
        B: npt.ArrayLike,
        A: npt.ArrayLike,
        x: npt.ArrayLike,
        total_bits: int = 8,
        frac_bits: int = 3,
        acc_bits: int = 16,
        acc_frac_bits: int = 6,
        mode: Literal["floor", "round", "trunc"] = "round") -> np.ndarray:
    '''
    Aplica um filtro IIR em ponto fixo ao sinal de entrada x usando os coeficientes
    quantizados B e A.
    Assume um acumulador com acc_bits bits totais e acc_frac_bits
    bits fracionários para evitar overflow durante cálculos intermediários.
    '''

    M = len(B) - 1
    N = len(A) - 1

    y = np.zeros_like(x)

    for n in range(0, len(x)):
        acc = 0.0

        for i in range(M + 1):
            if n - i >= 0:
                acc += B[i] * x[n - i]
                _, _, acc = fixed_point_conversion(
                    acc, acc_bits, acc_frac_bits, mode="round")

        for i in range(1, N + 1):
            if n - i >= 0:
                acc -= A[i] * y[n - i]
                _, _, acc = fixed_point_conversion(
                    acc, acc_bits, acc_frac_bits, mode="round")

        _, _, y[n] = fixed_point_conversion(
            acc, total_bits, frac_bits, mode="round")

    return y


def apply_fixed_point_filter_int8(
        B: npt.ArrayLike,
        A: npt.ArrayLike,
        x: npt.ArrayLike,
        frac_bits: int = 3,
        mode: Literal["floor", "round", "trunc"] = "round"
) -> tuple[
        npt.NDArray[np.float64],
        npt.NDArray[np.int8],
        np.ndarray,
        np.ndarray,
        np.ndarray]:
    """
    Filtro IIR em ponto fixo usando:
      - int8 para x, B, A e y
      - int16 para o acumulador

    Todas as multiplicações geram Q(2*frac_bits).
    Antes de armazenar y[n] como int8, o acumulador é deslocado à direita por frac_bits.
    """
    # quantizar coeficientes do filtro para representação em ponto fixo int8
    B_q, B_i = quantize_array(B, 8, frac_bits, mode=mode)
    A_q, A_i = quantize_array(A, 8, frac_bits, mode=mode)
    # quantizar sinal de entrada para representação em ponto fixo int8
    x_q, x_i = quantize_array(x, 8, frac_bits, mode=mode)

    M = len(B_i) - 1
    N = len(A_i) - 1

    y_i = np.zeros(len(x_i), dtype=np.int8)

    for n in range(len(x_i)):
        acc = np.int16(0)

        for k in range(M + 1):
            if n - k >= 0:
                prod = np.int16(B_i[k]) * np.int16(x_i[n - k])
                acc = saturate_int16(np.int32(acc) + np.int32(prod))

        for k in range(1, N + 1):
            if n - k >= 0:
                prod = np.int16(A_i[k]) * np.int16(y_i[n - k])
                acc = saturate_int16(np.int32(acc) - np.int32(prod))

        # acc está em Q(2*frac_bits)
        # y_i deve estar em Q(frac_bits)
        acc_shifted = acc >> frac_bits

        y_i[n] = saturate_int8(acc_shifted)

    y = int8_fixed_to_float(y_i, frac_bits)

    return y, y_i, x_i, B_i, A_i


def figs_systems_roundoff_errors() -> tuple[
        np.ndarray,
        np.ndarray,
        np.ndarray,
        np.ndarray,
        np.ndarray,
        np.ndarray]:
    """Gerar gráficos e saídas para ilustrar efeitos de arredondamento em ponto fixo."""
    np.random.seed(0)

    N = 300
    x = 10 * np.cos(np.pi * 0.2 * np.arange(N))
    # x = 32 * np.random.randn(N)

    M = 4
    B, A = butter(M, 0.3)

    # Variáveis e coeficientes Q4.3 de 8 bits
    total_bits = 8
    frac_bits = 3

    # acumulador de 16 bits com 6 bits fracionários
    acc_bits = 16
    acc_frac_bits = 2 * frac_bits

    xq, xi = quantize_array(x, total_bits, frac_bits, mode="round")
    Bq, Bi = quantize_array(
        B, total_bits, frac_bits, mode="round")
    Aq, Ai = quantize_array(
        A, total_bits, frac_bits, mode="round")

    if np.sum(np.abs(Bq)) == 0 or np.sum(np.abs(Aq)) == 0:
        raise RuntimeError(
            "Quantized filter has B(z) or A(z) only with zero values.")

    w, H, Hq = compare_frequency_responses(B, A, Bq, Aq)

    yq_my = apply_fixed_point_filter(Bq, Aq, xq,
                                     total_bits=total_bits,
                                     frac_bits=frac_bits,
                                     acc_bits=acc_bits,
                                     acc_frac_bits=acc_frac_bits,
                                     mode="round")

    y_my = apply_fixed_point_filter(B, A, x,
                                    total_bits=64,
                                    frac_bits=40,
                                    acc_bits=64,
                                    acc_frac_bits=40,
                                    mode="round")

    y_scipy = lfilter(B, A, x)

    y_int8, _, _, _, _ = apply_fixed_point_filter_int8(
        Bq, Aq, xq, frac_bits=frac_bits, mode="round")

    n = np.arange(N)

    plt.figure()
    plt.plot(n, yq_my, linewidth=3, label="Quantized my_filter")
    plt.plot(n, y_my, "o-", label="Float my_filter")
    plt.plot(n, y_scipy, "x-", label="scipy.signal.lfilter")
    plt.plot(n, y_int8, "s-", label="Int8 my_filter")
    plt.xlabel("n")
    plt.ylabel("Filter output y[n]")
    plt.legend()
    plt.grid(True)
    plt.show()

    return yq_my, y_my, y_scipy, Bq, Aq, xq


if __name__ == "__main__":
    yq_my, y_my, y_scipy, Bq, Aq, xq = figs_systems_roundoff_errors()

    print("Quantized B =", Bq)
    print("Quantized A =", Aq)

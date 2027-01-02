"""
Este módulo implementa filtragem IIR em ponto fixo e quantização de coeficientes de filtros.
Inclui funções para:
- Quantizar os coeficientes do filtro e o sinal de entrada para representação em ponto fixo.
- Aplicar o filtro IIR em ponto fixo a um sinal de entrada.
- Comparar as respostas em frequência de filtros não quantizados e quantizados.
"""

import math
from typing import Any, Literal, cast

import matplotlib.pyplot as plt
import numpy as np
import numpy.typing as npt
from scipy.signal import butter, freqz, lfilter


def saturate_int16(x: float | int | np.integer | np.floating) -> np.int16:
    """
    Limitar (clamp) um valor numérico ao intervalo de int16 com sinal e retornar int16.
    """
    return np.int16(np.clip(x, -32768, 32767))


def saturate_int8(x: float | int | np.integer | np.floating) -> np.int8:
    """
    Limitar (clamp) um valor numérico ao intervalo de int8 com sinal e retornar int8."""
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
    worN: int = 1024,
) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """
    Comparar as respostas em frequência de filtros IIR não quantizados e quantizados.

    B, A   : numerador e denominador não quantizados
    Bq, Aq : numerador e denominador quantizados
    worN   : número de amostras de frequência
    """

    b_arr = np.asarray(B, dtype=np.float64)
    a_arr = np.asarray(A, dtype=np.float64)
    bq_arr = np.asarray(Bq, dtype=np.float64)
    aq_arr = np.asarray(Aq, dtype=np.float64)

    w, H = freqz(cast(Any, b_arr), cast(Any, a_arr), worN=worN)
    _, Hq = freqz(cast(Any, bq_arr), cast(Any, aq_arr), worN=worN)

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
    mode: Literal["floor", "round", "trunc"] = "round",
) -> np.ndarray:
    """
    Aplica filtragem em ponto fixo ao sinal de entrada x usando os coeficientes
    quantizados B e A.
    Assume um acumulador com acc_bits bits totais e acc_frac_bits
    bits fracionários com o objetivo de evitar overflow durante cálculos intermediários.
    """

    b_arr = np.asarray(B, dtype=np.float64)
    a_arr = np.asarray(A, dtype=np.float64)
    x_arr = np.asarray(x, dtype=np.float64)

    M = len(b_arr) - 1
    N = len(a_arr) - 1

    if a_arr[0] != 1:
        raise ValueError(
            "A[0] must be 1 for normalized IIR filters and also for FIR filters. Consider normalizing the filter coefficients."
        )

    y = np.zeros_like(x_arr)

    for n in range(0, len(x_arr)):
        acc = 0.0

        for i in range(M + 1):  # de B[0] a B[M]
            if n - i >= 0:
                acc += b_arr[i] * x_arr[n - i]
                _, _, acc = fixed_point_conversion(
                    acc, acc_bits, acc_frac_bits, mode="round"
                )

        for i in range(1, N + 1):  # de A[1] a A[N]
            if n - i >= 0:
                acc -= a_arr[i] * y[n - i]
                _, _, acc = fixed_point_conversion(
                    acc, acc_bits, acc_frac_bits, mode="round"
                )

        _, _, y[n] = fixed_point_conversion(acc, total_bits, frac_bits, mode="round")

    return y


def apply_fixed_point_filter_int8(
    B: npt.ArrayLike,
    A: npt.ArrayLike,
    x: npt.ArrayLike,
    frac_bits: int = 3,
    mode: Literal["floor", "round", "trunc"] = "round",
) -> tuple[
    npt.NDArray[np.float64], npt.NDArray[np.int8], np.ndarray, np.ndarray, np.ndarray
]:
    """
    Esta versão é mais especializada em comparação com a mais
    geral apply_fixed_point_filter. Ela implementa um
    filtro IIR em ponto fixo usando:
      - int8 para x, B, A e y
      - int16 para o acumulador
    O código também assume que o filtro é normalizado de modo que A[0] = 1, o que é comum para filtros IIR e também se aplica a filtros FIR.
    A saturação é implementada para imitar o que é realizado por um chip DSP.
    Todas as multiplicações geram Q(2*frac_bits).
    Antes de armazenar y[n] as int8, o acumulador é deslocado à direita por frac_bits.
    """
    b_arr = np.asarray(B, dtype=np.float64)
    a_arr = np.asarray(A, dtype=np.float64)
    x_arr = np.asarray(x, dtype=np.float64)

    if a_arr[0] != 1:
        raise ValueError(
            "A[0] must be 1 for normalized IIR filters and also for FIR filters. Consider normalizing the filter coefficients."
        )
    # quantizar coeficientes do filtro para representação em ponto fixo int8
    B_q, B_i = quantize_array(b_arr, 8, frac_bits, mode=mode)
    A_q, A_i = quantize_array(a_arr, 8, frac_bits, mode=mode)
    # corrige a quantização de A[0] para garantir que seja exatamente 1.0 em representação em ponto fixo, o que é importante para o comportamento e a estabilidade do filtro
    A_q[0] = 1.0
    A_i[0] = int(2 ** frac_bits)

    # quantizar sinal de entrada para representação em ponto fixo int8
    x_q, x_i = quantize_array(x_arr, 8, frac_bits, mode=mode)

    M = len(B_i) - 1
    N = len(A_i) - 1

    y_i = np.zeros(len(x_i), dtype=np.int8)  # pré-alocar espaço em int8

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


def fixed_point_conversion(
    x: npt.ArrayLike | float | int | np.integer | np.floating,
    b: int,
    b_f: int,
    mode: Literal["floor", "round", "trunc"] = "round",
) -> tuple[str, int, float]:
    """
    Conversão em ponto fixo para números com sinal usando b bits:
    um bit para o sinal e b_f bits fracionários.
    A faixa representável é [-2^(b-1), 2^(b-1)-1].
    Retorna: x_b, x_i, x_q
            x_b: representação binária com b bits
            x_i: x_q representado como um inteiro
            x_q: valor quantizado decodificado
    alternativas para "mode":
        "floor" -> floor(-3.8) = -4 e floor(3.8) = 3
        "round" -> arredonda para o inteiro mais próximo, por exemplo, round(-3.8) = -4, round(3.8) = 4, round(-3.5) = -4, round(3.5) = 4
        "trunc" -> trunca em direção a zero, por exemplo, trunc(-3.8) = -3, trunc(3.8) = 3
    """
    # garanta que x seja um escalar e float
    x_array = np.asarray(x, dtype=np.float64)
    if x_array.size != 1:
        raise ValueError(
            "fixed_point_conversion expects a scalar. Pass one coefficient at a time."
        )
    x = float(x_array.reshape(-1)[0])

    Delta = 2 ** (-b_f)  # passo de quantização

    number_of_deltas = x / Delta

    if mode == "floor":
        x_i = math.floor(number_of_deltas)
    elif mode == "round":
        x_i = round(number_of_deltas)
    elif mode == "trunc":
        x_i = int(number_of_deltas)
    else:
        raise ValueError("mode must be 'floor', 'round', or 'trunc'")

    # Faixa de inteiros escalonados para ponto fixo com sinal e 1 bit de sinal
    min_int = -(2 ** (b - 1))
    max_int = (2 ** (b - 1)) - 1

    if x_i < min_int:  # verificar o valor mínimo representável
        x_i = min_int
        print(
            "Warning! Consider increasing number of bits to represent the integer part (b-1-b_f)"
        )

    if x_i > max_int:  # verificar o valor máximo representável
        x_i = max_int
        print(
            "Warning! Consider increasing number of bits to represent the integer part (b-1-b_f)"
        )

    x_q = x_i * Delta  # valor quantizado escalado de volta para a faixa original

    if x_i < 0:
        # representação em complemento de 2 para números negativos
        # O complemento de dois de -N é: 2^b - N
        # Como (1 << b) = 2^b, a expressão se torna: 2^b + (-N) = 2^b - N
        x_b = format((1 << b) + x_i, f"0{b}b")
    else:
        x_b = format(x_i, f"0{b}b")

    return x_b, x_i, x_q


def quantize_array(
    x: npt.ArrayLike | float | int | np.integer | np.floating,
    b: int,
    b_f: int,
    mode: Literal["floor", "round", "trunc"] = "round",
) -> tuple[npt.NDArray[np.float64], npt.NDArray[np.int64]]:
    """
    Quantiza todos os elementos de um array x para representação em ponto fixo.

    Parâmetros
    ----------
    x : elementos do array a quantizar
    b : int
        Número total de bits para representação em ponto fixo (incluindo bit de sinal).
    b_f : int
        Número de bits para a parte fracionária.
    mode : str, opcional
        Modo de arredondamento: "floor", "round" ou "trunc". O padrão é "round".
    Retornos
    -------
    coefficients_quantized : ndarray
        Coeficientes quantizados.
     Nota: Para filtros IIR, A[0] é tipicamente 1 para filtros normalizados, então pode não precisar de quantização.
    """
    x_array = np.atleast_1d(np.asarray(x, dtype=np.float64))
    x_quantized: list[float] = []
    x_as_integers: list[int] = []
    for value in np.asarray(x_array, dtype=np.float64).reshape(-1).tolist():
        _, x_i, x_q = fixed_point_conversion(value, b, b_f, mode=mode)
        x_quantized.append(x_q)
        x_as_integers.append(x_i)

    return np.array(x_quantized, dtype=np.float64), np.array(
        x_as_integers, dtype=np.int64
    )


def main_quantization_examples():
    # Exemplo
    input_values = [5.0625, 0.6328125, -7.45, 2804.6542]
    b_f_values = [4, 7, 4, 3]
    b_values = [8, 8, 8, 16]
    for x, b, b_f in zip(input_values, b_values, b_f_values):
        print(
            "\nInput: x =",
            x,
            ", b =",
            b,
            ", b_f =",
            b_f,
            ", # bits for integer part m =",
            b - 1 - b_f,
        )
        x_b, x_i, x_q = fixed_point_conversion(x, b, b_f)

        print("x_b =", x_b)
        print("x_i =", x_i)
        print("x_q =", x_q)
        print("x =", x)
        print("error=x-x_q =", x - x_q)


def main_comparison_float_vs_fixed_point() -> tuple[
    np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray
]:
    """
    Gera gráficos e saídas para ilustrar os efeitos de arredondamento em ponto fixo.
    """
    np.random.seed(0)

    N = 300
    x = 10 * np.cos(np.pi * 0.2 * np.arange(N))
    # x = 32 * np.random.randn(N)

    M = 4
    butter_out = butter(M, 0.3)
    if not isinstance(butter_out, tuple) or len(butter_out) != 2:
        raise RuntimeError("scipy.signal.butter did not return (b, a)")
    b_tmp, a_tmp = butter_out
    B = np.asarray(b_tmp, dtype=np.float64)
    A = np.asarray(a_tmp, dtype=np.float64)

    # Variáveis e coeficientes Q4.3 de 8 bits
    total_bits = 8
    frac_bits = 3

    # acumulador de 16 bits com 6 bits fracionários
    acc_bits = 16
    acc_frac_bits = 2 * frac_bits

    xq, xi = quantize_array(x, total_bits, frac_bits, mode="round")
    Bq, Bi = quantize_array(B, total_bits, frac_bits, mode="round")
    Aq, Ai = quantize_array(A, total_bits, frac_bits, mode="round")

    if np.sum(np.abs(Bq)) == 0 or np.sum(np.abs(Aq)) == 0:
        raise RuntimeError("Quantized filter has B(z) or A(z) only with zero values.")

    w, H, Hq = compare_frequency_responses(B, A, Bq, Aq)

    yq_my = apply_fixed_point_filter(
        Bq,
        Aq,
        xq,
        total_bits=total_bits,
        frac_bits=frac_bits,
        acc_bits=acc_bits,
        acc_frac_bits=acc_frac_bits,
        mode="round",
    )

    y_my = apply_fixed_point_filter(
        B,
        A,
        x,
        total_bits=64,
        frac_bits=40,
        acc_bits=64,
        acc_frac_bits=40,
        mode="round",
    )

    y_scipy = np.asarray(lfilter(B, A, x), dtype=np.float64)

    y_int8, _, _, _, _ = apply_fixed_point_filter_int8(
        Bq, Aq, xq, frac_bits=frac_bits, mode="round"
    )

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
    main_quantization_examples()

    yq_my, y_my, y_scipy, Bq, Aq, xq = main_comparison_float_vs_fixed_point()
    print("Quantized B =", Bq)
    print("Quantized A =", Aq)

import math
import numpy as np
import numpy.typing as npt
from typing import Literal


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
    x = np.asarray(x)
    if x.size != 1:
        raise ValueError(
            "fixed_point_conversion expects a scalar. Pass one coefficient at a time.")
    x = float(x.item())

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
    min_int = -(2 ** (b-1))
    max_int = (2 ** (b-1)) - 1

    if x_i < min_int:  # verificar o valor mínimo representável
        x_i = min_int
        print("Warning! Consider increasing b_i")

    if x_i > max_int:  # verificar o valor máximo representável
        x_i = max_int
        print("Warning! Consider increasing b_i")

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
    for value in x_array:
        _, x_i, x_q = fixed_point_conversion(value, b, b_f, mode=mode)
        x_quantized.append(x_q)
        x_as_integers.append(x_i)

    return np.array(x_quantized, dtype=np.float64), np.array(x_as_integers, dtype=np.int64)


if __name__ == "__main__":
    # Exemplo
    input_values = [5.0625, 0.6328125, -7.45, 2804.6542]
    b_f_values = [4, 7, 4, 3]
    b_values = [8, 8, 8, 16]
    for x, b, b_f in zip(input_values, b_values, b_f_values):
        print("\nInput: x =", x, ", b =", b, ", b_f =",
              b_f, ", # bits for integer part m =", b-1-b_f)
        x_b, x_i, x_q = fixed_point_conversion(x, b, b_f)

        print("x_b =", x_b)
        print("x_i =", x_i)
        print("x_q =", x_q)
        print("x =", x)
        print("error=x-x_q =", x-x_q)

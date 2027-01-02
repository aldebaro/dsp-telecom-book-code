"""
Os métodos permitem escrever arquivos binários usando menos de 8 bits por amostra.
A motivação é que linguagens de programação suportam leitura/escrita de bytes (8 bits)
e seus múltiplos, enquanto aqui suportamos b < 8 bits por amostra.
Detalhes:
Empacotamos N amostras de b bits/amostra em bytes em um fluxo de bits de modo que o
arquivo de saída tenha tamanho mínimo e um cabeçalho de 1 byte. Em outras palavras, o
arquivo de saída usa um único byte como "cabeçalho". O cabeçalho indica o número H de
amostras de b bits que serão usadas para completar o byte final caso N * b não seja um
múltiplo de 8 bits. Esses bits finais são definidos como zeros. A endianness é "little".
O método compact_bytes "comprime" os dados juntos ignorando os zeros nos bits mais
significativos, enquanto decompact_bytes desfaz esse processo, introduzindo bits "zeros"
para usar b bits por amostra.

Por exemplo, um array de entrada com N = 8 amostras:
    x = np.array([3, 2, 1, 0, 3, 2, 1, 3], dtype=np.int64)
e num_bits=2 bits por amostra, é escrito como um arquivo com (N * b + 8) = (8 * 2 + 8) =
24 bits = 3 bytes. Esses 3 bytes são:
00 1b db em hexadecimal, o que corresponde, em bits, a 0000 0000  0001 1011  1101 1011
onde o primeiro byte é H=00 em hexadecimal porque as 8 amostras de 2 bits cada cabem exatamente em
2 bytes, então H=0 amostras de b bits cada são necessárias para completar um número inteiro de bytes.
Devido à little endianness assumida, o mapeamento dos valores inteiros e dos bits é:
0000 0000 | 00 01 10 11 | 11 01 10 11
header=0  |  0  1  2  3 |  3  1  2  3
podem ser representados com 2 bits por amostra (que suportam o intervalo [0, 3])

Como outro exemplo, considere a entrada com N=4 amostras
    x = np.array([7, 1, 2, 3], dtype=np.int64)
    num_bits = 3
também é escrito como um arquivo com os 3 bytes (4 * 3 + 8 = 20 bits + 4 bits finais para
completar um byte). Esses 3 bytes são:
01 8f 06 em hexadecimal, o que corresponde, em bits, a 0000 0001  1000 1111  0000 0110
onde o primeiro byte é H=01 em hexadecimal, o que corresponde a H=1 amostra de 3 bits.
Note que precisamos de 4 bits finais neste caso, mas H=1 amostra. Teríamos H=2 apenas
ao usar 6 ou 7 bits finais, dado que H é um valor de piso (floor) para o número de b bits
amostrados. Neste exemplo, devido à little endianness assumida, o mapeamento dos
valores inteiros e bits é:
0000 0001 |  10                001 111 | 0 000 011  0
header=1  |  sufixo de 010=2     1   7 |         3  prefixo de 010=2

@authors Eduardo Filho, 2023
Revisado por Aldebaro, 2026
"""

import struct
from typing import Any

import numpy as np
import numpy.typing as npt


def compact_bytes(
    input_array: npt.NDArray[np.uint64], num_bits: int
) -> npt.NDArray[np.uint8]:
    """
    Compactar input_array em um array de bits usando num_bits por amostra, onde
    num_bits deve ser um inteiro menor que 8.

    Parâmetros
    ----------
    input_array : np.ndarray[np.uint64]
        O array de entrada contendo os dados a serem compactados.
    num_bits : int
        O número de bits por amostra no array de entrada.

    Retornos
    -------
    np.ndarray[np.uint8]
        O array compactado contendo os dados originais.
    """
    if num_bits >= 8:
        raise ValueError("This function is meant to work with less than 8 bits!")

    min_val = np.min(input_array)
    max_val = np.max(input_array)
    if min_val < 0 or max_val > 2 ** num_bits - 1:
        raise ValueError(
            f"Input values must be in [0, {2**num_bits - 1}], got min={min_val}, max={max_val}"
        )

    if not np.issubdtype(input_array.dtype, np.integer):
        raise ValueError("Input must be integer!")

    input_array = input_array.astype(np.uint64)
    n_samples = input_array.size

    # Extrair bits para cada valor de entrada
    bit_planes = np.stack(
        [(input_array >> i) & 1 for i in range(num_bits)], axis=0
    )  # formato: (num_bits, N)
    bit_array = bit_planes.T.flatten()  # intercalar bits amostra por amostra

    total_bits = bit_array.size
    padded_bits = ((total_bits + 7) // 8) * 8
    trailing_bits = padded_bits - total_bits
    trailing_samples = (padded_bits // num_bits) - n_samples

    if trailing_bits > 0:
        bit_array = np.pad(bit_array, (0, trailing_bits), mode="constant")

    packed = np.packbits(bit_array, bitorder="little")
    return np.asarray(np.insert(packed, 0, trailing_samples), dtype=np.uint8)


"""
Encode input_array x into a bit array using num_bits per sample, where
num_bits should be an integer smaller than 8.
"""


def slow_compact_bytes(input_array: np.ndarray, num_bits: int) -> np.ndarray:
    """
    Compactar input_array em um array de bits usando num_bits por amostra, onde
    num_bits deve ser um inteiro menor que 8.

    Parâmetros
    ----------
    input_array : np.ndarray
        O array de entrada contendo os dados a serem compactados.
    num_bits : int
        O número de bits por amostra no array de entrada.

    Retornos
    -------
    np.ndarray
        O array compactado contendo os dados originais.
    """
    if num_bits >= 8:
        raise ValueError("This function is meant to work with less than 8 bits!")

    min_val = np.min(input_array)
    max_val = np.max(input_array)
    if min_val < 0 or max_val > 2 ** num_bits - 1:
        max_allowed = 2 ** num_bits - 1
        raise ValueError(
            "The input must be in the range [0, "
            + str(max_allowed)
            + "] but I found min, max = ",
            min_val,
            max_val,
        )

    if not np.issubdtype(input_array.dtype, np.integer):
        raise ValueError("Input must be integer!")

    input_arr_len = len(input_array)
    bit_array = np.array([], dtype=np.uint8)

    # Para cada valor no array, abra-o em um bit_array
    # remover o espaço desnecessário e então salvar os bits em um novo array
    for i in range(input_arr_len):
        if i % 10000 == 0:
            print(i)
        tmp = np.uint8(input_array[i])
        tmp_array = np.unpackbits(tmp, bitorder="little")[0:num_bits]
        bit_array = np.concatenate((bit_array, tmp_array), dtype=np.uint8)

    # Colocar os bits em um novo array; np.packbits faz o "trabalho pesado"
    output_array = np.packbits(bit_array, bitorder="little")

    # Calcula o número de zeros introduzidos quando np.packbits deixa zeros à direita
    # em um byte e salve-o no primeiro índice do array
    estimated_decompressed_array_len = (len(output_array) * 8) // num_bits
    trailing_samples_floor = estimated_decompressed_array_len - input_arr_len

    return_array = np.insert(output_array, obj=0, values=trailing_samples_floor)

    # Foi necessário converter para np.array para passar no pyright
    return np.array(return_array, dtype=np.uint8)


def decompact_bytes(input_array: np.ndarray, num_bits: int) -> np.ndarray:
    """
    Descomprime input_array em um array uint8 usando num_bits por amostra, onde
    num_bits deve ser um inteiro menor que 8.

    Parâmetros
    ----------
    input_array : np.ndarray
        O array de entrada contendo os dados a serem descomprimidos.
    num_bits : int
        O número de bits por amostra no array de entrada.

    Retornos
    -------
    np.ndarray
        O array descomprimido contendo os dados originais.
    """
    if num_bits >= 8:
        raise ValueError("This function is meant to work with less than 8 bits!")

    num_discrepant_zeros = int(input_array[0])
    data_array = input_array[1:]

    # Converte dados em bytes para array de bits
    bit_array = np.unpackbits(data_array, bitorder="little").astype(np.uint8)

    # Calcular o número de amostras original
    total_bits = len(bit_array)
    total_samples = (total_bits // num_bits) - num_discrepant_zeros

    # Remove os bits de preenchimento (padding)
    trimmed_bits = bit_array[: total_samples * num_bits]

    # Redimensiona para (num_samples, num_bits)
    bit_matrix = trimmed_bits.reshape((total_samples, num_bits))

    # Recupera valores inteiros da matriz de bits
    powers_of_two = 1 << np.arange(num_bits, dtype=np.uint64)  # [1, 2, 4, ...]
    output_array = np.dot(bit_matrix, powers_of_two).astype(np.uint8)

    return output_array


"""
Decode input_array into a uint8 array using num_bits per sample, where
num_bits should be an integer smaller than 8.
"""


def slow_decompact_bytes(input_array, num_bits) -> np.ndarray:
    if num_bits >= 8:
        raise ValueError("This function is meant to work with less than 8 bits!")

    # Separar os dados do "cabeçalho" que contém o número de zeros discrepantes
    num_discrepant_zeros = input_array[0]
    data_array = input_array[1:]

    # Calcula o número de elementos presentes no array original, o qual
    # deve ser o mesmo no descomprimido
    output_arr_len = (len(data_array) * 8) // num_bits - num_discrepant_zeros

    # Abrir o array de dados em um array de bits
    bit_array = np.unpackbits(data_array, bitorder="little")
    output_array = np.array([], dtype=np.uint8)

    # Para cada índice que deve estar no array descomprimido
    # separar os bits que representam esse número, empacotá-los de volta
    # em um byte ( uint8 ) e então coloca o número em um novo array
    for i in range(output_arr_len):
        tmp_array = bit_array[num_bits * i : num_bits * (i + 1)]
        value = np.packbits(tmp_array, bitorder="little")

        output_array = np.concatenate((output_array, value))

    return output_array


"""
Encode the signal x into a file called filename using num_bits per sample.
x must be integer-valued and num_bits should be an integer smaller than 8.
"""


def write_encoded_file(
    x: npt.NDArray[np.integer[Any]],
    num_bits: int,
    filename: str,
    header: bytes | None = None,
) -> npt.NDArray[np.uint8]:
    """
    Codifica o sinal x em um arquivo chamado filename usando num_bits por amostra.
    x deve ter valores inteiros e num_bits deve ser um inteiro menor que 8.
    """
    compressed = compact_bytes(np.asarray(x, dtype=np.uint64), num_bits)
    with open(filename, "wb") as f:
        if header is not None:
            # ---- CABEÇALHO ----
            f.write(header)
        compressed.tofile(f)
    return compressed


"""
Read a signal x from a file called filename using num_bits per sample.
The returned numpy array x has dtype=np.uint8 and num_bits should be an integer smaller than 8.
"""


def read_encoded_file(
    filename: str, num_bits: int, num_header_bytes: int = 0
) -> npt.NDArray[np.uint8] | tuple[npt.NDArray[np.uint8], bytes]:
    """
    Lê um sinal x de um arquivo chamado filename usando num_bits por amostra.
    O array NumPy x retornado tem dtype=np.uint8 e num_bits deve ser um inteiro menor que 8.
    """
    header = b""
    with open(filename, "rb") as f:
        if num_header_bytes > 0:
            header = f.read(num_header_bytes)
        compressed = np.fromfile(f, dtype=np.uint8, count=-1)
    uncompressed = decompact_bytes(compressed, num_bits)
    if num_header_bytes > 0:
        return uncompressed, header
    else:
        return uncompressed


"""
Test methods.
"""


def main():
    filename = "test.bin"
    # definir 3 testes abaixo
    # x = np.array([0, 1, 2, 3, 4, 5, 6, 10, 11, 15, 15, 15], dtype=np.int64)
    # num_bits = 7
    x = np.array([3, 2, 1, 0, 3, 2, 1, 3], dtype=np.int64)
    num_bits = 2
    # x = np.array([1, 1, 1], dtype=np.int64)
    # num_bits = 3
    write_encoded_file(x, num_bits, filename)

    read_result = read_encoded_file(filename, num_bits)
    x_recovered = read_result[0] if isinstance(read_result, tuple) else read_result
    print("Original x", x)
    print("Reconstructed x", x_recovered)
    print("Maximum error =", np.max(x - x_recovered))

    print("\n\nExample with header")
    magic = b"QB1\0"  # assinatura do arquivo
    version = 1
    length = len(x)

    # Criar cabeçalho usando struct:
    # https://docs.python.org/3/library/struct.html
    header = struct.pack("<4sBBI", magic, version, num_bits, length)  # little-endian
    write_encoded_file(x, num_bits, filename, header)
    read_result_with_header = read_encoded_file(filename, num_bits, len(header))
    if not isinstance(read_result_with_header, tuple):
        raise RuntimeError("Expected header bytes when num_header_bytes > 0")
    x_recovered, recovered_header = read_result_with_header
    magic, version, num_bits, length = struct.unpack("<4sBBI", recovered_header)
    print("Original x", x)
    print("Reconstructed x", x_recovered)
    print("Maximum error =", np.max(x - x_recovered))


if __name__ == "__main__":
    # use-o para testes
    main()

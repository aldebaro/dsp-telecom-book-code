"""
Métodos para projetar quantizadores mid-tread e mid-rise,
e também quantizar e desquantizar um sinal.
"""
import numpy as np


class BitUtils:
    @staticmethod
    def int_to_bitarray2_numpy_array(xi, num_of_bits):
        """
        Converte um array 1D de inteiros em máscaras binárias cumulativas de comprimento 2**num_of_bits.

        Esta não é uma representação bit a bit, mas sim uma codificação semelhante a um "histograma suave"
        onde cada inteiro `k` é transformado em um array de `k` uns seguidos por zeros.

        Argumentos:
            xi (np.ndarray): array 1D de inteiros não negativos, cada um menor que 2**num_of_bits.
            num_of_bits (int): Determina o tamanho do vetor de saída como 2**num_of_bits.

        Retorna:
            np.ndarray: Um array 2D com formato (len(xi), 2**num_of_bits), onde cada linha contém
                        `xi[i]` uns seguidos por zeros.

        Exemplo:
            xi = np.array([3, 5]) e num_of_bits = 3 (→ comprimento do vetor = 8)
            → array([[1, 1, 1, 0, 0, 0, 0, 0],
                    [1, 1, 1, 1, 1, 0, 0, 0]], dtype=uint8)
        """
        N = len(xi)  # supor que é 1D
        num_levels = 2 ** num_of_bits
        out = np.zeros((N, num_levels), dtype=np.uint8)
        for i in range(N):
            out[i, 0 : xi[i]] = 1
        return out

    @staticmethod
    def int_to_bitarray_numpy_array(xi, num_of_bits):
        """
        Converte um array 1D de inteiros para suas representações binárias.

        Argumentos:
            xi (np.ndarray): array 1D de inteiros não negativos.
            num_of_bits (int): Número de bits a serem usados na representação binária.

        Retorna:
            np.ndarray: Um array 2D com formato (len(xi), num_of_bits), onde cada linha é a
                        representação binária do inteiro correspondente em `xi`.

        Exemplo:
            xi = np.array([3, 5])
            → array([[0, 1, 1],
                    [1, 0, 1]], dtype=uint8)
        """
        N = len(xi)  # supor que é 1D
        out = np.zeros((N, num_of_bits), dtype=np.uint8)
        for i in range(N):
            out[i] = np.asarray(BitUtils.int_to_bitarray(xi[i], num_of_bits))
        return out

    @staticmethod
    def int_to_bitarray(n, num_of_bits):
        """
        Converte um inteiro para uma representação binária na forma de um array NumPy.

        Argumentos:
            n (int): O inteiro a ser convertido.
            num_of_bits (int): Número de bits na representação.

        Retorna:
            np.ndarray: Representação binária (big-endian).

        Exceções:
            ValueError: Se n for negativo ou não puder ser representado com num_of_bits.
            TypeError: Se as entradas não forem inteiros.
        """

        # --- Verificação de tipo ---
        if not isinstance(n, (int, np.integer)):
            raise TypeError(f"n must be an integer, got {type(n)}")

        if not isinstance(num_of_bits, int):
            raise TypeError(f"num_of_bits must be an integer, got {type(num_of_bits)}")

        if num_of_bits <= 0:
            raise ValueError("num_of_bits must be positive")

        # --- Verificação de intervalo ---
        max_val = (1 << num_of_bits) - 1

        if n < 0:
            raise ValueError(f"n must be non-negative, got {n}")

        if n > max_val:
            raise ValueError(
                f"n={n} cannot be represented with {num_of_bits} bits "
                f"(max={max_val})"
            )

        # --- Conversão ---
        out = np.zeros((num_of_bits,), dtype=np.uint8)

        for i in range(num_of_bits):
            out[num_of_bits - 1 - i] = (n >> i) & 1

        return out

    @staticmethod
    def bitarray_to_int(bitarray):
        """
        Converte um array numpy de bits 0 e 1 (não strings) em um inteiro.

        Argumentos:
            bitarray (np.ndarray): array 1D de bits (0 ou 1).

        Retorna:
            int: O valor inteiro representado pelo array de bits.
        """
        num_of_bits = len(bitarray)
        out = np.uint64(0)
        for i in range(num_of_bits):
            factor = bitarray[num_of_bits - 1 - i] << i
            out += factor
        return out


class Quantizer:
    def __init__(self, num_bits):
        """
        Inicializa o objeto Quantizer.

        Argumentos:
            num_bits (int): Número de bits para quantização.

        Levanta:
            TypeError: Se num_bits não for um inteiro.
            ValueError: Se num_bits não for positivo.

        Atributos:
            num_bits (int): Número de bits para quantização.
            M (int): Equivalente a 2 ** num_bits.
            xi_max (int): Índice máximo (de 0 até este máximo)
        """
        if not isinstance(num_bits, int):
            raise TypeError(f"num_bits must be an integer, got {type(num_bits)}")
        if num_bits <= 0:
            raise ValueError("num_bits must be positive")
        self.num_bits = num_bits
        self.M = 1 << num_bits  # equivalente a 2 ** num_bits
        self.xi_max = self.M - 1  # índice máximo (de 0 até este máximo)

    def quantize(self, x):
        """
        Quantiza um dado array de entrada.

        Argumentos:
            x (np.ndarray): Array de entrada a ser quantizado.

        Retorna:
            np.ndarray: Array quantizado.
        """
        x = self._validate_input(x)
        return self._quantize_implementation(x)

    def dequantize(self, xi):
        """
        Desquantiza um dado array de índices.

        Argumentos:
            xi (np.ndarray): Array de índices a ser desquantizado.

        Retorna:
            np.ndarray: Array desquantizado.
        """
        xi = np.asarray(xi)
        return self._dequantize_implementation(xi)

    def _validate_input(self, x):
        """
        Valida o array de entrada para quantização/desquantização.

        Args:
            x (np.ndarray): Array de entrada a ser validado.

        Retorna:
            np.ndarray: Array de entrada validado com dtype float64.
        """
        return np.asarray(x, dtype=np.float64)

    def _quantize_implementation(self, x):
        """
        Este método deve ser implementado por subclasses para realizar a quantização propriamente dita.
        Ele deve receber um array numpy float64 como entrada e retornar um array numpy float64 como saída.
        O array de saída deve ter o mesmo formato (shape) do array de entrada.
        Os valores de saída devem ser os valores quantizados do array de entrada.
        """
        raise NotImplementedError("Subclasses must implement this")

    def _dequantize_implementation(self, xi):
        """
        Este método deve ser implementado por subclasses para realizar a desquantização propriamente dita.
        Ele deve receber um array numpy de inteiros como entrada e retornar um array numpy float64 como saída.
        O array de saída deve ter o mesmo formato (shape) do array de entrada.
        Os valores de saída devem ser os valores desquantizados do array de entrada.
        """
        raise NotImplementedError("Subclasses must implement this")


class UniformQuantizer(Quantizer):
    """
    Quantizador uniforme com nível opcional centrado em zero (projeto mid-tread).

    @TODO: Escolher o valor mínimo de modo que o resultado coincida com o algoritmo de Lloyd do MATLAB

    Atributos:
        num_bits (int): Número de bits usados na quantização.
        delta (float): Tamanho do passo entre os níveis de quantização.
        quantizerLevels (np.ndarray): Os pontos médios dos bins de quantização.
        xminq (float): Nível mínimo de saída do quantizador.
        xi_max_index (int): Índice máximo para quantização.
    """

    def __init__(self, num_bits: int, delta: float, xminq: float):
        """
        Inicializa o UniformQuantizer.

        Parâmetros:
            num_bits (int): Número de bits usados na quantização.
            delta (float): Passo entre os níveis de quantização.
            xminq (float): Nível mínimo de saída do quantizador.
        """
        super().__init__(num_bits)
        self.delta = delta
        self.quantizerLevels = xminq + np.arange(2 ** num_bits) * delta
        self.xminq = xminq

    @staticmethod
    def midtread_uniform_symmetric_quantize(input, delta, b):

        x = np.asarray(input, dtype=np.float64)
        original_shape = x.shape

        offset = 2 ** (b - 1)

        xi_signed = np.round(x / delta)
        xi_signed = np.clip(xi_signed, -offset, offset - 1)

        xi = (xi_signed + offset).astype(np.int64)  # CORRIGIR
        xq = xi_signed * delta

        if x.ndim == 0:
            return int(xi), float(xq)

        return xi.reshape(original_shape), xq.reshape(original_shape)

    @staticmethod
    def design_midtread_asymmetric_auto(num_bits, xmin, xmax):
        """
        Quantizador mid-tread com alocação assimétrica automática de níveis.

        Garante-se que zero seja um nível, e o número de níveis negativos
        é escolhido proporcionalmente à faixa dinâmica do sinal.
        """

        if xmin >= 0 or xmax <= 0:
            raise ValueError("Range must include zero for mid-tread design")

        M = 2 ** num_bits

        # --- Passo 1: alocar níveis proporcionalmente ---
        neg_levels = int(round(M * abs(xmin) / (abs(xmin) + xmax)))

        # limitar ao intervalo válido
        neg_levels = max(1, min(M - 1, neg_levels))

        # --- Passo 2: definir intervalo de índices ---
        k_min = -neg_levels
        k_max = M - neg_levels - 1

        # --- Passo 3: calcular Δ para cobrir todo o intervalo ---
        delta_candidates = []

        if neg_levels > 0:
            delta_candidates.append(abs(xmin) / neg_levels)

        if k_max > 0:
            delta_candidates.append(xmax / k_max)

        delta = max(delta_candidates)

        # --- Passo 4: construir níveis ---
        indices = np.arange(k_min, k_max + 1)
        levels = indices * delta

        return delta, np.min(levels)

    @staticmethod
    def design_quantizer(num_bits, xmin, xmax, force_midtread=False):
        """
        Projeta um quantizador uniforme.

        Parâmetros:
            num_bits (int): Número de bits de quantização.
            xmin (float): Valor de entrada mínimo representável.
            xmax (float): Valor de entrada máximo representável.
            force_midtread (bool): Indica se deve garantir que 0 seja exatamente um dos níveis do quantizador.
                                   Se True, mais níveis serão alocados para o lado negativo.
        """
        M = 2 ** num_bits  # número total de níveis de quantização
        if xmax < xmin:
            raise Exception("xmax must be greater than xmin")

        # Verifica se faz sentido forçar um nível zero
        if force_midtread:
            if xmin > 0 or xmax < 0:
                raise Exception(
                    "Cannot force zero level if range [xmin,  xmax] does not include zero."
                )

        if force_midtread:
            # Quantizador mid-tread (nível zero incluído)
            delta, xminq = UniformQuantizer.design_midtread_asymmetric_auto(
                num_bits, xmin, xmax
            )
            # quantizerLevels = indices * delta
        else:
            # Quantizador mid-rise (sem nível zero)
            delta = (xmax - xmin) / float(M)
            quantizerLevels = xmin + (delta / 2.0) + np.arange(M) * delta
            # saída mínima do quantizador, que pode ser diferente da entrada xmin
            xminq = np.min(quantizerLevels)
        return delta, xminq

    def __repr__(self):
        """
        Retorna uma representação em string do objeto UniformQuantizer.

        A string inclui o número de bits de quantização, o passo delta,
        se o quantizador é forçado a incluir o zero (projeto mid-tread)
        e os níveis de quantização.

        Retorna:
            str: Representação em string do objeto UniformQuantizer.
        """
        return (
            f"UniformQuantizer(num_bits={self.num_bits}, delta={self.delta:.4f}, "
            f"force_midtread={'True' if 0 in self.quantizerLevels else 'False'}, "
            f"quantizerLevels={self.quantizerLevels})"
        )

    def get_quantizer_levels(self):
        """
        Obtém os níveis de quantização.

        Retorna:
            np.ndarray: Array de níveis de quantização.
        """
        return self.quantizerLevels

    def get_partition_thresholds(self):
        """
        Obtém os limiares de partição entre os níveis de quantização.

        Retorna:
            np.ndarray: Array de limiares de partição.
        """
        partitionThresholds = 0.5 * (
            self.quantizerLevels[0:-2] + self.quantizerLevels[1:-1]
        )
        return partitionThresholds

    def _quantize_implementation(self, x):
        """
        Quantiza um array NumPy.

        Argumentos:
            x (np.ndarray): Array de entrada a ser quantizado.

        Retorna:
            tuple: Array quantizado e índices correspondentes.
        """
        xi = np.round((x - self.xminq) / self.delta)
        xi = np.clip(xi, 0, self.xi_max).astype(np.int64)
        xq = xi * self.delta + self.xminq
        return xq, xi

    def _dequantize_implementation(self, xi):
        """
        Desquantiza um array NumPy de índices.

        Argumentos:
            xi (np.ndarray): Array de índices quantizados.

        Retorna:
            np.ndarray: Array desquantizado.
        """
        return xi * self.delta + self.xminq

    def get_parameters(self) -> tuple[float, float, int]:
        # Retorna os parâmetros do quantizador
        """
        Retorna os parâmetros do quantizador.

        Retorna:
            tuple: Uma tupla contendo o nível mínimo de saída do quantizador (xminq),
                o tamanho do passo (delta) e o número de bits de quantização (num_bits).
        """
        return self.xminq, self.delta, self.num_bits


class OneBitUniformQuantizer(Quantizer):
    """
    Quantizador de 1 bit com limiar e níveis de reconstrução configuráveis.
    """

    def __init__(self, threshold=0.0, low_level=-1.0, high_level=1.0):
        super().__init__(num_bits=1)
        self.threshold = float(threshold)
        self.levels = np.array([low_level, high_level], dtype=np.float64)

    def _quantize_implementation(self, x):
        """
        Retorna:
            x_q: valores reconstruídos
            xi: índices (0 ou 1)
        """
        xi = (x > self.threshold).astype(np.int64)
        x_q = self.levels[xi]
        return x_q, xi

    def _dequantize_implementation(self, xi):
        """
        Mapeia os índices de volta para os níveis de reconstrução.
        """
        xi = np.asarray(xi, dtype=np.int64)

        if np.any((xi < 0) | (xi > 1)):
            raise ValueError("Indices must be 0 or 1 for 1-bit quantizer")

        return self.levels[xi]

    def __repr__(self):
        return (
            f"OneBitUniformQuantizer(threshold={self.threshold}, "
            f"levels={self.levels})"
        )


class NonUniformQuantizer(Quantizer):
    """
    Quantizador não uniforme projetado via algoritmo de Lloyd-Max.

    Esta implementação segue de perto o comportamento de lloyds do MATLAB:
    - Otimização iterativa dos limiares de decisão e centroides
    - Minimização da distorção MSE
    - Projeto baseado em amostras (PDF empírica)

    Atributos:
        num_bits (int)
        M (int): número de níveis
        quantizerLevels (np.ndarray): níveis de reconstrução
        partitionThresholds (np.ndarray): fronteiras de decisão
    """

    def __init__(self, num_bits, levels, thresholds):
        """
        Inicializa o NonUniformQuantizer.

        Parâmetros:
            num_bits (int): Número de bits de quantização.
            levels (np.ndarray): Níveis de reconstrução.
            thresholds (np.ndarray): Limiares de decisão.
        """
        super().__init__(num_bits)
        self.quantizerLevels = levels
        self.partitionThresholds = thresholds

    # ==========================================================
    # PROJETO (LLOYD-MAX)
    # ==========================================================
    @staticmethod
    def design_lloyd(x, num_bits, max_iter=100, tol=1e-7, init="uniform"):
        """
        Projeta um quantizador não uniforme usando o algoritmo de Lloyd-Max.

        Parâmetros:
            x (np.ndarray): dados de treinamento (1D)
            num_bits (int): número de bits
            max_iter (int): número máximo de iterações
            tol (float): tolerância de convergência (variação da distorção)
            init (str): inicialização ('uniform' ou 'random')

        Retorna:
            levels, thresholds
        """
        x = np.asarray(x).ravel()
        M = 2 ** num_bits

        xmin, xmax = np.min(x), np.max(x)

        # ------------------------------------------
        # Inicialização (importante para corresponder ao MATLAB)
        # ------------------------------------------
        if init == "uniform":
            levels = np.linspace(xmin, xmax, M)
        elif init == "random":
            levels = np.sort(np.random.choice(x, M, replace=False))
        else:
            raise ValueError("init must be 'uniform' or 'random'")

        thresholds = np.zeros(M - 1)

        prev_distortion = np.inf

        for it in range(max_iter):

            # ------------------------------------------
            # Passo 1: atualizar os limiares (pontos médios)
            # ------------------------------------------
            thresholds = 0.5 * (levels[:-1] + levels[1:])

            # ------------------------------------------
            # Passo 2: atribuir amostras às regiões
            # ------------------------------------------
            indices = np.digitize(x, thresholds)

            # ------------------------------------------
            # Passo 3: atualizar os centroides
            # ------------------------------------------
            new_levels = np.copy(levels)

            for k in range(M):
                region = x[indices == k]
                if len(region) > 0:
                    new_levels[k] = np.mean(region)
                # caso contrário: manter o nível anterior (comportamento do MATLAB)

            levels = new_levels

            # ------------------------------------------
            # Passo 4: calcular a distorção
            # ------------------------------------------
            xq = levels[indices]
            distortion = np.mean((x - xq) ** 2)

            # verificação de convergência
            if np.abs(prev_distortion - distortion) < tol:
                break

            prev_distortion = distortion

        return levels, thresholds

    @staticmethod
    def design_quantizer(x, num_bits, **kwargs):
        """
        Wrapper para o projeto de Lloyd.

        Retorna:
            levels, thresholds
        """
        return NonUniformQuantizer.design_lloyd(x, num_bits, **kwargs)

    # ==========================================================
    # API (semelhante a UniformQuantizer)
    # ==========================================================
    def __repr__(self):
        """
        Retorna uma representação em string do objeto NonUniformQuantizer.

        Esta string inclui o número de bits de quantização, os níveis do quantizador e os limiares de partição.
        """
        return (
            f"NonUniformQuantizer(num_bits={self.num_bits}, "
            f"levels={self.quantizerLevels}, "
            f"thresholds={self.partitionThresholds})"
        )

    def get_quantizer_levels(self):
        """
        Obtém os níveis do quantizador.

        Retorna:
            np.ndarray: os níveis do quantizador
        """
        return self.quantizerLevels

    def get_partition_thresholds(self):
        """
        Obtém os limiares de partição.

        Retorna:
            np.ndarray: os limiares de partição
        """
        return self.partitionThresholds

    # ==========================================================
    # QUANTIZAÇÃO
    # ==========================================================
    def _quantize_implementation(self, x: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """
        Quantiza os dados de entrada usando o quantizador não uniforme.

        Parâmetros:
            x (np.ndarray): Dados de entrada a serem quantizados.

        Retorna:
            tuple: Uma tupla contendo os dados quantizados e os índices
                correspondentes dos níveis do quantizador.
        """

        x = np.asarray(x)

        indices = np.digitize(x, self.partitionThresholds)
        x_q = self.quantizerLevels[indices]

        return x_q, indices.astype(np.int64)

    def _dequantize_implementation(self, xi):
        """
        Desquantiza os dados de entrada usando o quantizador não uniforme.

        Parâmetros:
            x_i (np.ndarray): Dados de entrada a serem desquantizados.

        Retorna:
            np.ndarray: os dados desquantizados
        """
        xi = np.asarray(xi)
        return self.quantizerLevels[xi]

    def get_parameters(self) -> tuple[np.ndarray, np.ndarray, int]:
        """
        Obtém os parâmetros do NonUniformQuantizer.

        Parâmetros:
            self (NonUniformQuantizer): O objeto NonUniformQuantizer.

        Retorna:
            tuple: Uma tupla contendo os níveis do quantizador (np.ndarray), os limiares de partição (np.ndarray) e o número de bits de quantização (int).
        """
        return self.quantizerLevels, self.partitionThresholds, self.num_bits


def test_conversion_to_bits():
    xi = np.array(np.arange(8))
    num_bits = 3
    # preparar para converter para bit
    y = xi.flatten().astype(np.int64)
    z = BitUtils.int_to_bitarray_numpy_array(y, num_bits)
    print("Conventional binary representation with ", num_bits, "bits:\n", z)
    z2 = BitUtils.int_to_bitarray2_numpy_array(y, num_bits + 1)
    print(
        "Alternative representation where the 1's indicate the number, using ",
        num_bits + 1,
        "bits:\n",
        z2,
    )


def test_uniform_quantizer():
    # Primeiro exemplo de quantizador uniforme (mais simples)
    num_bits = 2
    xmin = -8
    xmax = 1.3
    force_midtread = True

    delta, xminq = UniformQuantizer.design_quantizer(
        num_bits, xmin, xmax, force_midtread=force_midtread
    )

    uniformQuantizer = UniformQuantizer(num_bits, float(delta), float(xminq))
    print(uniformQuantizer.__repr__())

    # quantizar escalar
    x = -0.4
    xq, xi = uniformQuantizer.quantize(x)
    xq2 = uniformQuantizer.dequantize(np.array(xi))
    print(xq, xi, xq2)

    # use método estático
    delta = 0.2
    num_bits = 12
    xi, xq = UniformQuantizer.midtread_uniform_symmetric_quantize(x, delta, num_bits)
    print("mid-tread, symmetric quantization:\n", x, xi, xq)

    # Segundo exemplo de quantizador uniforme: fonte gaussiana
    x = np.random.randn(10000)
    xmin = np.mean(x) - 3.0 * np.std(x)  # escolha ruim: xmin = np.min(x)
    xmax = np.mean(x) + 3.0 * np.std(x)  # escolha ruim: xmax = np.max(x)
    num_bits = 3  # para comparar com o quantizador não uniforme
    delta, xminq = UniformQuantizer.design_quantizer(
        num_bits, xmin, xmax, force_midtread=True
    )

    uniformQuantizer = UniformQuantizer(num_bits, float(delta), float(xminq))
    print("Uniform quantizer:\n", uniformQuantizer)
    # quantizar array,
    xq, xi = uniformQuantizer.quantize(x)
    print(xq, xi)
    print("MSE (uniform quantizer):", np.mean((x - xq) ** 2))

    xminq, delta, num_bits = uniformQuantizer.get_parameters()
    print(xminq, delta, num_bits)


def test_non_uniform_quantizer():
    np.random.seed(0)

    # Exemplo: fonte gaussiana
    x = np.random.randn(10000)

    num_bits = 3

    quantization_levels, thresholds = NonUniformQuantizer.design_quantizer(
        x, num_bits, max_iter=200, tol=1e-9
    )

    q = NonUniformQuantizer(num_bits, quantization_levels, thresholds)

    print("Non-uniform quantizer:\n", q)

    # quantizar escalar
    x0 = 0.3
    xq, idx = q.quantize(x0)
    print(xq, idx)

    # quantizar array
    xq_arr, idx_arr = q.quantize(x)
    print("MSE: non-uniform quantizer", np.mean((x - xq_arr) ** 2))

    quantizerLevels, partitionThresholds, num_bits = q.get_parameters()
    print(quantizerLevels, partitionThresholds, num_bits)


def test_one_bit_quantizer():
    """
    Testa a classe OneBitUniformQuantizer.

    O teste quantiza um pequeno array e depois desquantiza o resultado.
    """

    q = OneBitUniformQuantizer(threshold=0)

    x = np.array([-2, -0.1, 0.2, 3])

    xq, xi = q.quantize(x)

    # xi = [0, 0, 1, 1]
    # xq = [-1, -1, 1, 1]

    xq2 = q.dequantize(xi)
    print(xq, xi, xq2)

    assert np.allclose(xq, xq2)


if __name__ == "__main__":
    print("test_conversion_to_bits()")
    test_conversion_to_bits()
    print("\n\ntest_uniform_quantizer()")
    test_uniform_quantizer()
    print("\n\ntest_non_uniform_quantizer()")
    test_non_uniform_quantizer()
    print("\n\ntest_one_bit_quantizer()")
    test_one_bit_quantizer()

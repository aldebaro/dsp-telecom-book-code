import numpy as np
import matplotlib.pyplot as plt
from scipy.fft import fft, ifft

# Sinal de entrada de duração infinita (ou "longo")
x = np.arange(1, 1001)

# Amostras não nulas da resposta ao impulso de comprimento finito
h = np.ones(3)

# Número de amostras não nulas da resposta ao impulso
Nh = len(h)

# Comprimento do bloco (segmento)
Nb = 5

# Escolhe um tamanho de FFT potência de 2
Nfft = 2 ** np.ceil(np.log2(Nh + Nb - 1)).astype(int)

# Número de amostras de entrada
Nx = len(x)

# Pré-calcular a DFT da resposta ao impulso, com preenchimento com zeros (zero-padding)
H = fft(h, Nfft)

# Inicializa o índice para a primeira amostra do bloco atual
begin_index = 0

# Pré-alocar espaço para a saída da convolução
y = np.zeros(Nh + Nx - 1)

# Laço sobre todos os blocos
while begin_index < Nx:
    end_sample = min(begin_index + Nb, Nx)  # Última amostra do bloco atual
    Xblock = fft(x[begin_index:end_sample], Nfft)  # DFT do bloco
    yblock = ifft(Xblock * H, Nfft)  # Obter resultado da convolução circular
    output_index = min(begin_index + Nfft, Nh + Nx - 1)  # Variável auxiliar
    # Adicionar resultado parcial, garantindo usar apenas a parte real dos números complexos
    y[begin_index:output_index] += yblock[: output_index - begin_index].real
    begin_index += Nb  # Deslocar o início do bloco


# Compara o erro com o resultado de conv
error = y - np.convolve(x, h, mode="full")
plt.stem(error)
plt.show()

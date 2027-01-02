import numpy as np
from scipy.signal import butter, lfilter, lfilter_zi

# Sinal de entrada a ser filtrado, em Volts
x = np.concatenate([np.arange(1, 21), np.arange(20, 0, -1)])

# Filtro IIR
B, A = butter(8, 0.3)

# Comprimento do bloco
N = 5

# Número de blocos
num_blocks = len(x) // N

# Inicializa a memória do filtro com amostras zero
Zi = np.zeros(max(len(B), len(A)) - 1)

# Pré-alocar espaço para a saída
y = np.zeros(len(x), dtype=float)

# Processar cada bloco
for i in range(num_blocks):
    start_sample = i * N  # Início do bloco atual
    end_sample = start_sample + N  # Fim do bloco atual
    xb = x[start_sample:end_sample]  # Extrair bloco atual

    # Filtrar e atualizar a memória
    yb, Zi = lfilter(B, A, xb, zi=Zi)

    # Atualiza o vetor y
    y[start_sample:end_sample] = yb

# Se precisar plotar o sinal original e o filtrado, você pode usar Matplotlib
# import matplotlib.pyplot as plt
# plt.plot(x, label='Original Signal')
# plt.plot(y, label='Filtered Signal')
# plt.legend()
# plt.show()

from matplotlib import pyplot as plt
import numpy as np


def ak_convolution2(first_seq, second_seq,
                    start_idx_first_seq, start_idx_second_seq):
    N1 = len(first_seq)  # obter o número de amostras na primeira sequência
    N2 = len(second_seq)  # obter o número de amostras na segunda sequência
    N = N1 + N2 - 1
    y = np.zeros(N)  # pré-alocar espaço para y[n]

    for i in range(N1):
        for j in range(N2):  # calcular y[n] = sum_k x1[k] x2[n-k]
            y[i+j] = y[i+j] + first_seq[i]*second_seq[j]

    time_index = np.arange(start_idx_first_seq + start_idx_second_seq,
                           start_idx_first_seq + start_idx_second_seq + N)

    return y, time_index


x1 = np.arange(1, 4)  # definir sequência x1
x2 = np.arange(5, 9)  # definir sequência x2
x1_axis = np.arange(-3, 0)  # definir abscissa para x1
x2_axis = np.arange(2, 6)  # definir abscissa para x2

plt.tight_layout()
plt.subplots_adjust(hspace=0.4)
plt.subplot(311)
plt.ylim([0, 4])
plt.title('Discrete Convolution')
plt.stem(x1_axis, x1)
plt.subplot(312)
plt.stem(x2_axis, x2)

# calcular a convolução
y, n = ak_convolution2(x1, x2, x1_axis[0], x2_axis[0])
plt.subplot(313)
plt.xlabel('$n$')
plt.stem(n, y, 'g')  # mostrar resultado com eixo de tempo adequado
plt.show()

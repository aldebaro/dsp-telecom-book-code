import matplotlib.pyplot as plt
import numpy as np
import pylab as pl
from lasse.dsp.scalar_quantization import ak_quantizer


delta = 0.5  # passo de quantização
b = 3  # Número de bits
x = np.arange(-5, 4, 1 * 10 ** -2)  # Definir a faixa dinâmica de entrada
x_i, x_q = ak_quantizer(x, delta, b)  # Fazer a quantização

plt.plot(x, x_q, color="red")
plt.legend(loc="lower left")
plt.show()

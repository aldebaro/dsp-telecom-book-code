import matplotlib.pyplot as plt
import numpy as np
import pylab as pl
import scipy.stats as sp
from lasse.statistics.histograms import ak_normalize_histogram


B = 10  # definindo o número de bins
x = np.random.randn(
    1, 100
)  # Gerando números aleatórios com a probabilidade dada por uma Gaussiana N(0,1)
n2, x2 = ak_normalize_histogram(x, B)
a = np.arange(-3, 3, 0.1)  # Obtendo amostras em torno da média
b = sp.norm.pdf(a, 0, 1)  # Gerando uma gaussiana (0,1)
plt.plot(x2, n2, color="red", label="Normalized Histogram")
plt.plot(a, b, color="green", label="Gaussian")
plt.legend(loc="lower left")
pl.show()

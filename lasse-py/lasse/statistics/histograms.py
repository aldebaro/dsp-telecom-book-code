import matplotlib.pyplot as plt
import numpy as np
import pylab as pl
import scipy.stats as sp


def ak_normalize_histogram(y, numBins=10):
    """
    Função que obtém os valores de um histograma e a posição central de um bin.
    """
    pdf_aproximation, abcissa = np.histogram(y[0], numBins)
    aux = []
    for i in range(len(abcissa) - 1):
        aux.append((abcissa[i] + abcissa[i + 1]) / 2)
    rg = np.max(aux) - np.min(aux)
    binwidth = rg / len(pdf_aproximation)
    pdf_aproximation = pdf_aproximation / (len(y[0]) * binwidth)
    return pdf_aproximation, aux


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

import matplotlib.pyplot as plt
import numpy as np
import pylab as pl

x = np.array([3, 0, 4, 0, 5])  # alguma amostra de sinal
y = np.fliplr([x])  # sinal - reversão
y = y[0]
n1 = np.arange(0, 5)  # tempo
n2 = np.arange(-4, 1)  # reversão temporal

#### Mostrar o 'signal' em ordem inicial
plt.subplot(211)
plt.title("X[n]")
plt.stem(n1, x)

#### Mostrar o 'signal' em ordem inversa
plt.subplot(212)
plt.title("Y[n]")
plt.stem(n2, y)


pl.show()

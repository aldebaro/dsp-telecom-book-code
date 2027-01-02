import matplotlib.pyplot as plt
import numpy as np
import pylab as pl


# criando o sinal digital e simulando uma conversão D/A
digital = np.array([13, 126, 3, 34, 254])  # sinal como 8 bits sem sinal [0, 255]
n = np.arange(0, 5)  # instantes de amostragem no domínio digital
fs = 8000  # frequência de amostragem
delta = 0.78e-3  # tamanho do passo em Volts
analog = (digital-128) * delta  # subtrai offset=128 e normaliza por delta
ts = 1 / fs  # Intervalo de amostragem em segundos
time = n * ts  # normalizar a abscissa
# criando o gráfico do sinal analógico
plt.subplot(211)
plt.stem(time, analog)
plt.xlabel("time(s)")
plt.ylabel("amplitude(V)")
# criando o gráfico do sinal digital para comparação
plt.subplot(212)
plt.stem(n, digital)
plt.xlabel("Digital instants")
plt.ylabel("amplitude(V)")
pl.show()

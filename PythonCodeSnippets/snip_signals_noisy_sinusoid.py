import matplotlib.pyplot as plt
import numpy as np
import pylab as pl
from numpy import random as rd

A = 4  # amplitude da senoide
noisePower = 25  # potência do ruído
f = 2  # frequência em Hz
n = np.arange(0, 3999)  # tempo discreto, usando muitas amostras para obter uma boa estimativa
Fs = 20  # frequência de amostragem
x = A * np.sin(2 * np.pi * f / Fs * n)  # gerar seno em tempo discreto
z = np.sqrt(noisePower) * rd.randn(np.size(x))  # gerar ruído

plt.figure()
plt.subplot(211)
plt.plot(x + z)

maxSample = 100  # determinar a faixa de zoom
plt.subplot(212)
plt.stem(x[1:maxSample] + z[1:maxSample])
pl.show()

maxlags = 20  # defasagem (lag) máxima para cálculo de xcorr
# somente sinal
Hx = plt.xcorr(x, x, usevlines=False, normed=False, maxlags=maxlags)
lx = Hx[0]
Rx = Hx[1]
Rx /= x.size - abs(lx)
# apenas ruído
Hz = plt.xcorr(z, z, usevlines=False, normed=False, maxlags=maxlags)
lz = Hz[0]
Rz = Hz[1]
Rz /= z.size - abs(lz)
# sinal de ruído
Hy = plt.xcorr(x + z, x + z, usevlines=False, normed=False, maxlags=maxlags)
ly = Hy[0]
Ry = Hy[1]
Ry /= (x + z).size - abs(ly)

fig,axs = plt.subplots(3,1)

axs[0].stem(lx,Rx)
axs[0].set_ylabel("R_x[I]")

axs[1].stem(lz,Rz)
axs[1].set_ylabel("R_z[l]")

axs[2].stem(ly,Ry)
axs[2].set_ylabel("R_y[l]")
axs[2].set_xlabel("Lag I")
pl.show()

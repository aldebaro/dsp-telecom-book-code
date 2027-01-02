import numpy as np
import sounddevice as sd

fs = 22050  # Frequência de amostragem

y = sd.rec(
    int(5 * fs), samplerate=fs, channels=1, dtype=np.int16
)  # recuperar amostras de 5s como int16
y = y[:, 0]
sd.wait()  # Aguarda até a gravação terminar

x = np.double(y)  # converter de int16 para double
sd.play(x, fs)  # reproduz na frequência de amostragem
sd.wait()
sd.play(x, np.round(fs / 2))  # reproduz na metade da freq. de amostragem
sd.wait()
sd.play(x, 2 * fs)  # reproduz no dobro da frequência de amostragem
sd.wait()

w = x[[j for j in range(len(x)) if j % 2 == 0]]  # manter metade das amostras
sd.play(w, fs)  # reproduz na frequência de amostragem original
sd.wait()

z = np.zeros(2 * len(x))  # vetor com o dobro do tamanho de x
z[
    [j for j in range(len(z)) if j % 2 == 0]
] = x  # copiar x nos elementos ímpares de z (os pares são 0)
sd.play(z, fs)  # reproduz na frequência de amostragem original
sd.wait()

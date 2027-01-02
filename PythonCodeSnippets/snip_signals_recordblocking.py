# Python
import sounddevice as sd
import numpy as np
import matplotlib.pyplot as plt

fs = 11025  # Taxa de amostragem
seconds = 5  # Duração da gravação

r = sd.rec(int(seconds * fs), samplerate=fs, channels=1, dtype="int16")
sd.wait()  # Aguarda até a gravação terminar
sd.play(r, fs)  # Reproduzir a gravação

# Plotar os dados de áudio
plt.plot(r)
plt.show()

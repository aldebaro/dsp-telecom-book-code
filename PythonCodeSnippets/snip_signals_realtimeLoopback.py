import sounddevice as sd
import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import welch
import time

Fs = 11025  # definir taxa de amostragem (Hz)
fc = 1500  # frequência do cosseno (Hz)
recordingDuration = 1  # duração da gravação, em segundos

try:
    while True:
        r = sd.playrec(
            np.zeros(recordingDuration * Fs), Fs, channels=2
        )  # recordingDuration*Fs = número de amostras
        sd.wait()  # Aguarda até a gravação terminar
        sd.sleep(
            int(recordingDuration * 1000)
        )  # Aguarda por recordDuration em milissegundos
        print(r)

        # Gráfico no domínio do tempo
        time = np.arange(0, len(r)) / Fs
        plt.subplot(2, 1, 1)
        plt.cla()  # limpa o gráfico antes de desenhar o novo
        plt.plot(time, r)
        plt.xlabel("Time (s)")
        plt.ylabel("Amplitude")

        # Gráfico no domínio da frequência
        f, Pxx = welch(r.flatten(), fs=Fs)
        plt.subplot(2, 1, 2)
        plt.cla()
        plt.plot(f, Pxx)
        plt.xlabel("Frequency (Hz)")
        plt.ylabel("Power Spectral Density")

        plt.draw()  # atualizar o gráfico na mesma figura
        plt.pause(0.1)

except KeyboardInterrupt:  # pressione CTRL para encerrar a gravação
    print("Finish Recording")

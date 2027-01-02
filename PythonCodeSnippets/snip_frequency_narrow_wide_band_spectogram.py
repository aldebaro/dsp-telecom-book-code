import numpy as np
import matplotlib.pyplot as plt
from scipy.io import wavfile
from scipy.signal import spectrogram
from scipy.signal.windows import get_window

# Lê arquivo WAV
Fs, s = wavfile.read("../Applications/SignalFiles/WeWereAway.wav")
# Garantir que o sinal esteja no formato float para processamento
s = s / np.power(2, 15)  # Assumindo que o arquivo WAV tem profundidade de 16 bits; ajuste se for diferente

Nfft = 1024  # Número de pontos da FFT
M = 64  # Comprimento da janela

# Gerar espectrograma
f, t, Sxx = spectrogram(
    s, Fs, window=get_window("hann", M), nfft=Nfft, noverlap=round(3 / 4 * M)
)
plt.figure(figsize=(10, 4))
plt.pcolormesh(t, f, 10 * np.log10(Sxx))
plt.ylabel("Frequency [Hz]")
plt.xlabel("Time [sec]")
plt.colorbar(label="Intensity [dB]")
plt.title("Spectrogram with M=64")
plt.pause(1)  # Pausar para exibir a primeira figura

M = 256  # Atualiza o comprimento da janela
# Gerar espectrograma com o comprimento de janela atualizado
f, t, Sxx = spectrogram(
    s, Fs, window=get_window("hann", M), nfft=Nfft, noverlap=round(3 / 4 * M)
)
plt.figure(figsize=(10, 4))
plt.pcolormesh(t, f, 10 * np.log10(Sxx))
plt.ylabel("Frequency [Hz]")
plt.xlabel("Time [sec]")
plt.colorbar(label="Intensity [dB]")
plt.title("Spectrogram with M=256")
plt.show()

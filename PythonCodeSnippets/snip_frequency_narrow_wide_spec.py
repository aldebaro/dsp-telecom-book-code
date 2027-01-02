import numpy as np
import matplotlib.pyplot as plt
from scipy.io import wavfile
from scipy.signal import spectrogram
from scipy.signal.windows import hann

# Lê arquivo WAV
Fs, s = wavfile.read("../Applications/SignalFiles/WeWereAway.wav")
# Converter para float para processamento caso ainda não esteja (assumindo profundidade de 16 bits)
s = s.astype(np.float32) / np.max(np.abs(s))

# Obtém o número de bits por amostra, assumindo profundidade de 16 bits
numbits = 16  # Isso assume profundidade de 16 bits; ajuste se o seu arquivo for diferente

Nfft = 1024  # Número de pontos da FFT

# Espectrograma de banda larga com M=64
M = 64  # Comprimento da janela em amostras para banda larga
plt.figure(1)
f, t, Sxx = spectrogram(s, Fs, window=hann(M), nfft=Nfft, noverlap=round(3 / 4 * M))
plt.pcolormesh(t, f, 10 * np.log10(Sxx))
plt.ylabel("Frequency [Hz]")
plt.xlabel("Time [sec]")
plt.colorbar(label="Intensity [dB]")
plt.title("Wideband Spectrogram (M=64)")

# Espectrograma de banda estreita com M=256
M = 256  # Comprimento da janela em amostras para banda estreita
plt.figure(2)
f, t, Sxx = spectrogram(s, Fs, window=hann(M), nfft=Nfft, noverlap=round(3 / 4 * M))
plt.pcolormesh(t, f, 10 * np.log10(Sxx))
plt.ylabel("Frequency [Hz]")
plt.xlabel("Time [sec]")
plt.colorbar(label="Intensity [dB]")
plt.title("Narrowband Spectrogram (M=256)")

plt.show()

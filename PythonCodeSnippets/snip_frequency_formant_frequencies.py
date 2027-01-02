import numpy as np
import scipy.io.wavfile as wav
from spectrum import aryule
import matplotlib.pyplot as plt

# ler arquivo wav
Fs, s = wav.read("./Applications/SignalFiles/WeWereAway.wav")
s = s / (2**15 - 1)  # normalizar para -1 a 1
s = s - np.mean(s)  # extrair qualquer eventual nível DC

Nfft = 1024  # número de pontos da FFT
N = len(s)  # número de amostras no sinal
frame_duration = 160  # duração do quadro
step = 80  # número de amostras que a janela é deslocada
order = 10  # Ordem LPC
numFormants = 4  # número desejado de formantes
# calcular o número de quadros no sinal
numFrames = int(np.floor((N - frame_duration) / step)) + 1
window = np.hamming(frame_duration)  # janela para análise LPC
formants = np.zeros((numFrames, numFormants))  # pré-alocar

for i in range(numFrames):  # percorrer todos os quadros
    startSample = i * step  # primeira amostra do quadro
    endSample = startSample + frame_duration  # fim do quadro
    x = s[startSample:endSample]  # extrair amostras do quadro
    x = x * window  # janelamento
    a, _, _ = aryule(x, order)  # Análise LPC
    a = np.concatenate(([1], a))  # O MATLAB adiciona 1 ao início do array
    poles = np.roots(a)  # Raízes do filtro 1/A(z)
    freqsInRads = np.arctan2(np.imag(poles), np.real(poles))  # ângulos
    freqsInHz = np.round(np.sort(freqsInRads * (Fs / (2 * np.pi))))  # em Hz
    frequencies = freqsInHz[freqsInHz > 5]  # mantém apenas > 5 Hz
    formants[i, :] = frequencies[0:numFormants]  # formantes

window = np.blackman(64)  # janela para o espectrograma
plt.specgram(
    s,
    NFFT=64,
    Fs=Fs,
    window=window,
    pad_to=Nfft,
    noverlap=int(np.round(3 / 4 * len(window))),
    cmap="plasma",
)
plt.ylabel("Frequency (Hz)")
plt.xlabel("Time (s)")

t = np.linspace(0, N / Fs, numFrames)  # abscissa

for i in range(numFormants):  # plotar os formantes
    for j in range(numFrames):
        plt.text(t[j], formants[j, i], str(i + 1), color="blue")

plt.show()

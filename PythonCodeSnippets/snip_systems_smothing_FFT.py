import numpy as np
import matplotlib.pyplot as plt

nstart = 12650  # escolhido após dar zoom no sinal em impulseResponses.wav
nend = 22050  # este foi o segmento escolhido. Ajuste-os para os seus dados!

# Verifica se impulseResponses.wav está disponível
if False:  # Assumindo que o arquivo está disponível
    # Lê a resposta ao impulso
    h, Fs, b = readwav('impulseResponses.wav')
    # Segmentar e converter h para double
    h = np.double(h[nstart:nend])
else:
    # Usa sinal com poucas amostras extraído de impulseResponses.wav
    duration = nend - nstart + 1  # Mesma duração que h acima
    h = [-1051, 4155, -32678, -11250, 5536, -4756, 2941, -3162]
    h = np.hstack([h, np.zeros(duration - len(h))])  # Preencher com zeros
    h = h + 10 * np.random.randn(len(h))  # Adicionar algum ruído
    Fs = 44100  # Frequência de amostragem escolhida

N = 1024  # Número de pontos da FFT
M = len(h) // N  # Número de segmentos de N amostras cada
h = h[:N * M].reshape(N, M, order='F')  # Segmentar h em M blocos
X = np.abs(np.fft.fft(h, axis=0))  # Obter a magnitude para cada segmento
X = np.mean(X, axis=1)  # A média precisa ser feita sobre as FFTs
f = np.arange(N//2 + 1) * Fs / N / 1000  # Criar abscissa em kHz

plt.plot(f, 20 * np.log10(X[:N//2 + 1]))
plt.xlabel('f (kHz)')
plt.ylabel('|H(f)| (dBW)')
plt.show()

import numpy as np

# Especificar: N-período, N1/N-ciclo de trabalho (duty cycle), N0-atraso, k-frequência
N = 50
N1 = 15
N0 = 4
k = np.arange(0, N)

xn = np.concatenate([np.ones(N1), np.zeros(N - N1)])  # x[n]
Xk = np.fft.fft(xn) / N  # calcular a DTFS de x[n]
phase = -2 * np.pi / N * N0 * k  # definir fase linear
Yk = Xk * np.exp(1j * phase)  # impor a fase linear
yn = np.fft.ifft(Yk) * N  # recuperar o sinal no domínio do tempo

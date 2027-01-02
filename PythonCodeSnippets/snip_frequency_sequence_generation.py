import numpy as np

N = 256  # número de amostras disponíveis para x1 e x2
n = np.arange(N).reshape(-1, 256)  # abscissa
k_weak = 32  # Bin da FFT onde o cosseno fraco está localizado
k_strong1 = 38  # Bin da FFT para o cosseno forte em x1
weak_signal = 1 * np.cos((2 * np.pi * k_weak / N) * n + np.pi / 3)  # termo comum
x1 = 100 * np.cos((2 * np.pi * k_strong1 / N) * n + np.pi / 4) + weak_signal  # x1[n]
k_strong2 = 37.5  # localização para cosseno forte em x2
x2 = 100 * np.cos((2 * np.pi * k_strong2 / N) * n + np.pi / 4) + weak_signal  # x2[n]

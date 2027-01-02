import numpy as np

N = 5  # número de pontos da FFT
M = 2  # número máximo de defasagens (lags) de autocorrelação
BW = 1  # BW em frequência normalizada (Hertz digital)
x = np.array([6, 0, 0, 0, 0])  # sinal impulso truncado em N amostras

# Espectro MS: todos os valores são 1.44 Watts
Sms = np.abs(np.fft.fft(x) / N) ** 2

# Periodograma
Sk = np.abs(np.fft.fft(x, n=len(x))) ** 2 / (N * BW)

# Estimando a autocorrelação (polarizada, defasagens (lags) de -M a M)
R_full = np.correlate(x, x, mode="full") / len(x)
center = len(x) - 1
R = R_full[center - M : center + M + 1]
lags = np.arange(-M, M + 1)

Sxcorr = np.abs(np.fft.fft(R))  # PSD via autocorrelação


Power = np.sum(Sms)  # Potência obtida a partir do espectro MS


Power2 = (BW / N) * np.sum(Sk)  # Potência a partir do periodograma


Power3 = (BW / N) * np.sum(Sxcorr)  # Potência a partir do periodograma via xcorr


print("MS Spectrum:", Sms)
print("Periodogram:", Sk)
print("Autocorrelation:", R)
print("Power (MS Spectrum):", Power)
print("Power (Periodogram):", Power2)
print("Power (Periodogram via xcorr):", Power3)

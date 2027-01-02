import numpy as np
from scipy.signal import convolve

# Sinais a serem convoluídos
x = np.array([1, 2, 3, 4])
h = np.array([0.9, 0.8])

# Decidindo se a convolução linear e a circular devem ser tornadas equivalentes
shouldMakeEquivalent = 0

# Determinando o tamanho para preenchimento com zeros (zero-padding)
if shouldMakeEquivalent == 1:
    N = (
        len(x) + len(h) - 1
    )  # Para forçar a correspondência entre a convolução linear e a circular
else:
    N = max(len(x), len(h))  # Necessário para preenchimento com zeros (zero-padding) da FFT

# Convolução linear
linearConv = convolve(x, h, mode="full")

# Convolução circular usando FFT
x_padded = np.fft.fft(x, n=N)
h_padded = np.fft.fft(h, n=N)
circularConv = np.fft.ifft(x_padded * h_padded)

print("shouldMakeEquivalent =\n", shouldMakeEquivalent)
print("\nlinearConv =\n", linearConv)
print(
    "\ncircularConv =\n", np.real(circularConv)
)  # A parte real é mostrada, ignorando a pequena parte imaginária

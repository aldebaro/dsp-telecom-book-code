import numpy as np
from scipy.signal import correlate, convolve

# Definir alguns sinais complexos como vetores linha
x = (np.arange(1, 5) + 1j * np.arange(4, 0, -1)).reshape(1, -1)
y = np.random.rand(1, 15) + 1j * np.random.rand(1, 15)

# Correlação via convolução
Rref = correlate(x, y)
xcorrViaConv = convolve(x, np.conj(np.fliplr(y)))  # fliplr inverte a ordenação

# Convolução via correlação
Cref = convolve(x, y)
convViaXcorr = correlate(x, np.conj(np.fliplr(y)))  # fliplr inverte a ordenação
# convViaXcorr= np.conj(np.fliplr(correlate(np.conj(np.fliplr(x)),y))) # alternative

# Calcular os erros máximos
ErroXcorr = np.max(np.abs(Rref - xcorrViaConv))  # calcular os erros máximos
ErroConv = np.max(np.abs(Cref - convViaXcorr))  # devem ser números pequenos

print(f"Maximum error for cross-correlation: {ErroXcorr:.5e}")
print(f"Maximum error for convolution: {ErroConv:.5e}")

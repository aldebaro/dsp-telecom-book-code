import numpy as np
from scipy.signal import buttord, butter

# Frequência normalizada da banda passante (rad / pi)
Wp = 0.3
# Frequência normalizada da banda de rejeição (rad / pi)
Ws = 0.7
# Ondulação máxima na banda passante em dB
Rp = 1
# Atenuação mínima na banda de rejeição em dB
Rs = 40

# Encontrar a ordem de Butterworth
n, Wn = buttord(Wp, Ws, Rp, Rs)
# Projetar o filtro Butterworth
B, A = butter(n, Wn)

# Valores de Z em Wp e Ws
zp = np.exp(1j * np.pi * Wp)
zs = np.exp(1j * np.pi * Ws)

# Magnitude em Wp
linearMagWp = np.abs(np.polyval(B, zp) / np.polyval(A, zp))
# Magnitude em Ws
linearMagWs = np.abs(np.polyval(B, zs) / np.polyval(A, zs))

# Desvio linear em Wp (linear)
D_p = 1 - linearMagWp
# Desvio (ondulação) em Wp (dB)
R_p = -20 * np.log10(1 - D_p)
# Desvio linear em Ws (linear)
D_s = linearMagWs
# Desvio (ondulação) em Ws (dB)
R_s = -20 * np.log10(D_s)

print("Linear deviation at Wp (linear):", D_p)
print("Deviation (ripple) at Wp (dB):", R_p)
print("Linear deviation at Ws (linear):", D_s)
print("Deviation (ripple) at Ws (dB):", R_s)

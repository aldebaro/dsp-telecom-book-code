from scipy.signal import ellip

N = 5  # ordem do filtro para o protótipo passa-baixas (ex.: passa-faixa é 2*N)
Rp = 0.1  # ondulação (ripple) máxima na banda passante (dB)
Rs = 30  # atenuação mínima na banda de rejeição (dB)

# Filtro passa-altas, corte=0.4 rad
B_high, A_high = ellip(N, Rp, Rs, 0.4, btype="highpass")

# Filtro passa-faixa, BW=[0.5, 0.8], ordem=2*N
B_bandpass, A_bandpass = ellip(N, Rp, Rs, [0.5, 0.8], btype="bandpass")

# Filtro rejeita-faixa, BW=[0.5, 0.8], order=2*N
B_stop, A_stop = ellip(N, Rp, Rs, [0.5, 0.8], btype="bandstop")

# Exibir coeficientes
print("Highpass Filter Coefficients:")
print("B:", B_high)
print("A:", A_high)

print("\nBandpass Filter Coefficients:")
print("B:", B_bandpass)
print("A:", A_bandpass)

print("\nStopband Filter Coefficients:")
print("B:", B_stop)
print("A:", A_stop)

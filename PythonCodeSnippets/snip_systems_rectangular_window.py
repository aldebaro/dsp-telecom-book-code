import numpy as np
from scipy import signal

# Projeto de FIR passa-baixas via janelamento
N = 2  # a ordem do FIR é M = 2*N neste caso
n = np.arange(-N, N + 1)  # índices de tempo
wc = np.pi / 3  # frequência de corte especificada

h_ideal = np.empty_like(n, dtype=float)
nonzero = n != 0
h_ideal[nonzero] = np.sin(wc * n[nonzero]) / (np.pi * n[nonzero])
h_ideal[~nonzero] = wc / np.pi  # Valor de L'Hôpital em n = 0

# Projetar FIR "manualmente" com janela retangular
# Uma janela retangular tem valores iguais a 1, portanto nenhuma multiplicação é necessária
hn_rect = h_ideal / np.sum(h_ideal)  # normalizar para ter ganho 1 em DC

# Projetar FIR "automaticamente" usando janelamento via firwin
B_rect = signal.firwin(2 * N + 1, wc / np.pi, window="boxcar")
print("Rectangular manual hn =", hn_rect)
print("Rectangular firwin B  =", B_rect)
print("Max diff (rectangular) =", np.max(np.abs(hn_rect - B_rect)))

# Projetar FIR "manualmente" com janela de Hamming
window_hamming = signal.windows.hamming(2 * N + 1, sym=True)
hn_hamm = h_ideal * window_hamming
hn_hamm = hn_hamm / np.sum(hn_hamm)  # normalizar para ter ganho 1 em DC

# Projetar FIR "automaticamente" usando janelamento via firwin
B_hamm = signal.firwin(2 * N + 1, wc / np.pi, window="hamming")
print("Hamming manual hn =", hn_hamm)
print("Hamming firwin B  =", B_hamm)
print("Max diff (Hamming) =", np.max(np.abs(hn_hamm - B_hamm)))

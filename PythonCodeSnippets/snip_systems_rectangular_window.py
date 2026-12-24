import numpy as np
from scipy import signal

# Lowpass FIR design via windowing
N = 2  # the FIR order is M = 2*N in this case
n = np.arange(-N, N + 1)  # time indices
wc = np.pi / 3  # specified cutoff frequency

h_ideal = np.empty_like(n, dtype=float)
nonzero = n != 0
h_ideal[nonzero] = np.sin(wc * n[nonzero]) / (np.pi * n[nonzero])
h_ideal[~nonzero] = wc / np.pi  # L'Hopital value at n = 0

# "Manually" design FIR with rectangular window
# A rectangular window has values 1, so no multiplication is needed
hn_rect = h_ideal / np.sum(h_ideal)  # normalize to have gain 1 at DC

# "Automatically" design FIR using windowing via firwin
B_rect = signal.firwin(2 * N + 1, wc / np.pi, window="boxcar")
print("Rectangular manual hn =", hn_rect)
print("Rectangular firwin B  =", B_rect)
print("Max diff (rectangular) =", np.max(np.abs(hn_rect - B_rect)))

# "Manually" design FIR with Hamming window
window_hamming = signal.windows.hamming(2 * N + 1, sym=True)
hn_hamm = h_ideal * window_hamming
hn_hamm = hn_hamm / np.sum(hn_hamm)  # normalize to have gain 1 at DC

# "Automatically" design FIR using windowing via firwin
B_hamm = signal.firwin(2 * N + 1, wc / np.pi, window="hamming")
print("Hamming manual hn =", hn_hamm)
print("Hamming firwin B  =", B_hamm)
print("Max diff (Hamming) =", np.max(np.abs(hn_hamm - B_hamm)))

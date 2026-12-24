import numpy as np
from scipy import signal

a = 1  # zero in the s-plane
b = -2
c = -1 + 1j * 4
d = -0.1 + 1j * 20  # poles in the s-plane

Hs_num = np.real_if_close(np.poly([a]))  # numerator of H_s(s)
Hs_den = np.real_if_close(np.poly([b, c, np.conj(c), d, np.conj(d)]))  # denominator
k = Hs_den[-1] / Hs_num[-1]  # calculate factor
Hs_num = k * Hs_num  # force gain = 1 at DC (s = 0)

Fs = 10  # sampling frequency (Hz)
Hz_num, Hz_den = signal.bilinear(Hs_num, Hs_den, Fs)  # bilinear

print("Hs_num =", Hs_num)
print("Hs_den =", Hs_den)
print("Hz_num =", Hz_num)
print("Hz_den =", Hz_den)

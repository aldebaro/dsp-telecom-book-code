import numpy as np
from scipy import signal

b = np.array([0.6, 0.1, 2.3, 4.5])
a = np.array([1.0, -1.2, 0.4, 5.2, 1.1])

r, p, k = signal.residuez(b, a)  # partial fraction expansion in Z domain

# Sort poles so complex conjugate pairs stay together before real poles
order = sorted(
    range(len(p)),
    key=lambda idx: (-round(abs(p[idx].imag), 10), -round(p[idx].real, 10), -p[idx].imag),
)
r = r[order]
p = p[order]

# Reconstruct two real second-order sections (SOS) from pole/residue pairs
b1, a1 = signal.invresz(r[0:2], p[0:2], [])
b2, a2 = signal.invresz(r[2:4], p[2:4], [])
b1 = np.real_if_close(b1)
a1 = np.real_if_close(a1)
b2 = np.real_if_close(b2)
a2 = np.real_if_close(a2)

# Verify full reconstruction matches original (b, a)
b_rec, a_rec = signal.invresz(r, p, k)
b_rec = np.real_if_close(b_rec)
a_rec = np.real_if_close(a_rec)

print("b1 =", b1)
print("a1 =", a1)
print("b2 =", b2)
print("a2 =", a2)
print("Max reconstruction error (b) =", np.max(np.abs(b_rec - b)))
print("Max reconstruction error (a) =", np.max(np.abs(a_rec - a)))

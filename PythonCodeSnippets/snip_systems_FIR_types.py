import numpy as np

hI = np.array([1, 2, 3, 2, 1])  # Type I FIR
hII = np.array([1, 2, 2, 1])  # Type II FIR
hIII = np.array([1, 2, 0, -2, -1])  # Type III FIR
hIV = np.array([1, 2, -2, -1])  # Type IV FIR

print(f"I: DC={np.polyval(hI, 1)} Nyquist={np.polyval(hI, -1)}")
print(f"II: DC={np.polyval(hII, 1)} Nyquist={np.polyval(hII, -1)}")
print(f"III: DC={np.polyval(hIII, 1)} Nyquist={np.polyval(hIII, -1)}")
print(f"IV: DC={np.polyval(hIV, 1)} Nyquist={np.polyval(hIV, -1)}")

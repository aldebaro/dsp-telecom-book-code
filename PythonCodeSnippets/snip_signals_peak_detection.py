from pathlib import Path
import numpy as np
from matplotlib import pyplot as plt
from scipy import signal

repo_root = Path(__file__).resolve().parent.parent
dataset_filename = repo_root / "Applications" / "SignalFiles" / "sunspot.dat"
if not dataset_filename.exists():
    dataset_filename = Path("Applications/SignalFiles/sunspot.dat")

sunspot = np.loadtxt(dataset_filename)

year = sunspot[:, 0]
wolfer = sunspot[:, 1]

# plt.plot(year, wolfer)
plt.title("Sunspot Data")  # plotar dados brutos
x = wolfer - np.mean(wolfer)  # remover a média
R = signal.correlate(x, x, mode="full")
lags = signal.correlation_lags(x.size, x.size, mode="full")
plt.plot(lags, R)
index = np.where(lags == 11)[0][0]  # sabemos que o 2º pico tem defasagem (lag)=11
plt.plot(lags[index], R[index], "r.", markersize=25)
plt.annotate(
    "2nd peak at lag=11",
    xy=(lags[index], R[index]),
    xytext=(100, 20 * 10e3),
    arrowprops=dict(arrowstyle="->", facecolor="black"),
    horizontalalignment="center",
    verticalalignment="bottom",
)
plt.show()

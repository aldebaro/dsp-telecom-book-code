import numpy as np
import matplotlib.pyplot as plt
from scipy import signal


def ak_plotGroupDelay(B, A):
    """Plotar tanto o atraso de grupo quanto a fase desenrolada usando eixos y duplos."""
    _, gd = signal.group_delay((B, A), w=128)
    gd = gd[1:]  # evitar possível artefato de borda em DC
    w, H = signal.freqz(B, A, worN=128)
    H = H[1:]
    w = w[1:]  # manter o mesmo tamanho do vetor gd
    phase = np.unwrap(np.angle(H))

    fig, ax1 = plt.subplots()
    ax2 = ax1.twinx()
    line1 = ax1.plot(w, gd, "b-", label="Group Delay")
    line2 = ax2.plot(w, phase, "r--", label="Phase")
    ax1.set_ylabel("Group Delay (samples)", color="b")
    ax2.set_ylabel("Phase (rad)", color="r")
    ax1.set_xlabel("Frequency Omega (rad)")
    ax1.grid(True)
    lines = line1 + line2
    labels = [ln.get_label() for ln in lines]
    ax1.legend(lines, labels, loc="best")
    return fig, (ax1, ax2)


if __name__ == "__main__":
    h_linear = np.array([0.3, -0.4, 0.5, 0.8, 0.5, -0.4, 0.3])
    ak_plotGroupDelay(h_linear, [1.0])
    plt.title("Linear-Phase FIR Filter")

    h_nonlinear = np.array([0.3, -0.4, 0.5, 0.8, -0.2, 0.1, 0.5])
    ak_plotGroupDelay(h_nonlinear, [1.0])
    plt.title("Non-Linear-Phase FIR Filter")
    plt.show()

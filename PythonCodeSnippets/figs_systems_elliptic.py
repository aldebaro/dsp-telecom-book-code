import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import butter, buttord, ellip, ellipord, freqs_zpk


def ak_plotFrequencyResponseAndMask(
    H, w, Apass=None, Astop=None, Wp=None, Wr=None, filter_type=None, title=None
):
    """Plotar magnitude (dB) e fase desenrolada (rad) com máscara de especificação opcional."""
    fig, (ax1, ax2) = plt.subplots(2, 1, sharex=True)
    with np.errstate(divide="ignore"):
        mag_db = 20.0 * np.log10(np.abs(H))
    ax1.semilogx(w, mag_db)
    ax1.set_ylabel("20 log10 |H(w)| (dB)")
    ax1.grid(True)
    if title is not None:
        ax1.set_title(title)

    ax2.semilogx(w, np.unwrap(np.angle(H)))
    ax2.set_ylabel("Unwrapped phase (rad)")
    ax2.set_xlabel("frequency (rad/s)")
    ax2.grid(True)

    if Apass is not None and Astop is not None:
        if filter_type == "lowpass":
            ax1.plot([np.min(w), Wp], [-Apass, -Apass], "r")
            ax1.plot([Wr, np.max(w)], [-Astop, -Astop], "r")
        elif filter_type == "highpass":
            ax1.plot([np.min(w), Wr], [-Astop, -Astop], "r")
            ax1.plot([Wp, np.max(w)], [-Apass, -Apass], "r")
        elif filter_type == "bandpass":
            ax1.plot([np.min(w), Wr[0]], [-Astop, -Astop], "r")
            ax1.plot([Wp[0], Wp[1]], [-Apass, -Apass], "r")
            ax1.plot([Wr[1], np.max(w)], [-Astop, -Astop], "r")

    fig.tight_layout()
    return fig, ax1, ax2


def freqs_zpk_stable(z, p, k, worN=1000):
    """Avaliar a resposta ZPK analógica via freqs_zpk, dividida em blocos para ordens elevadas."""
    if len(p) <= 20 and len(z) <= 20:
        return freqs_zpk(z, p, k, worN=worN)
    w = (
        np.asarray(worN, dtype=np.float64)
        if np.ndim(worN) > 0
        else np.logspace(-2, 4, int(worN))
    )
    chunk = 8
    n_chunks = max(1, int(np.ceil(max(len(z), len(p)) / chunk)))
    z_splits = np.array_split(z, n_chunks)
    p_splits = np.array_split(p, n_chunks)
    k_part = float(np.abs(k)) ** (1.0 / n_chunks)
    k_sign = k / np.abs(k) if k != 0 else 1.0
    H = np.full_like(w, k_sign, dtype=np.complex128)
    for zi, pi in zip(z_splits, p_splits):
        _, Hi = freqs_zpk(zi, pi, k_part, worN=w)
        H *= Hi
    return w, H


def design_all_filters():
    """Projetar todos os quatro filtros analógicos na forma ZPK e avaliar as respostas em frequência."""
    Apass = 5.0  # ondulação (ripple) máxima na banda passante (dB)
    Astop = 80.0  # atenuação mínima na banda de rejeição (dB)

    # 1) Elíptico passa-baixas
    Fp = 100.0
    Wp_lp = 2.0 * np.pi * Fp
    Fr = 120.0
    Wr_lp = 2.0 * np.pi * Fr
    N_lp, Wp_lp_out = ellipord(Wp_lp, Wr_lp, Apass, Astop, analog=True)
    z1, p1, k1 = ellip(N_lp, Apass, Astop, Wp_lp_out, btype="lowpass", analog=True, output="zpk")
    w1, H1 = freqs_zpk(z1, p1, k1, worN=1000)

    # 2) Elíptico passa-altas
    Fr = 100.0
    Wr_hp = 2.0 * np.pi * Fr
    Fp = 120.0
    Wp_hp = 2.0 * np.pi * Fp
    N_hp, Wp_hp_out = ellipord(Wp_hp, Wr_hp, Apass, Astop, analog=True)
    z2, p2, k2 = ellip(N_hp, Apass, Astop, Wp_hp_out, btype="highpass", analog=True, output="zpk")
    w2, H2 = freqs_zpk(z2, p2, k2, worN=1000)

    # 3) Elíptico passa-faixa
    Fr1, Fp1, Fp2, Fr2 = 10.0, 20.0, 120.0, 140.0
    Wr_bp = [2.0 * np.pi * Fr1, 2.0 * np.pi * Fr2]
    Wp_bp = [2.0 * np.pi * Fp1, 2.0 * np.pi * Fp2]
    N_bp_e, Wp_bp_out = ellipord(Wp_bp, Wr_bp, Apass, Astop, analog=True)
    z3, p3, k3 = ellip(
        N_bp_e, Apass, Astop, Wp_bp_out, btype="bandpass", analog=True, output="zpk"
    )
    w3, H3 = freqs_zpk(z3, p3, k3, worN=1000)

    # 4) Butterworth passa-faixa (usar ZPK + freqs_zpk em blocos para estabilidade na ordem 86)
    N_bp_b, Wn_bp = buttord(Wp_bp, Wr_bp, Apass, Astop, analog=True)
    z4, p4, k4 = butter(N_bp_b, Wn_bp, btype="bandpass", analog=True, output="zpk")
    w4, H4 = freqs_zpk_stable(z4, p4, k4, worN=np.logspace(-2, 4, 2000))

    return {
        "Apass": Apass,
        "Astop": Astop,
        "lp": (N_lp, z1, p1, k1, w1, H1, Wp_lp, Wr_lp),
        "hp": (N_hp, z2, p2, k2, w2, H2, Wp_hp, Wr_hp),
        "bp_ellip": (N_bp_e, z3, p3, k3, w3, H3, Wp_bp, Wr_bp),
        "bp_butter": (N_bp_b, z4, p4, k4, w4, H4, Wp_bp, Wr_bp),
    }


def main():
    res = design_all_filters()
    Apass = res["Apass"]
    Astop = res["Astop"]

    N_lp, z1, p1, k1, w1, H1, Wp_lp, Wr_lp = res["lp"]
    print(f"Lowpass Elliptic:   N={N_lp}, order={len(p1)}")
    ak_plotFrequencyResponseAndMask(
        H1, w1, Apass, Astop, Wp_lp, Wr_lp, "lowpass", title="Lowpass Elliptic (N=8)"
    )

    N_hp, z2, p2, k2, w2, H2, Wp_hp, Wr_hp = res["hp"]
    print(f"Highpass Elliptic:  N={N_hp}, order={len(p2)}")
    ak_plotFrequencyResponseAndMask(
        H2, w2, Apass, Astop, Wp_hp, Wr_hp, "highpass", title="Highpass Elliptic (N=8)"
    )

    N_bp_e, z3, p3, k3, w3, H3, Wp_bp, Wr_bp = res["bp_ellip"]
    print(f"Bandpass Elliptic:  N={N_bp_e}, order={len(p3)}")
    ak_plotFrequencyResponseAndMask(
        H3, w3, Apass, Astop, Wp_bp, Wr_bp, "bandpass", title="Bandpass Elliptic (N=16)"
    )

    N_bp_b, z4, p4, k4, w4, H4, Wp_bp, Wr_bp = res["bp_butter"]
    print(f"Bandpass Butterworth: N={N_bp_b}, order={len(p4)}")
    _, ax1, _ = ak_plotFrequencyResponseAndMask(
        H4, w4, Apass, Astop, Wp_bp, Wr_bp, "bandpass", title="Bandpass Butterworth (N=86)"
    )
    ax1.set_xlim(1e-2, 1e4)
    ax1.set_ylim(-150, 0)

    plt.show()


if __name__ == "__main__":
    main()

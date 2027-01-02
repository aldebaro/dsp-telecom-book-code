import numpy as np

zeta = 0.5  # fator de amortecimento, por exemplo, sqrt(2)/2 = 0.707
wn = 2  # frequência natural em rad/s
epsilon = 0.05  # tolerância para o tempo de acomodação (5% neste caso)
tp_factor = np.pi / np.sqrt(1 - zeta**2)  # depende apenas de zeta
tp = tp_factor / wn  # tempo de pico
tr_factor = 2.23 * zeta**2 - 0.078 * zeta + 1.12  # apenas zeta
tr = tr_factor / wn  # tempo de subida
ts_factor = -np.log(epsilon * np.sqrt(1 - zeta**2)) / zeta  # apenas zeta
ts = ts_factor / wn  # tempo de acomodação
ov = np.exp(
    -(zeta * np.pi) / np.sqrt(1 - zeta**2)
)  # sobressinal (depende apenas de zeta)
bw_factor = np.sqrt(
    1 - 2 * zeta**2 + np.sqrt(2 - 4 * zeta**2 + 4 * zeta**4)
)  # apenas zeta
wc = wn * bw_factor  # frequência de corte=largura de banda de 3 dB (em radianos/segundo)

# Verifica se a frequência de corte wc corresponde a um ganho de -3 dB
s = 1j * wc  # definir s = j wc
Hs = (wn**2) / (s**2 + 2 * zeta * wn * s + (wn**2))  # função de sistema
gain_at_wc = 20 * np.log10(abs(Hs))  # a resposta é -3.0103 dB

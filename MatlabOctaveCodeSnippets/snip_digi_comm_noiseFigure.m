GdB=[-0.5, 25, -0.8, -7, 30]; %ganhos em dB
NF=[0.5, 3, 0.8, 7, 5.5]; %figura de ruído (sempre em dB)
G=10.^(0.1*GdB); %ganhos em escala linear
F=10.^(0.1*NF); %fator de ruído (sempre em escala linear)
[Fcascade, Gcascade]=ak_friisCascadeNoiseFactor(F, G); %Equação de Friis.
GcascadedB = 10*log10(Gcascade) %converter de volta para dB
NFcascade = 10*log10(Fcascade) %converter para NF (em dB)

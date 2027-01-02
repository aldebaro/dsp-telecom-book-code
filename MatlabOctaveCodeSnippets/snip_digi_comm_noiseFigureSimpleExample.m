G=[200 20]; F=[3 4]; %ganhos e fatores de ruído (escala linear)
%G=[20 200]; F=[4 3]; %gains and noise factors (alternative order)
[Fcascade, Gcascade]=ak_friisCascadeNoiseFactor(F, G) %equivalente
Pin_s = 100; %potência do sinal de interesse na entrada
Pin_t = 2; %potência do ruído térmico de entrada
Pout_s = Pin_s * Gcascade %potência do sinal de interesse na saída
Pout_t = Gcascade * Fcascade * Pin_t %potência do ruído em cascata
Gcascade_dB = 10*log10(Gcascade)
NFcascade = 10*log10(Fcascade)
SNRin_dB = 10*log10(Pin_s/Pin_t)
SNRout_dB = SNRin_dB - NFcascade
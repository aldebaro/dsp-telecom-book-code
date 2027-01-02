f_notch=60.0; % frequência notch em Hz
BW_3dB=4;  % Largura de banda de 3 dB em Hz
Fs=400; % frequência de amostragem em Hz
Omega_0=2*pi*(f_notch/Fs); % frequência angular digital
r=exp(-(BW_3dB/Fs)*pi); % raio dos polos
notch_zeros = [1*exp(1i*Omega_0) 1*exp(-1i*Omega_0)];                
notch_poles = [r*exp(1i*Omega_0) r*exp(-1i*Omega_0)];
Bz_notch=poly(notch_zeros); % numerador B(z)
Az_notch=poly(notch_poles); % denominador A(z)
freqz(Bz_notch, Az_notch) % mostrar resposta em frequência

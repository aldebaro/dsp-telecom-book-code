Fs = 44100; %freq. de amostragem (todas as freqs. em Hz)
N  = 100;   %ordem do filtro (N+1 coeficientes)
Fc1  = 8400;  % Primeira frequência de corte
Fc2  = 13200; % Segunda frequência de corte
B  = fir1(N, [Fc1 Fc2]/(Fs/2), 'stop', hamming(N+1));


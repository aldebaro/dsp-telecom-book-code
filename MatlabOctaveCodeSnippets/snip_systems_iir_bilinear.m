%% Especificações da banda passante dadas em tempo discreto:
Wp = pi*[0.2 0.4];   % Frequências da banda passante (rad)
Wr = pi*[0.1 0.5];     % Frequências da banda de rejeição (rad)
Apass = 3;           % Atenuação máxima (ondulação) na banda passante (dB)
Astop = 30;          % Atenuação mínima na banda de rejeição (dB)
%% Escolhe uma frequência de amostragem conveniente
Fs=0.5; % em Hertz
%% Mapeia de tempo discreto para tempo contínuo usando pré-distorção (pre-warping)
wp=2*Fs*tan(Wp/2); % em rad/s
wr=2*Fs*tan(Wr/2); % em rad/s
%% Projetar filtro analógico (usar 's' para impor tempo contínuo)
[N,w_design] = cheb2ord(wp,wr,Apass,Astop,'s')%encontrar a ordem do filtro
[Bs,As]=cheby2(N,Astop,w_design,'bandpass','s') %obter H(s) = Bs/As
figure(1), freqs(Bs,As) %plotar a resposta em frequência de H(s)
%% Converter para tempo discreto usando bilinear
[Bz,Az]=bilinear(Bs,As,Fs) %obter H(z) a partir de H(s) com Fs dado
%% Verifica alguns resultados:
figure(2), freqz(Bz,Az) %plotar DTFT de H(z). Verificar valores em Wp e Wr
s=1j*wp; Hs_at_wp=20*log10(abs(polyval(Bs,s)./polyval(As,s)))%corte
z=exp(1j*Wp); H_at_Wp=20*log10(abs(polyval(Bz,z)./polyval(Az,z)))
z=exp(1j*Wr); H_at_Wr=20*log10(abs(polyval(Bz,z)./polyval(Az,z)))
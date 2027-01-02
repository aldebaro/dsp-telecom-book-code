%% Especificações dadas em tempo contínuo:
Fp = 100;        % Frequência da banda passante (Hz)
Fr = 150;        % Frequência da banda de rejeição (Hz)
Apass = 4;           % Atenuação máxima (ondulação) na banda passante (dB)
Astop = 20;          % Atenuação mínima na banda de rejeição (dB)
Fs=500; % em Hertz
%% Converter para tempo discreto usando a relação fundamental w = W Fs
Wp=2*pi*Fp/Fs; %em rad
Wr=2*pi*Fr/Fs; %em rad
%% Converter para tempo contínuo usando pré-distorção. Pode-se escolher outro Fs
Fs2=0.5; %poderia continuar com Fs=500, mas ilustrará um novo valor
wp=2*Fs2*tan(Wp/2); % em rad/s
wr=2*Fs2*tan(Wr/2); % em rad/s
%% Projetar filtro analógico (usar 's' para impor tempo contínuo)
[N,w_passband]=ellipord(wp,wr,Apass,Astop,'s') %encontrar a ordem do filtro
[Bs,As]=ellip(N,Apass,Astop,w_passband,'s') %obter H(s) = Bs/As
%% Converter para tempo discreto usando bilinear
[Bz,Az]=bilinear(Bs,As,Fs2) %obter H(z) a partir de H(s) com Fs dado
%% Verifica alguns resultados:
%freqz(Bz,Az) %plotar a DTFT de H(z). Agora verifique os valores em Wp e Wr:
s=1j*wp; Hs_at_wp=20*log10(abs(polyval(Bs,s)/polyval(As,s)))
s=1j*wr; Hs_at_wr=20*log10(abs(polyval(Bs,s)/polyval(As,s)))
z=exp(1j*Wp); Hz_at_Wp=20*log10(abs(polyval(Bz,z)/polyval(Az,z)))
z=exp(1j*Wr); Hz_at_Wr=20*log10(abs(polyval(Bz,z)/polyval(Az,z)))
%% Deixe o software fazer todo o trabalho duro (ocultando o "bilinear"):
[N,W_passband]=ellipord(Wp/pi,Wr/pi,Apass,Astop); %filtro digital 
[Bz2,Az2]=ellip(N,Apass,Astop,W_passband) %obtém o mesmo H(z)
Apass=5; %ondulação (ripple) máxima na banda passante (dB)
Astop=40; %atenuação mínima na banda de rejeição (dB)
Fs=500; % frequência de amostragem
Wr1=10/(Fs/2); %frequências normalizadas (de 0 a 1):
Wp1=20/(Fs/2); %as frequências em Hz são divididas por ...
Wp2=120/(Fs/2);%a frequência de Nyquist Fs/2
Wr2=140/(Fs/2);
[N,Wp]=ellipord([Wp1 Wp2],[Wr1 Wr2],Apass,Astop) %order,Wp
[z,p,k]=ellip(N,Apass,Astop,Wp); %projetar filtro digital
[B, A]=zp2tf(z,p,k); %zero-polo para função de transferência


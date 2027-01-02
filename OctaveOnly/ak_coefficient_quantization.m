clear all, close all
%projetar filtro digital elíptico passa-faixa
Apass=5; %ondulação (ripple) máxima na banda passante
Astop=80; %atenuação mínima na banda de rejeição
Fs=500; % frequência de amostragem
Wr1=10/(Fs/2); 
Wp1=20/(Fs/2); 
Wp2=120/(Fs/2);
Wr2=140/(Fs/2);

[N, Wp] = ellipord([Wp1 Wp2], [Wr1 Wr2], Apass, Astop) %encontrar a ordem
[z,p,k]=ellip(N,Apass,Astop,Wp); %projetar filtro digital elíptico
[B, A]=zp2tf(z,p,k); %converter zp para função de transferência

%[B, A] = bilinear(Bs, As, 2);

%estuda a quantização dos coeficientes do filtro
% o número b de bits é b = is + ds + 1
is=4; % número de bits para a parte inteira
ds=5; % número de bits para a parte decimal

Bq=fixed(is,ds,B);
Aq=fixed(is,ds,A);

zplane(B,A);
plot(real(Bq),imag(Bq),'x')
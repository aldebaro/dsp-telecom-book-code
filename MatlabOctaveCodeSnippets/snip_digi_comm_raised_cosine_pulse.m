Tsym = 1/8000; % Período de símbolo (s)
Fs = 24000; % Frequência de amostragem. Sobreamostragem de 3
r = 0.5; % Fator de roll-off
P = 31; % Duração do pulso em amostras, um inteiro ímpar
L = Tsym*Fs; %fator de sobreamostragem
groupDelay = (P-1)/(2*L); %atraso de grupo em amostras
%1) Versão em tempo contínuo:
t = -groupDelay*Tsym:1/Fs:groupDelay*Tsym; %Tempo de amostragem
p = (sin(pi*t/Tsym)./(pi*t/Tsym)).*(cos(r*pi*t/Tsym)./ ...
    (1-(2*r*t/Tsym).^2));
p(1:L:end)=0; %corrigir erros numéricos: forçar zeros
p(groupDelay*L+1)=1; %recuperar o valor devido a 0/0
%2) Versão em tempo discreto: (requer apenas L e r)
n = -groupDelay*L:groupDelay*L; %Instantes de amostragem
p2 = (sin(pi*n/L)./(pi*n/L)).*(cos(r*pi*n/L) ./ ...
(1-(2*r*n/L).^2));
p2(1:L:end)=0; %corrigir erros numéricos: forçar zeros
p2(groupDelay*L+1)=1; %recuperar o valor devido a 0/0
%3) Usar Matlab em vez disso (não disponível no Octave):
%p3 = rcosine(1,L,'fir/normal',r,groupDelay);
%4) Usar a função auxiliar ak_rcosine (ela imita a sintaxe do Matlab)
p4 = ak_rcosine(1,L,'fir/normal',r,groupDelay);
%plotar para comparar duas versões (devem ser iguais):
plot(p,'-+'),hold on,plot(p2,'r'),legend('Ver 1','Ver 2')
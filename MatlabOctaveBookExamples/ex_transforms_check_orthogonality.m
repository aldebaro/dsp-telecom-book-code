if 1 %escolha entre duas opções
    f0 = 980;   %frequência da primeira senoide (em telecom, do bit 0)
    f1 = 1180;   %frequência da 2ª senoide (em telecom, do bit 1)
else %outro exemplo
    f0 = 1650; %1ª senoide
    f1 = 1850; %2ª senoide
end
Fs=9600; %frequência de amostragem assumida
sumSinusoidFrequency = f0+f1;
subtractSinusoidFrequency = f1-f0;
%reduzir números para formas racionais
[m,n]=rat(sumSinusoidFrequency/Fs)
[p,q]=rat(subtractSinusoidFrequency/Fs)
Nmin = lcm(n,q) %encontrar o mínimo múltiplo comum
disp(['Minimum common period: ' num2str(Nmin)])
T_duration = Nmin / Fs; %duração mínima em segundos
%disp(['Maximum symbol rate: ' num2str(1/T_symbolDuration) ' bauds'])
%% Verifica se o produto das duas senoides é realmente ortogonal
Tsum = 1 / sumSinusoidFrequency;
Tsub = 1 / subtractSinusoidFrequency;
disp('Numbers below should be integers:')
T_duration/Tsum
T_duration/Tsub
Ts=1/Fs; %intervalo de amostragem
t = 0:Ts:T_duration-Ts; %gerar tempo (discreto)
%use sin ou cos com fase arbitrária
b0 = sin(2*pi*f0*t+4)';  %vetor coluna
b1 = sin(2*pi*f1*t)';  %vetor coluna
normalizedInnerProduct = sum(b0.*b1) / length(b0) %produto interno
if (abs(normalizedInnerProduct) > 1e-13)
    error('not orthogonal! should not happen!');
end
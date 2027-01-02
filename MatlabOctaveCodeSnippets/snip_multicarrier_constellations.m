%Script constellations.m
%Normalização das constelações de transmissão
clear all; close all;

%1) Projetar constelações com codificação Gray
M = 4;
x = [0:M-1];
cons4 = pammod(x,M,[],'gray');

M = 2^3;
x = [0:M-1];
cons8 = qammod(x,M,[],'gray');

%2) Normalizar para ter potência igual a um
%(note que os passos 2 e 3 poderiam ser agrupados)
cons4 = cons4 / sqrt(mean(abs(cons4).^2));
cons8 = cons8 / sqrt(mean(abs(cons8).^2));

%3) Encontrar novos fatores de escala e constelações
%potências médias originais:
originalAveragePowers = [mean(abs(cons4).^2) mean(abs(cons8).^2) ...
    mean(abs(cons4).^2)]
targetPower = [4, 10, 20]
scaleFactors = sqrt(targetPower ./ originalAveragePowers )

cons_tone0 = scaleFactors(1) * cons4;
cons_tone1 = scaleFactors(2) * cons8;
cons_tone2 = scaleFactors(3) * cons4;

%4) Plotar as constelações com codificação Gray
M=4;
y = cons_tone0; %4-QAM
scatterplot(y,1,0,'b.'); % Pontos para os pontos.
% Inclui anotações de texto que numeram os pontos em binário.
hold on; % Garante que as anotações fiquem na mesma figura.
annot = dec2bin([0:length(y)-1],log2(M));
text(real(y)+0.4,imag(y),annot);
axis(4*[-1 1 -1 1]);
title('Constellation for Gray-Coded 4-QAM in tone 0');
hold off;

M=8;
y = cons_tone1; %8-QAM
scatterplot(y,1,0,'b.'); % Pontos para os pontos.
% Inclui anotações de texto que numeram os pontos em binário.
hold on; % Garante que as anotações fiquem na mesma figura.
annot = dec2bin([0:length(y)-1],log2(M));
text(real(y)+0.4,imag(y),annot);
axis(8*[-1 1 -1 1]);
title('Constellation for Gray-Coded 8-QAM  in tone 1');
hold off;

M=4;
y = cons_tone2; %4-QAM
scatterplot(y,1,0,'b.'); % Pontos para os pontos.
% Inclui anotações de texto que numeram os pontos em binário.
hold on; % Garante que as anotações fiquem na mesma figura.
annot = dec2bin([0:length(y)-1],log2(M));
text(real(y)+0.4,imag(y),annot);
axis(10*[-1 1 -1 1]);
title('Constellation for Gray-Coded 4-QAM in tone 2');
hold off;

%5) Para os bits B=[1011001] e usando o cursor de dados no Matlab, o
%os índices são:
index0 = 3; %10
index1 = 7; %110
index2 = 2; %01
%Entrada da IFFT, forçando simetria Hermitiana:
X = [cons_tone0(index0);
    cons_tone1(index1);
    cons_tone2(index2);
    conj(cons_tone1(index1))]
%FFT unitária:
[A, Ai]=ak_fftmtx(4,1);
x = Ai * X;
%limpar erros numéricos: saída da IFFT
x = real(x)

%6) Adicionar prefixo cíclico e estimar a potência
if 1
    %com CP
    x_cp = [x(3); x(4); x]
else
    %sem CP
    x_cp = x
end
%neste segmento a energia total pode ser estimada usando a integral
%da potência instantânea assumindo retângulos com amplitude 1 e base
%Ts, onde Ts é a frequência de amostragem
T = 2e-3; %2 ms
Ts = T/length(x_cp);
totalEnergy = Ts * sum(x_cp .^ 2);
totalTime = T; %
power = totalEnergy / totalTime
%você também pode notar que
power = mean(x_cp .^ 2)

%7) Altere o if acima para false (ou seja, para 0) e execute novamente.
%Note que Parseval valerá apenas quando não houver prefixo cíclico
powerInFrequency = mean(abs(X) .^ 2)


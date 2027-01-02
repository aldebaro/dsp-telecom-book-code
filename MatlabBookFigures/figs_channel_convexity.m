%% Usando apenas K=2 tons, mostra como a taxa varia com o
%alocação de potência. Também poderia mostrar para K=3 assumindo que
%o modem usaria sua potência total, de modo que:
%P3 = Pmax - P1 - P2
clear all
close all
format long %mostrar números escalonados com 15 dígitos
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Definições
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0 %escolhe o canal 1 ou 2
    Gk1 = 1e-3; %subcanal bom
    Gk2 = 1e-6; %subcanal ruim, mas a potência é dividida igualmente
else
    Gk1 = 1e-1; %subcanal bom
    Gk2 = 1e-10; %subcanal ruim, alocar mais potência ao subcanal 1
end
%ADSL tem potência máxima=110 mW, o que resulta em 110m/256 ~= 4.3e-4 W por
%tom neste caso. Como esta simulação adota K=2 tons, eu irei
%supor que a potência total seja 2*4.3e-4=8.6e-4~=1 mW, o que equivale a 0 dBm.
deltaf = 4.13125e3; %Espaçamento de frequência ADSL
symbolRate = 4000; %apenas para ajudar a calcular a taxa em bps
p_max = 1e-3; %potência máxima em Watts

%Assume -140 dBm/Hz como ruído de fundo (corresponde a 1e-17 W)
%porque 10*log10(1e-17/1e-3) = -140 dBm
noise_power = 1e-17 * deltaf; %deveria ser / em vez de * ?

%Criar uma grade de valores de potência no domínio dB, não linear
%adotar o nível máximo como a potência total de modo que um tom possa
%obter toda a potência total
max_power_dBmHz = 10*log10(p_max/1e-3);
min_power_dBmHz = max_power_dBmHz-50; %50 dB abaixo do máximo

n_power_levels  = 1000; %controla a grade usada para simulação
%reservar um nível para 0 Watts, portanto use n_power_levels-1
%use espaçamento linear no domínio em dB
delta_s=linspace(min_power_dBmHz,max_power_dBmHz,n_power_levels-2);
%converter para Watts: dBm = 10 log10 (W/1e-3) e pré-anexar 0 Watts e
%também inclui metade de p_max
delta_s = [0 p_max/2 (1e-3 * (10.^ (delta_s/10)))];
delta_s = sort(delta_s); %devido à inclusão de p_max/2
%corrigir erros numéricos
delta_s(end) = p_max;

%% Criar a grade
[pk1,pk2] = meshgrid(delta_s, p_max-delta_s);
pk2=pk2'; %Truque para ter sempre pk1 + pk2 = p_max na grade

%supor que ambos os tons podem transmitir QAM (sem necessidade de PAM)
bitsk1 = log2(1 + (pk1*Gk1)/noise_power);
bitsk2 = log2(1 + (pk2*Gk2)/noise_power);

rate = symbolRate * (bitsk1 + bitsk2); %taxa em bps

% Criar figura
figure1 = figure;

% Criar eixos
axes1 = axes('Parent',figure1);
hold(axes1,'on');
meshc(pk1*1e3,pk2*1e3,rate*1e-3); %organizar adequadamente as potências e a taxa
xlabel('X: power for tone k=0 (mW)')
ylabel('Y: power for tone k=1 (mW)')
zlabel('Rate (kbps)')
%colorbar
view(axes1,[-103.439226519337 22.2106846926689]);
axis tight; hold on
grid

%encontrar o máximo
maxRate = max(rate(:));
[maxndx1,maxndx2] = find (rate == maxRate, 1, 'first');
bestpk1 = pk1(maxndx1,maxndx2);
bestpk2 = pk2(maxndx1,maxndx2);
maxRate

bitsk1 = log2(1 + (bestpk1*Gk1)/noise_power)
bitsk2 = log2(1 + (bestpk2*Gk2)/noise_power)
symbolRate * (bitsk1 + bitsk2) %deve coincidir com maxRate

handler = plot3(bestpk1*1e3,bestpk2*1e3,maxRate*1e-3,'rh','markersize',16);
makedatatip(handler,[1]); %há apenas um ponto em plot3
%writeEPS('convexity2Tones','font12Only');
writeEPS('convexity2Tones','none');

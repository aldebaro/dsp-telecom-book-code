function [powerPerTone,powerWaterlevel,SNR] = ...
    ak_simplewaterfill(g,noisePowerPerTone,totalPower,gap)
%function [powerPerTone,powerWaterlevel,SNR]=
%   ak_simplewaterfill(g,noisePowerPerTone,totalPower,gap)
% Entradas:
%  g - magnitude ao quadrado da resposta em frequência do canal
%  noisePowerPerTone - potência do ruído por tom (array escalar
%                     com a mesma dimensão de g)
%  totalPower  potência total (ou energia)
%  gap - gap (não em dB, mas em escala linear). O valor padrão é 1
% Saídas:
%  powerPerTone - alocação ótima de potência por tom
%  waterlevel - nível de potência (não PSD) do enchimento de água (water filling)
%  SNR - relação sinal-ruído em escala linear (não em dB)
% Assume que todos os canais são do mesmo tipo (por exemplo,
% PAM ou QAM) e têm a mesma dimensão (1 ou 2)
%Exemplo:
%N0 = 1e-3;  %W/Hz, unilateral noise PSD
%deltaF = 5; %subchannel BW in Hz
%noisePowerPerTone = N0*deltaF; %noise power (in W) per tone
%totalPower = 240e-3; %total power in Watts to be allocated
%K=4; %number of subchannels
%magResponse=0.5; %assume a flat fading channel
%g = (magResponse^2)*ones(1,K); %channel squared magnitudes
%[powerPerTone,powerWaterlevel,SNRk]= ...
%    ak_simplewaterfill(g,noisePowerPerTone,totalPower)
if nargin < 4
    gap=1; %valor padrão, que corresponde a não usar uma lacuna
end
%garantir que g seja um vetor linha para poder usar fliplr
g=transpose(g(:));%gera um vetor coluna e transpõe
gnormalized=g./noisePowerPerTone; %normalizar
% aplicar preenchimento por água (waterfilling):
[gn_sorted, Index]=sort(gnormalized);  % ordena o ganho
gn_sorted = fliplr(gn_sorted);% inverte para obter o maior
Index = fliplr(Index);        % também inverte o índice
currentNumberOfUsedTones = length(g);
%número de subcanais com ganho zero:
num_zero_gn = length(find(gn_sorted == 0));
% Número de canais utilizados, começa em Ntot - num_zero_gn
currentNumberOfUsedTones=currentNumberOfUsedTones - ...
    num_zero_gn;
while(1) %fazer até break
    powerWaterlevel=1/currentNumberOfUsedTones * (totalPower+...
        gap*sum(1./gn_sorted(1:currentNumberOfUsedTones )));
    % s_min ocorre no pior canal
    s_min=powerWaterlevel-gap/gn_sorted(currentNumberOfUsedTones);
    if (s_min<0)
        % Se a potência for negativa, continue com menos canais
        currentNumberOfUsedTones=currentNumberOfUsedTones-1;
    else
        break; %Finalizar se todos os valores de potência forem positivos
    end
end
%calcular a distribuição final de potência:
S_used_tones = powerWaterlevel-gap./gn_sorted(1:currentNumberOfUsedTones);
%distribuição final de potência, com os tons na ordenação original
powerPerTone = zeros(size(g));
powerPerTone(Index(1:currentNumberOfUsedTones)) = S_used_tones;
SNR = powerPerTone.*gnormalized;
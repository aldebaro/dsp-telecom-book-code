function dist = ak_distanceCost231(hbs,hms,freq,pathLossdB,category)
% function dist=ak_distanceCost231(hbs,hms,freq,pathLossdB,category)
%Retorna a distância para uma dada atenuação, com base em COST231-Hata 
%modelo.
%      dist - distância entre antenas [m]
%           1000 <= dis <= 20,000 m
%      hbs - altura efetiva da antena da estação rádio base [m]
%           30 <= hbs <= 200 m
%      hms - altura da antena da estação móvel [m]
%           1 <= hms <= 10 m
%      freq - frequência [MHz]
%           1500 <= freq <= 2000 MHz
%      pathLossdB - atenuação do sinal de rádio [dB]
%      category - tipo de categoria: {1, 2}
%           1 - cidade de médio porte e subúrbio, 2 - área metropolitana
%   Baseado no código de Michal Bok, PWr 2008
if((min(freq)<1500)||(max(freq)>2000))
    warning('required frequency = 1500 <= f <= 2000 MHz');
end
if((min(hbs)<30)||(max(hbs)>200))
    warning('Base station antenna height = 30 <= hbs <= 200 m');
end
if((min(hms)<1)||(max(hms)>10))
    warning('Mobile station antenna height must be 1 <= hms <= 10 m');
end
if((category~=1) && (category~=2))
    error('Required category is 1 or 2');
end
%valor que depende de hms e da frequência:
a_hms_f = (1.1 * log10(freq) - 0.7) * hms - (1.56 * log10(freq)-0.8);
if(category==1)
    C = 0;
elseif(category==2)
    C = 3;
end
log10dist =  (pathLossdB - 46.3 - 33.9 * log10(freq) + ...
    13.82 * log10(hbs) + a_hms_f - C) / (44.9 - 6.55 * log10(hbs));
dist = (10^log10dist)*1000; %converter de km para m
if((min(dist)<1e3)&&(max(dist)>20e3))
    warning('Model is valid for distances between antennas = 1 <= d <= 20 km');
end

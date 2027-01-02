function pathLossdB = ak_pathLossCost231(hbs,hms,freq,dist,category)
% function pathLossdB=ak_cost231model(hbs, hms, freq, dist, category)
%COST231Hata - retorna a atenuação do sinal baseada no Modelo COST231-Hata
%      pathLossdB - atenuação do sinal de rádio [dB]
%      hbs - altura efetiva da antena da estação rádio base [m]
%           30 <= hbs <= 200 m
%      hms - altura da antena da estação móvel [m]
%           1 <= hms <= 10 m
%      freq - frequência [MHz]
%           1500 <= freq <= 2000 MHz
%      dist - distância entre antenas [km]
%           1 <= dis <= 20 km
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
if((min(dist)<1)||(max(dist)>20))
    warning('Required distance between antennas = 1 <= d <= 20 km');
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
pathLossdB = 46.3 + 33.9 * log10(freq) - 13.82 * log10(hbs) - ...
    a_hms_f + (44.9 - 6.55 * log10(hbs)) * log10(dist) + C;
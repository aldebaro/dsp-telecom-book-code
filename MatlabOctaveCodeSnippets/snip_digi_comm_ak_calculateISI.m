p=[2 1 3 0 3]; %pulso formatador
symbols=[3 -1 3 1]; %símbolos usados para todos os gráficos
L=2; %fator de sobreamostragem
N0=2; %amostra para começar a obter os símbolos
[isi,signalParcels] = ak_calculateISI(symbols, p, L, N0)


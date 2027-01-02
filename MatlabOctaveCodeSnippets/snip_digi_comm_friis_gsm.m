c=299792458; %velocidade da luz, aproximadamente 3e8 (metros/segundo)
frequencies=[900 1800 2100 2500]; %frequências de interesse (MHz)
Prx=-102; %sensibilidade padronizada do receptor para GSM (dBm)
EIRP=40.8; %potência isotropicamente radiada equivalente do transmissor (dBm)
Grx=-3; %ganho da antena receptora (dBi)
Lcables=4; %perda total de cabo alimentador, considerando tanto Tx quanto Rx (dB)
Loss=EIRP+Grx-Prx-Lcables; %perda de percurso máxima permitida (dB)
Loss_linear=10^(0.1*Loss); %converter de dB para escala linear
hbs=53; %altura efetiva da antena da estação rádio base [m]
hms=1.5; %altura da antena da estação móvel [m]
category=1; %1: cidade de médio porte/suburbana ou 2: área metropolitana
for i=1:4
    f=frequencies(i); %escolha uma frequência
    d_fs=sqrt(Loss_linear)*c/(4*pi*f*1e6); %encontrar a distância máxima
    d_cost=ak_distanceCost231(hbs, hms, f, Loss, category); %COST
    disp([num2str(f) ' MHz, FS=' num2str(d_fs/1e3) ' and COST=' ...
        num2str(d_cost/1e3) ' km']) %mostra ambas as distâncias
end
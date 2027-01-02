hbs=30; %altura efetiva da antena da estação rádio base [m]
hms=1.5; %altura da antena da estação móvel [m]
freq=950; %frequência [MHz]
category=1; %1: cidade de médio porte/suburbana ou 2: área metropolitana
sensitivity=-102; %sensibilidade padronizada do receptor para GSM (dBm)
Ptx=45; %potência do transmissor (dBm)
Gtx=10; %ganho da antena transmissora (dBi)
Grx=-3; %ganho da antena receptora (dBi)
losses=5; %perdas totais de cabo alimentador + conectores, tanto em Tx quanto em Rx (dB)
margin=12; %margem de enlace (dB)
EIRP=Ptx+Gtx-losses; %EIRP incorporando perdas (dBm)
minRxPower=sensitivity+margin-Grx; %potência mínima em Rx (dBm)
admissibleLoss=EIRP-minRxPower %perda de percurso máxima permitida (dB)
dist=ak_distanceCost231(hbs,hms,freq,admissibleLoss,category); % (m)
disp(['COST-231: ' num2str(freq) ' MHz => ' ...
        num2str(dist/1e3) ' km']) %mostra a distância

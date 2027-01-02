hbs=30; %altura efetiva da antena da estação rádio base [m]
hms=1.5; %altura da antena da estação móvel [m]
freq=900; %frequência [MHz]
category=1; %1: cidade de médio porte/suburbana ou 2: área metropolitana
Gtx=6; %ganho da antena transmissora (dBi)
Grx=-2; %ganho da antena receptora, negativo devido à perda corporal (dBi)
lossesTx=3; %perdas totais de cabo alimentador + conectores em Tx (dB)
margin=12; %margem de enlace para combater desvanecimento, etc. (dB)
NFrx=6; %figura de ruído do receptor (dB)
N0=-174 %valor da PSD do piso de ruído térmico (ou de fundo) (dBm/Hz)
BW=25e3; %largura de banda equivalente de ruído do receptor (Hz)
distance=1; %distância entre antenas (alcance)(km)
SNRmin=18; %SNR mínima para operação adequada na saída do AFE (dB)
%% Cálculos:
pathLoss=ak_pathLossCost231(hbs,hms,freq,distance,category); % (dB)
Pnoise_rx=N0+10*log10(BW); %potência do ruído no receptor (dBm)
SNRin=SNRmin+NFrx; %SNR na entrada do AFE do receptor (dB)
Prx=SNRin+Pnoise_rx %potência do sinal de interesse no receptor (dBm)
requiredEIRP=Prx-Grx+pathLoss+margin; %EIRP mínimo (dBm)
Ptx=requiredEIRP-Gtx+lossesTx; %obs: EIRP incorporou lossesTx (dBm)
disp(['COST-231: ' num2str(freq) ' MHz ==> Ptx = ' ...
    num2str(Ptx) ' dBm']) %mostra a potência mínima do transmissor
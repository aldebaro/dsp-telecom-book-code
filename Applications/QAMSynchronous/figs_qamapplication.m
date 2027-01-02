%gera todas as figuras de interesse com exemplo
%de transmissão digital
dt_setGlobalConstants %definir variáveis globais
showPlots=0; %mostra os gráficos e pausa em cada um
shouldWriteEPS=1; %gravará um arquivo EPS com cada gráfico
temp=rand(Nbits,1); %números aleatórios ~[0,1]
txBitStream=temp>0.5; %bits: 0 ou 1
s=ak_transmitter(txBitStream); %transmissor
r=dt_channel(s);
rxBitStream=ak_receiver(r); %receptor
%estimar BER (ambos os vetores devem ter o mesmo comprimento)
BER=ak_estimateBERFromBits(txBitStream, rxBitStream)
baud = Fs/L %taxa de símbolos em bauds
rate_bps = baud*b %taxa de bits em bps
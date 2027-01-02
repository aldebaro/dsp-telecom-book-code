%Exemplo de transmissão digital
dt_setGlobalConstants %definir variáveis globais
temp=rand(Nbits,1); %números aleatórios ~[0,1[
txBitStream=temp>0.5; %bits: 0 ou 1
s=ak_transmitter(txBitStream); %transmissor
%escolha o canal:
if useIdealChannel==1
    r=s;
else
    r=dt_channel(s);
end
rxBitStream=ak_receiver(r); %receptor
%estimar BER (ambos os vetores devem ter o mesmo comprimento)
BER=ak_estimateBERFromBits(txBitStream, rxBitStream)
baud = Fs/L  %taxa de símbolos (bauds)
rate_bps = baud*b  %taxa (bits por segundo)
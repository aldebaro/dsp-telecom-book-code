%Exemplo de transmissão digital (parte da aplicação QamSynchronous)
dt_setGlobalConstants %definir variáveis globais, script no código complementar
temp=rand(Nbits,1); %números aleatórios ~[0,1]
txBitStream=temp>0.5; %bits (0 ou 1) como um vetor coluna
s=ak_transmitter(txBitStream); %transmissor
%escolha o canal:
if useIdealChannel==1
    r=s;
else
    r=dt_channel(s);
end
%rxBitStream=ak_receiver(r, phaseCorrection); %receiver
rxBitStream=ak_receiver(r); %receptor
%estimar BER (ambos os vetores devem ter o mesmo comprimento)
BER=ak_estimateBERFromBits(txBitStream, rxBitStream)
baud = Fs/L
rate_bps = baud*b


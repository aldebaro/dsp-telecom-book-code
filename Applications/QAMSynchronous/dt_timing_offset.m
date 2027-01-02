%Exemplo de receptor com deslocamento de temporização, ou seja, recuperando os símbolos
%em instantes de tempo errados
dt_setGlobalConstants %definir variáveis globais
% o script dt_setGlobalConstants.m chamado acima define a variável
% delayInSamples para 0. Aqui adicionamos uma perturbação aleatória, para simular
% um erro no receptor.
%showPlots=1; %disable plots
%delayInSamples = L/2; %high BER
delayInSamples = 15; %BER de 0.0402 assumindo os parâmetros padrão

temp=rand(Nbits,1); %números aleatórios ~[0,1]
txBitStream=temp>0.5; %bits: 0 ou 1
[s, symbols]=ak_transmitter(txBitStream); %transmissor
%escolha o canal:
if useIdealChannel==1
    r=s;
else
    r=dt_channel(s);
end
[rxBitStream, ys]=ak_receiver(r); %receptor
%estimar BER (ambos os vetores devem ter o mesmo comprimento)
BER=ak_estimateBERFromBits(txBitStream, rxBitStream)
baud = Fs/L  %taxa de símbolos (bauds)
rate_bps = baud*b  %taxa (bits por segundo)

if 1 %plotar símbolos Tx / Rx, na taxa de baud
    nn=100; %número de amostras iniciais a serem mostradas
    clf
    subplot(211),plot(real(ys(1:nn))), hold on
    plot(real(symbols(1:nn)),'xr'); 
    title('Symbols - real part'), grid
    legend('Received','Transmitted');    
    subplot(212),plot(imag(ys(1:nn))), hold on
    plot(imag(symbols(1:nn)),'xr');
    title('Symbols - imag part'), grid
end
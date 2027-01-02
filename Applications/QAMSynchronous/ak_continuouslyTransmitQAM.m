%transmissão contínua de QAM através do DAC da placa de som
%Os bits são organizados em quadros, com um preâmbulo.

dt_setGlobalConstants %definir variáveis globais
global showPlots txBitStream tailLength;

showPlots=0;
%use os mesmos dados para todos os quadros, para simplificar a estimação de BER
temp=rand(Nbits,1); %números aleatórios ~[0,1]
txBitStream=temp>0.5; %bits: 0 ou 1
tailLength = 10; %adicionar este número de símbolos ao final de cada quadro

%criar um preâmbulo baseado em uma sequência M. O código é de:
%Code\MatlabThirdPartyFunctions\mseq.m
preambleLength = 1023; %número aproximado de amostras do preâmbulo
powerVal=floor(log2(preambleLength+1)); %precisa ser uma potência de 2
preamble=mseq(2,powerVal);
preambleLength=length(preamble) %atualizar o valor do comprimento
Ec=mean(abs(const).^2); %constelação de energia em Joules
preamble = sqrt(Ec/mean(abs(preamble).^2))*preamble;%normalizar a energia
%não é possível enviar o preâmbulo assim porque tem largura de banda (BW) muito grande
upsampledPreamble=zeros(1,preambleLength*L); %pré-aloca espaço em memória
upsampledPreamble(1:L:end)=preamble ; %completar operação de upsampling

baud = Fs/L  %taxa de símbolos (bauds)
gross_rate_bps=baud*b  %taxa total (bps), informação e overhead
net_rate_bps=gross_rate_bps*(S/(S+preambleLength+tailLength)) %info.
while 1 %laço eterno. Interrompa com CTRL + C
    %fazer slice dos bits nos índices de símbolo:
    symbolIndicesTx = [ak_sliceBitStream(txBitStream, b) ...
        zeros(1,tailLength)]; %adicionar a cauda, sempre o primeiro símbolo
    symbols=const(symbolIndicesTx+1); %símbolos aleatórios
    x=zeros(1,(S+tailLength)*L); %pré-aloca espaço em memória
    x(1:L:end)=symbols; %completar operação de upsampling
    %Adicionar preâmbulo. Obs: se for QAM, yce é a envoltória complexa.
    yce=conv(htx,[upsampledPreamble x]);%convolução pelo pulso formatador
    %modular por portadora em wc rad:
    n=0:length(yce)-1; %eixo do "tempo"
    s=real(yce .* exp(j*wc*n)); %sinal transmitido
    s=s(:); %use vetor coluna
    %psd(s); pause
    sound(s,Fs); %enviar para o DAC da placa de som, não usar soundsc
end
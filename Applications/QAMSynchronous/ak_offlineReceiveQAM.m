dt_setGlobalConstants %definir variáveis globais
global txBitStream tailLength;

showPlots=1;%caso queira sobrescrever o valor em dt_setGlobalConstants
shouldWriteEPS=1; %gravar arquivos EPS de saída (com print -depsc)

[r,Fs2]=readwav('c:\temp\output.wav'); %arquivo com QAM / PAM gravado
if Fs2 ~= Fs
    error('Discrepant sampling frequency!') %apenas para verificar
end

%% Obter a envoltória complexa em banda base
r=r(:); %r é o sinal recebido. Certifique-se de que é um vetor coluna
yhilbert = conv(hhilbert,r); %Transformada de Hilbert
yhilbert(1:round((length(hhilbert)-1)/2))=[]; %remover o transitório
ya = r + j*yhilbert(1:length(r)); %sinal analítico
n=transpose(0:length(ya)-1); %gerar o eixo do "tempo"
ybb = ya.*exp(-j*wc*n); %conversão descendente de frequência (para banda base)
ybb_filtered = conv(ybb,hrx); %filtragem casada

%% Sincronização de temporização de símbolo: encontrar onde o preâmbulo começa
maxAbsR=-1; %correlação cruzada máxima, inicializar com valor negativo
%definir uma faixa de amostras para buscar (assumindo que um quadro válido não está longe
%do início do arquivo. Você pode aumentar o número abaixo:
windowSearchLength=2*L*(preambleLength + S + tailLength);
ws=ybb_filtered(1:windowSearchLength); %extrair segmento para trabalhar
for d=1:L %hipotetizar o melhor instante de amostragem (sincronismo de símbolo)
    temp=ws(d:L:end); %redução da taxa de amostragem (downsampling) de Fs para a taxa de bauds
    [R,lags]=xcorr(temp,preamble); %correlação cruzada com o preâmbulo
    maxR=max(abs(R)); %encontrar o máximo
    if (maxR > maxAbsR) %atualizar se for a melhor opção
        dbest = d;
        maxlag = lags(find(abs(R)==maxR,1)); %escolha o primeiro máximo
        maxAbsR = maxR;
    end
end
if showPlots==1 || shouldWriteEPS==1
    clf
    subplot(221)
    plot(0:length(r)-1,r);
    xlabel('n (samples)'), ylabel('x[n]')
    title('Received QAM signal');
    axis tight
    subplot(223)
    temp=ybb_filtered(dbest:L:end);%redução da taxa de amostragem (downsampling) de Fs para a taxa de bauds
    [R,lags]=xcorr(temp,preamble); %correlação cruzada com o preâmbulo
    plot(lags,real(R)) %plotar parte real da correlação cruzada
    title('Crosscorrelation: x[n] and preamble');
    xlabel('lag m'), ylabel('Real part of Rxy(m)'), grid
end

ys=ybb_filtered(dbest+maxlag*L:L:end); %amostrar à taxa de bauds
recoveredPreamble=ys(1:preambleLength); %obter o preâmbulo
recoveredSymbols=ys(preambleLength+1:preambleLength+S); %e símbolos

%% Compensa o ganho e a fase incorporados pelo canal
%corrigir o ganho e a fase usando a informação do preâmbulo:
gainPhaseAdjustment=mean(recoveredPreamble./preamble);
%phaseCorrection=mean(angle(recoveredPreamble)-angle(preamble))
%temp=recoveredPreamble*exp(-j*phaseCorrection); %only phase, no gain
%phaseCorrection=angle(gainPhaseAdjustment); %alternative
if showPlots==1 || shouldWriteEPS==1
    subplot(222)
    plot(real(recoveredSymbols), imag(recoveredSymbols), 'x', 'markersize',16);
    title('Received symbols before equalization'); grid
end
recoveredSymbols=recoveredSymbols/gainPhaseAdjustment;

%% Decisões (encontrar o símbolo da constelação mais próximo) e conversão de bits
if useQAM==1
    symbolIndicesRx=ak_qamdemod(recoveredSymbols,M);
else %não tenho certeza do porquê, mas a parte imaginária é grande (> 0.1)
    recoveredSymbols = real(recoveredSymbols); %descartar a parte imaginária
    symbolIndicesRx=ak_pamdemod(recoveredSymbols,M);
end
%converter de índices de símbolo para bits
rxBitStream = ak_unsliceBitStream(symbolIndicesRx, log2(M));
%estimar BER (ambos os vetores devem ter o mesmo comprimento)
BER=ak_estimateBERFromBits(txBitStream, rxBitStream)

baud = Fs/L  %taxa de símbolos (bauds)
gross_rate_bps = baud*b  %taxa total (bits por segundo), informação e overhead
net_rate_bps = gross_rate_bps * (S/(S+preambleLength+tailLength)) %apenas bits de informação

if showPlots==1 || shouldWriteEPS==1
    subplot(224)
    plot(real(recoveredSymbols), imag(recoveredSymbols), 'x', 'markersize',16);
    title('Equalized received symbols'); grid
    %Para tornar a figura mais alta e mais larga
    x=get(gcf, 'Position'); %obter a posição da figura na tela
    x(4)=floor(x(4)*1.4); %ajustar o tamanho tornando-o mais "alto"
    x(3)=floor(x(3)*1.4); %ajustar o tamanho tornando-o mais "largo"
    set(gcf, 'Position',x);
    if shouldWriteEPS == 1
        %em vez da figura abaixo, usarei uma figura pré-gerada
        writeEPS('qamOverSoundBoard_notused','font12Only')
    end
end

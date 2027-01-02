function [br, ys]=ak_receiver(r)
% function [br, ys]=ak_receiver(r)
%A partir do sinal recebido r, recupera o fluxo de bits br e o recebido
%símbolos ys, onde ys está na taxa de baud.

global showPlots hhilbert wc M hrx L S delayInSamples ...
    useQAM Fs shouldWriteEPS useIdealChannel phaseCorrection

r=r(:); %garantir que seja um vetor coluna
yhilbert = conv(hhilbert,r); %Transformada de Hilbert
yhilbert(1:round((length(hhilbert)-1)/2))=[]; %transitório
ya = r + j*yhilbert(1:length(r)); %sinal analítico
n=transpose(0:length(ya)-1); %eixo do "tempo"

ybb = ya.*exp(-j*wc*n); %conversão descendente (downconversion)

ybb_filtered = conv(ybb,hrx); %filtragem casada
delayInSamples=delayInSamples + round((length(hrx)-1)/2);

firstSample = delayInSamples; %para começar a obter os símbolos
ys=ybb_filtered(firstSample:L:end); %amostrar à taxa de bauds
ys=ys(1:S); %obter apenas os primeiros S símbolos

if useIdealChannel~=1
    %para diminuir o custo computacional, compensar o
    %fase da portadora após amostrar os símbolos, não em
    %frequência da portadora
    ys=ys * exp(-j*phaseCorrection);
end

if useQAM==1
    symbolIndicesRx=ak_qamdemod(ys,M);
else
    %não tenho certeza do porquê, mas a parte imaginária é grande (> 0.1)
    ys = real(ys); %descartar a parte imaginária
    symbolIndicesRx=ak_pamdemod(ys,M);
end
%converter de índices de símbolo para bits
br = ak_unsliceBitStream(symbolIndicesRx, log2(M));

%se o usuário quiser visualizar, organize as palavras-código binárias ao longo das colunas
%reshape(br,log2(M),length(br)/log2(M)); %coluna é uma palavra-código

if showPlots || shouldWriteEPS
    subplot(221)
    pwelch(r,[],[],[],Fs)
    title('PSD at receiver input');
    subplot(222)
    pwelch(ybb,[],[],[],Fs)
    title('PSD after downconversion');
    subplot(223)
    pwelch(ybb_filtered,[],[],[],Fs)
    title('PSD after matched filter');
    subplot(224)
    plot(real(ys), imag(ys), 'x', 'markersize',16);
    title('Received symbols'); grid
    if showPlots == 1
        pause
    end
    if shouldWriteEPS==1
        writeEPS('dt_rx_frequency','font12Only')
    end
end

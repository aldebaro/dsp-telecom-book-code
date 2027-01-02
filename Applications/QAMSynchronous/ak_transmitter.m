function [s,symbols]=ak_transmitter(bitStream)
% function [s,symbols]=ak_transmitter(bitStream)
%A partir do fluxo de bits de entrada (bitStream), cria os símbolos (symbols)
%amostrado à taxa de bauds Rsym e a forma de onda transmitida s, amostrada a
%a frequência de amostragem Fs, onde L=Rsym/Fs é a sobreamostragem

global b S L const showPlots htx wc delayInSamples Fs ...
    shouldWriteEPS

%assume que setGlobalConstants foi executada
%fazer slice dos bits nos índices de símbolo:
symbolIndicesTx = ak_sliceBitStream(bitStream, b);
symbols=const(symbolIndicesTx+1); %símbolos aleatórios
x=zeros(1,S*L); %pré-aloca espaço em memória
x(1:L:end)=symbols; %completar operação de upsampling
%Se for QAM, yce é a envoltória complexa:
yce=conv(htx,x); %convolução pelo pulso formatador
delayInSamples=delayInSamples + round((length(htx)-1)/2);
powerTxComplexEnvelope = mean(abs(yce).^2)
%modular por portadora em wc rad:
n=0:length(yce)-1; %eixo do "tempo"
s=real(yce .* exp(j*wc*n)); %sinal transmitido
s=s(:); %use vetor coluna

powerTxSignal = mean(s.^2)

if showPlots || shouldWriteEPS
    clf
    N=5*L;
    start=delayInSamples+5*L;
    t=(start:start+N)/Fs;
    subplot(221)
    plot(t,real(yce(start:start+N)))
    title('Complex envelope (baseband)')
    ylabel('Real (I)')
    axis tight
    subplot(222)
    plot(t,real(s(start:start+N)))
    title('Upconverted (real) Tx signal');
    axis tight
    ylabel('Real')
    subplot(223)
    plot(t,imag(yce(start:start+N)))
    axis tight
    xlabel('time (s)');
    ylabel('Imaginary (Q)')
    subplot(224)
    plot(t,imag(s(start:start+N)))
    axis tight
    xlabel('time (s)');
    ylabel('Imaginary')
    if showPlots == 1
        pause
    end
    if shouldWriteEPS==1
        writeEPS('dt_tx_time','font12Only')
    end
    clf
    subplot(221)
    plot(real(const), imag(const), 'x', 'markersize',16);
    title('Tx Constellation'); grid
    subplot(222)
    pwelch(yce,[],[],[],Fs)
    title('PSD of baseband Tx signal');
    subplot(223)
    pwelch(s,[],[],[],Fs)
    title('PSD of modulated Tx signal');            
    Pyce=pwelch(yce,[],[],[],Fs); %recalcular a PSD, armazenar o resultado em Pyce
    f=linspace(-Fs/2,Fs/2,length(Pyce)); %criar um eixo de frequências
    subplot(224); plot(f,fftshift(10*log10(Pyce))); %de -Fs/2 a Fs/2
    grid, title('PSD of baseband Tx signal'); xlabel('Frequency (Hz)')
        
    if showPlots == 1
        pause
    end
    if shouldWriteEPS==1
        writeEPS('dt_tx_frequency','font12Only')
    end
end


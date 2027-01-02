w=linspace(-pi,pi,1000);
M=8;
x=sin(w*M/2)./sin(w/2);
stem(w,x);

oversample=2;
Fs = 200; %frequência de amostragem em Hz
symbolRate = Fs/oversample
p = ones(1,oversample);
%parâmetros de pwelch:
windowSize=256;
numOverlapSamples=windowSize/2;
fftsize=windowSize;

%p = ak_rcosine(1,oversample,'fir/sqrt');
if 0
    waveform = zeros(1,numSymbols*oversample); %pré-aloca espaço em memória
    waveform(1:oversample:end) = symbols;
    waveform = filter(p,1,waveform); % Filtragem de formatação de pulso
end
%subplot(321);
pulseWaveform = [p zeros(1,windowSize-length(p))];
pwelch(pulseWaveform,windowSize,numOverlapSamples,fftsize,Fs); %estimar PSD

%pwelch(waveform,[],[],[],samplingFrequency); ylabel('');xlabel('');


%%%%%%%%%% NÃO FINALIZADO ABAIXO %%%%%%%%%%%
if 0
    numberOfBytes=200;
    oversample=8;
    M=4;
    noisePower=2;
    samplingFrequency = 200; %Hz
    symbolRate = samplingFrequency/oversample
    %numberOfBytes -> número de bytes a serem transmitidos
    %oversample -> fator de sobreamostragem
    %M -> ordem de modulação (número de símbolos)
    %noisePower -> potência do ruído
    %Saídas:
    %ber -> taxa de erro de bit
    %ser -> taxa de erro de símbolo
    %SNRdB -> relação sinal-ruído em dB antes da filtragem casada
    %snrOutMF -> relação sinal-ruído em dB após filtragem casada
    b=log2(M);
    bytesTx = floor(256*rand(1,numberOfBytes)); %gerar bytes aleatórios
    symbolIndicesTx = ak_sliceBytes(bytesTx, b);
    %constellation = pammod(0:M-1, M); %if want to see constelllation
    symbols = pammod(symbolIndicesTx,M); % modular
    %converter símbolos em uma forma de onda
    %definir um pulso formatador simples
    if 0
        p = ones(1,oversample);
    else
        p=ak_rcosine(1,oversample,'fir/sqrt');
        %p = sin((0:oversample-1)*pi/oversample);%1:oversample;
    end
    %garantir que o pulso tenha potência unitária
    %p = p / (mean(p.^2));
    numSymbols = length(symbols); %número de símbolos
    waveform = zeros(1,numSymbols*oversample); %pré-aloca espaço em memória
    waveform(1:oversample:end) = symbols;
    waveform = filter(p,1,waveform); % Filtragem de formatação de pulso
    %enviar forma de onda pelo canal
    n = sqrt(noisePower)*randn(size(waveform));
    r = waveform + n;
    SNRdB=10*log10(mean(waveform.^2)/mean(n.^2));
    disp(['SNR at the input of the matched filter: ' num2str(SNRdB) ' dB'])
    %implementar receptor
    rf = filter(p,1,r);
    %normalizar
    mean(waveform.^2)
    mean(n.^2)
    Ep = sum(p.^2) %energia do pulso formador
    rf = rf / Ep;

    %encontrar a amostra inicial adequada para iniciar a amostragem
    initialSample = oversample;
    receivedSymbols = rf(initialSample:oversample:end); %amostra

    %separa o processamento do ruído e do sinal para fins de estudo
    nf = filter(p,1,n);
    waveformf = filter(p,1,waveform);
    %amostrar cada um
    noiseInSymbols = nf(initialSample:oversample:end);
    signalInSymbols = waveformf(initialSample:oversample:end);
    snrOutMF=10*log10(mean(signalInSymbols.^2)/mean(noiseInSymbols.^2));
    disp(['SNR at the output of the matched filter: ' num2str(snrOutMF) ' dB'])
    disp(['power of the signal parcel after MF: ' num2str(mean(signalInSymbols.^2))]);
    disp(['power of the noise parcel after MF: ' num2str(mean(noiseInSymbols.^2))]);

    symbolIndicesRx = pamdemod(receivedSymbols, M);
    bytesRx = ak_unsliceBytes(symbolIndicesRx, b);
    ser = ak_calculateSymbolErrorRate(symbolIndicesTx, symbolIndicesRx)
    ber = ak_estimateBERFromBytes(bytesTx, bytesRx)

    subplot(321);
    pwelch(waveform,[],[],[],samplingFrequency); ylabel('');xlabel('');
    title('Transmitter')
    subplot(323);
    pwelch(n,[],[],[],samplingFrequency); xlabel('');title('')
    subplot(325);
    pwelch(r,[],[],[],samplingFrequency); ylabel('');xlabel('Frequency (Hz)');title('')
    subplot(322);
    pwelch(waveformf,[],[],[],samplingFrequency); ylabel('');xlabel('');
    title('Receiver')
    subplot(324);
    pwelch(nf,[],[],[],samplingFrequency); xlabel('');title('')
    subplot(326);
    pwelch(rf,[],[],[],samplingFrequency); ylabel(''); xlabel('Frequency (Hz)');title('')
end
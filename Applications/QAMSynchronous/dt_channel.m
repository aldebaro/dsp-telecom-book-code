function r=dt_channel(x)

global useQAM delayInSamples showPlots Fs shouldWriteEPS

if ~isreal(x)
    error(['This is a passband, not an equivalent '...
        'baseband simulation. Channel input must be real!']);
end

%realiza o ceifamento (clipping) e conta o número de ceifamentos:
maxAmplitude = 10;
minAmplitude = -10;
saturationIndices = x>maxAmplitude;
numOfSaturations = sum(saturationIndices);
if numOfSaturations > 0
    warning(['Positive clips=' num2str(numOfSaturations)])
end
x(saturationIndices) = maxAmplitude;
saturationIndices = x<minAmplitude;
numOfSaturations = sum(saturationIndices);
if numOfSaturations > 0
    warning(['Negative clips=' num2str(numOfSaturations)])
end
x(saturationIndices) = minAmplitude;

%filtrar
[B,A]=dt_getChannelTransferFunction();
%este canal tem uma banda passante de 0.3pi a 0.7pi, o que
%corresponde a 0.3(Fs/2) até 0.7(Fs/2). Para Fs=10000 Hz,
%isso dá uma banda de 1500 a 3500, BW=2 kHz

%não quero usar filter, mas conv:
h=impz(B,A,400); %aproximar h[n] com 400 amostras
z=conv(x,h); %note que z é mais longo que x
powerRxSignal = mean(abs(z).^2)

%Observando o gráfico, notou-se que, na banda
%de interesse, o atraso de grupo é de aproximadamente 7 amostras
delayInSamples = delayInSamples + 7;

%adicionar AWGN com a potência desejada
SNRdB = 10; %relação sinal-ruído desejada em dB
SNR=10^(0.1*SNRdB); %SNR em escala linear
noisePower = powerRxSignal/SNR %potência do ruído

%O código abaixo não é necessário porque não é um
%simulação equivalente em banda base complexa:
%if useQAM == 1
%    %gera ruído complexo, note que é noisePower/2
%    noise = sqrt(noisePower/2)*(randn(size(z))+...
%        j*randn(size(z)));
%else
%    noise = sqrt(noisePower)*randn(size(z));
%end

noise = sqrt(noisePower)*randn(size(z));
r = z + noise; %adicionar ruído
%estimar SNR
SNRactual=10*log10(mean(abs(z).^2)/mean(abs(noise).^2))

if showPlots || shouldWriteEPS
    clf
    subplot(221)
    [H,f]=freqz(B,A,[],Fs); %mostrar resposta em frequência
    plot(f,10*log10(abs(H)));
    axis tight
    title('Channel frequency response');
    ylabel('|H(f)| (dB)')
    subplot(222)
    %writeEPS('dt_channel_group_delay','font12Only')
    zplane(B,A) %mostrar que o filtro não é de fase mínima
    title('Channel poles and zeros');
    subplot(223)
    [g,f]=grpdelay(B,A,512,Fs); %atraso de grupo
    plot(f,g);
    xlabel('f (Hz)'); ylabel('Group delay (samples)');
    title('Channel group delay');
    axis tight
    subplot(224)
    pwelch(noise,[],[],[],Fs);
    title('Noise (AWGN) PSD');
    if showPlots == 1
        pause
    end
    if shouldWriteEPS==1
        writeEPS('dt_channel','font12Only')
    end
end

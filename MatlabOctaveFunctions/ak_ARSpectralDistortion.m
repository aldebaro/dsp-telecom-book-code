function distortion=ak_ARSpectralDistortion(x,y,lpcOrder,Nfft,...
    thresholdIndB,takeErrorPowerInAccount)
% function distortion=ak_ARSpectralDistortion(x,y,lpcOrder,Nfft,...
%    thresholdIndB,takeErrorPowerInAccount)
%Retorna a distorção espectral (SD) em dB do autorregressivo (AR)
%espectros de potência S(z)=1/|A(z)|^2, com A(z) da função LPC.
%Os sinais x e y podem ter valores complexos (espectros sem hermitiana
%simetria). A ordem de A(z) é dada por lpcOrder, com um padrão
%de 10. Se o tamanho da fft Nfft não for especificado, o maior comprimento
%entre x e y é assumida. thresholdIndB define um valor de piso para
%os espectros de potência a partir do valor máximo para evitar problemas numéricos
%problemas, como o log de zero indo para menos infinito. O
%o valor padrão de thresholdIndB é 60 (60 dB). Se a flag
%takeErrorPowerInAccount for 1, usar S(z)=Pe/|A(z)|^2 em vez de
%S(z)=1/|A(z)|^2, where Pe is the LPC prediction error power.
%Ver também ak_SpectralDistortion.m
if nargin < 3
    lpcOrder=10; %padrão
end
if nargin < 4
    Nfft=max(length(x),length(y));
end
if nargin < 5 %thresholdIndB evita problemas numéricos
    thresholdIndB = 60; %o padrão é 60 dB
end
if nargin < 6
    takeErrorPowerInAccount  = 0; %o padrão é S(z)=1/|A(z)|^2
end
%% Tratar casos especiais:
%Verifica se algum ou ambos os sinais têm baixa potência (talvez apenas dither):
powerX = mean(abs(x).^2);
powerY = mean(abs(y).^2);
if powerX == 0 && powerY == 0
    distortion = 0;
    warning(['SD=0. Both signals have zero energy. Returning'])
    return;
end
if powerX == 0
    warning(['Signal x (first argument) has zero energy'])
end
if powerY == 0
    warning(['Signal y (second argument) has zero energy'])
end
if length(x) > Nfft
    warning(['Length of first signal is larger than Nfft'])
end
if length(y) > Nfft
    warning(['Length of second signal is larger than Nfft'])
end
%% Calcula o SD:
if powerX ~= 0
    x=x.*hamming(length(x)); %use janela de Hamming
    [Ax,Pex]=aryule(x,lpcOrder);
    X=freqz(1,Ax,Nfft,'whole');
    if takeErrorPowerInAccount==1
        X=Pex*(abs(X).^2); %Calcular os valores de magnitude das DTFTs
    else %opção adotada em artigos como [Paliwal & Atal, 1993]
        X=abs(X).^2; %Quantização vetorial eficiente..., IEEE
    end
    logX=10*log10(X); %Converter o espectro de potência para dB
else
    logX=-Inf*ones(Nfft,1); %vetor coluna
end
if powerY ~= 0
    y=y.*hamming(length(y)); %use janela de Hamming
    [Ay,Pey]=aryule(y,lpcOrder);
    Y=freqz(1,Ay,Nfft,'whole');
    if takeErrorPowerInAccount==1
        Y=Pey*(abs(Y).^2);
    else %opção adotada em artigos como [Paliwal & Atal, 1993]
        Y=abs(Y).^2; %Quantização vetorial eficiente..., IEEE
    end
    logY=10*log10(Y); %Converter o espectro de potência para dB
else
    logY=-Inf*ones(Nfft,1); %vetor coluna
end
maximumValue = max([max(logX) max(logY)]); %Evitar problemas numéricos
minimumValue = maximumValue - thresholdIndB; %como o log de 0
logX(logX<minimumValue)=minimumValue; %Impor o valor de piso
logY(logY<minimumValue)=minimumValue;
distortion = sqrt(mean((logX-logY).^2)); % SD como um erro quadrático médio
%% Informações de depuração
if 0 %habilitar para depuração
    clf
    subplot(311);
    deltaW = (2*pi)/Nfft;
    n=deltaW * (0:length(logX)-1);
    plot(n,logX,n,logY)
    title(['Spectral distortion AR = ' num2str(distortion) ' dB']);
    legend('log Sx','log Sy');
    subplot(312);
    plot(n,(logX-logY).^2)
    xlabel('angular frequency (rad)'); ylabel('difference')
    subplot(313);
    plot(x), hold on, plot(y,'g'), legend('x','y')
    xlabel('time'); ylabel('signals')
    pause
end
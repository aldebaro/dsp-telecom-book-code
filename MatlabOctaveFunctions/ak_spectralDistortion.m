function distortion = ak_spectralDistortion(x,y,Nfft,thresholdIndB)
% function distortion = ak_spectralDistortion(x,y,Nfft,thresholdIndB)
%Retorna a distorção espectral (SD) em dB conforme definida em
% http://en.wikipedia.org/wiki/Log-spectral_distance
%Os sinais x e y podem ter valores complexos (espectros sem hermitiana
%simetria). Se o tamanho da FFT Nfft não for especificado, o maior comprimento
%entre x e y é assumida. thresholdIndB define um valor de piso para
%os espectros de potência a partir do valor máximo para evitar problemas numéricos
%problemas, como o log de zero indo para menos infinito. O
%o valor padrão de thresholdIndB é 60 (60 dB).
if nargin < 3
    Nfft=max(length(x),length(y));
end
if nargin < 4 %thresholdIndB evita problemas numéricos
    thresholdIndB = 60; %o padrão é 60 dB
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
%A distorção espectral pode ser vista como a raiz quadrada da média
%erro quadrático entre os dois espectros de potência (PSD ou espectro MS) em
%escala em dB. Este código usa FFTs para discretizar a DTFT dos sinais
%e, a partir das DTFTs, obter os espectros de potência. Tanto a PSD quanto o MS
%espectro são dados por |FFT|^2/scaling_factor, e o fator de escala
%não é importante aqui porque a divisão dos dois espectros
%o cancela. Portanto, o espectro de potência é calculado como |DTFT|^2.
X=abs(fft(x,Nfft)); %Calcular os valores de magnitude das DTFTs
Y=abs(fft(y,Nfft));
logX=20*log10(X); %Converter para dB e usar factor=20 para converter ...
logY=20*log10(Y); %DTFTs em espectros de potência usando log(X^2)=2*log(X)
maximumValue = max([max(logX) max(logY)]); %Evitar problemas numéricos
minimumValue = maximumValue - thresholdIndB; %como o log de 0
logX(logX<minimumValue)=minimumValue; %Impor o valor de piso
logY(logY<minimumValue)=minimumValue;
distortion = sqrt(mean((logX-logY).^2)); % SD como um erro quadrático médio
%Interpretação alternativa de SD abaixo: uma aproximação de
%integral da equação especificada na URL acima. Usando a
%regra dos retângulos para aproximar esta integral, a base de cada
%retângulo é 2pi/Nfft e há um fator de 1/2pi na equação de SD,
%de modo que a média acima está claramente aproximando a integral se
%escrito como:
%distance = sqrt((1/Nfft)*sum((logX-logY).^2));
%% Informações de depuração
if 0 %habilitar para depuração
    clf
    subplot(311);
    deltaW = (2*pi)/Nfft;
    n=deltaW * (0:length(logX)-1);
    figure(1)
    plot(n,logX,n,logY)
    title(['Spectral distortion = ' num2str(distortion) ' dB']);
    legend('X','Y');
    subplot(312);
    plot(n,(logX-logY).^2)
    xlabel('angular frequency (rad)');
    subplot(313);
    plot(x), hold on, plot(y,'g'), legend('x','y')
    xlabel('time');
    pause
end
function [bestFCCH, fcchStartCandidates] = find_fcch(s,start,stop,...
    showPlots, thresholdForDetectionInRad)
%function [bestFCCH, fcchStartCandidates] = find_fcch(s,start,stop,...
%    showPlots, thresholdForDetectionInRad)
%Entradas: s->sinal, start e stop->primeira e última amostras
%se showPlots for 1, mostra um gráfico
%Assume que s tem sobreamostragem = 1 (é amostrado na taxa de símbolos).
%Lembre-se de que um burst de frequência tem
%3 bits de cauda | 142 bits fixos 0 | 3 bits de cauda | 8.25 bits de período de guarda
%e o multiquadro (multiframe) é
%FSBBBBCCCCFSCCCCCCCCFSCCCCCCCCFSCCCCCCCCFSCCCCCCCCI

if nargin < 5
    thresholdForDetectionInRad = 1; %limiar, 1 radiano
end

r = s(start:stop); %extrair segmento de interesse

OSR = 1; %sobreamostragem
syncBitsLength = 142*OSR; %número de amostras em 142 bits da rajada
tailingBitsInSamples = 3*OSR; %3 bits de cauda (Tailing Bits) em cada lado do burst
%FL = 2 * TB + BL; %148
%PLOTEXTRA = 25;

L = length(r); %número de amostras de interesse
da = angle(r(1:L-1) .* conj(r(2:L))); %diferença de ângulos
%equivalente a
%da2 = - filter([1 -1],1,angle(r));
%da2(1)=[];
%este segundo método tem problemas com o envolvimento (wrap) de 360 graus
%seria necessário desembrulhar (unwrap) a fase após usar angle:
%da3 = - filter([1 -1],1,unwrap(angle(r)));
%da3(1)=[]; %this gives the same result as original 'da'

%do início ao fim do segmento de interesse,
%buscar a amostra que melhor corresponde ao início de um FB
df=NaN * ones(1,L-syncBitsLength-1); %pré-aloca espaço em memória
for i = 1 : (L-syncBitsLength-1)
    %extrair um subsegmento com 142 bits: da(i:i+BL-1)
    low  = min(da(i:i+syncBitsLength-1)); %diferença angular mínima
    high = max(da(i:i+syncBitsLength-1)); %diferença angular máxima
    df(i) = high - low;
end

%todas as fases são iguais para uma rajada (burst) FB, portanto a diferença
%deve ser zero.
[minDynamicRange, index_minDynamicRange] = min(df);

%o limiar para minDynamicRange
if minDynamicRange < thresholdForDetectionInRad
    bestFCCH = index_minDynamicRange + start - 1 - tailingBitsInSamples;
    if bestFCCH < 1
        bestFCCH = 1; % Não permitir índice negativo
    end
else
    bestFCCH = -1; %não foi possível encontrar
    minDynamicRange
    error('Could not find any FCCH!');
end

%encontrar outros candidatos, o que pode ser necessário para encontrar o início
%do multiquadro. Assumindo oversampling=1, os FCCH são separados
%por 10 quadros, cada um com 156.25*8=1250 símbolos, ou seja, 12500 amostras
allCandidates = find(df < thresholdForDetectionInRad);
groupLimits=find(diff(allCandidates) > 6000);
numberOfFBGroups=length(groupLimits)+1;
fcchStartCandidates=zeros(1,numberOfFBGroups);
groupStart=allCandidates(1);
for i=1:numberOfFBGroups
    if i==numberOfFBGroups %a última iteração é uma exceção
        groupEnd=allCandidates(end);
    else
        groupEnd=allCandidates(groupLimits(i));
    end
    if 0 %use o valor mínimo
        [minDynamicRange, index_minDynamicRange] = min(df(groupStart:groupEnd));    
        fcchStartCandidates(i)= index_minDynamicRange+groupStart+start-1-TB;
    else %use o valor mediano, dado que os bits de cauda também são zero e influenciam aqui
        index_minDynamicRange=floor(median(groupStart:groupEnd))-1; %este menos 1 é empírico
        fcchStartCandidates(i)= index_minDynamicRange+start-1-tailingBitsInSamples;
    end    
    if i~=numberOfFBGroups %a última iteração é uma exceção
        groupStart=allCandidates(groupLimits(i)+1);
    end    
end

%% Não permitir índices negativos
fcchStartCandidates(fcchStartCandidates < 1)=1;

if showPlots == 1
    clf
    %Fs = 270833; %sampling frequency    
    N=3; %número de rajadas à esquerda e à direita
    startSample = (index_minDynamicRange-tailingBitsInSamples) - N*syncBitsLength; 
    endSample = index_minDynamicRange + (N+1)*syncBitsLength;
    if (startSample < 1)
        startSample = 1;
    end
    if endSample > length(df)
        endSample = length(df);
    end
    n=startSample:endSample;
    sa = cumsum(da); %retornaria a fase de volta    
    %sa é a fase desenrolada (unwrapped), use o truque para mapear de -pi a pi
    sa = angle(exp(1j*sa));
    subplot(311);    
    plot(start+n,sa(n)/pi*180); ylabel('Phase')
    axis tight
    subplot(312);    
    plot(start+n,da(n)/pi*180); ylabel('Difference')   
    hold on
    plot(start+n,-90*ones(size(n)),'r--');
    axis tight
    subplot(313);    
    plot(start+n,df(n)/pi*180);    
    hold on;
    plot(index_minDynamicRange,minDynamicRange/pi*180,'kx','markersize',20);
    %title('Location of a burst for frequency correction');
    xlabel('sample (n)');
    ylabel('max-min');
    axis tight    
end

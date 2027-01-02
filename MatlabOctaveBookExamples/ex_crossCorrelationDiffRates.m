%criar duas sequências: s1 na taxa de baud e s2 sobreamostrada
OSR=4; %fator de sobreamostragem
N1=3; %número de amostras da sequência s1
N2=2*OSR*N1; %número de amostras da sequência s2
s1 = (1:N1)*(1+j); %na taxa de baud (OSR=1)
s2 = (1:N2)*(1-0.5*j); %a OSR vezes a taxa de baud (OSR>1)
%Primeiro método - sem usar a função xcorr
%número de amostras de s2 que podem ser usadas na correlação:
N = N2-OSR*N1; 
%tornar s2 um vetor coluna. Preparar para produto interno
s2=transpose(s2); 
crossCorrelation = zeros(1,N); %pré-aloca espaço em memória
for lag = 1:N
    %extrair segmento de s2 com tamanho e taxa iguais aos de s1
    segment = s2(lag:OSR:lag+(N1-1)*OSR);
    crossCorrelation(lag)= s1 * conj(segment);
end
%Segundo método - usando a função xcorr
crossCorrelation2 = zeros(1,N); %pré-aloca espaço em memória
maximumLag = floor(N/OSR)-1; %limitar a defasagem (lag) máxima de xcorr
for startSample = 1:OSR
    segment = s2(startSample:OSR:end);
    temp = xcorr(segment, s1, maximumLag); %correl. cruzada
    %remove os valores correspondentes a defasagens (lags) negativas
    temp(1:(length(temp)-1)/2)=[]; 
    %o primeiro método implementa uma definição de correl. cruzada
    %diferente de xcorr. Ajustar o conjugado:
    temp = temp'; %' é o conjugado complexo e a transposta
    endSample = startSample+OSR*(length(temp)-1);
    crossCorrelation2(startSample:OSR:endSample) = temp;
end
%Compara os métodos por meio do erro máximo (em torno de 1e-10)
maxError = max(abs(crossCorrelation-crossCorrelation2))
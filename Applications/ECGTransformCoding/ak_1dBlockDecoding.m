function x=ak_1dBlockDecoding(X,A,K)
% function x=ak_1dBlockDecoding(X,A,K)
%Executar a transformada inversa dos dados X assumindo que contêm apenas
%os primeiros K coeficientes de cada bloco. A matriz A tem dimensão
%M x M. O vetor de entrada X tem N blocos de dimensão K cada.
%Adicionar M-K zeros a cada bloco antes da inversão (preenchimento com zeros - zero-padding).
%A saída x é um vetor de dimensão N*M.

[M,temp] = size(A); %obter a dimensão M da transformada

if M~=temp %verificar se a matriz é quadrada
    error('Matrix must be square!');
end

if K>M %verificar (não pode ter K>M)
    error(['K=' num2str(K) ' cannot be larger than matrix '...
        'dimension M=' num2str(M)]);
end

if ~isvector(X) %verificar se x é um vetor
    error('Input vector must be a one dimensional array!');
end

%supor que o estágio de codificação manteve apenas os primeiros K coeficientes da
%Transformada de M pontos. Agora recupere M amostras a partir destes K coeficientes
N=floor(length(X)/K); %número de blocos de K amostras
%Xall possui todos os coeficientes (usa preenchimento com zeros (zero-padding))
Xall=zeros(N*M,1); %alocar espaço para N blocos com M elementos cada
for i=1:N
    %extremos do vetor de entrada com K coeficientes
    startSample = (i-1)*K+1;
    endSample = (i-1)*K+K;
    block = X(startSample:endSample);
    %extremos do vetor de saída com coeficientes truncados
    startSample = (i-1)*M+1;
    endSample = (i-1)*M+K;
    Xall(startSample:endSample)=block; %copiar os K coeficientes
    %obs: note que os outros coeficientes permanecem zero
end

x = ak_1dBlockTransform(Xall,A); %calcular a transformada inversa de M pontos

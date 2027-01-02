function Xt=ak_1dBlockCoding(x,A,K)
% function Xt=ak_1dBlockCoding(x,A,K)
%Transforma os dados de entrada x usando a matriz A e mantém apenas os
%primeiros K coeficientes de cada bloco. A matriz A tem dimensão
%M x M. O vetor x tem N blocos de dimensão M cada.
%A saída Xt é um vetor de dimensão N*K.

[M,temp] = size(A); %obter a dimensão M da transformada

if M~=temp %verificar se a matriz é quadrada
    error('Matrix must be square!');
end

if ~isvector(x) %verificar se x é um vetor
    error('Input vector must be a one dimensional array!');
end

X = ak_1dBlockTransform(x,A); %calcular a transformada
%manter apenas os primeiros K coeficientes da transformada de M pontos
N=floor(length(X)/M); %número de blocos de M amostras
Xt=zeros(N*K,1); %alocar espaço para N blocos com K elementos cada
for i=1:N
    %extremos do vetor de entrada com todos os coeficientes
    startSample = (i-1)*M+1;
    endSample = (i-1)*M+M;
    block = X(startSample:endSample);
    %extremos do vetor de saída com coeficientes truncados
    startSample = (i-1)*K+1;
    endSample = (i-1)*K+K;
    Xt(startSample:endSample)=block(1:K);
end
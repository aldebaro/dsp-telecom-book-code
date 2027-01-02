function X = ak_1dBlockTransform(x,A)
% function X = ak_1dBlockTransform(x,A)
%Segmenta (em blocos) x e calcula a transformada especificada por
%uma matriz quadrada A de dimensão M x M. Cada bloco (quadro) de x tem M
%amostras.
%Exemplo usando a transformada DCT:
%A=dctmtx(4);
%x=[1 2 3 4 1 2 3 4]'; %two blocks of M=4 samples eah
%X=ak_1dBlockTransform(x,A);
%Ainverse = A'; %inverse is the Hermitian because the DCT matrix is unitary
%x2=ak_1dBlockTransform(X,Ainverse);
%numericalError = x-x2;
%
%obs: deve dar para os dois blocos de 4 amostras o mesmo resultado que
%DCT usando:
%z=[1 2 3 4];
%Z=dct(z);
%z2=idct(Z);
[M,temp] = size(A); %obter a dimensão M da transformada
if M~=temp %verificar se a matriz é quadrada
    error('Matrix must be square!');
end
if ~isvector(x) %verificar se x é um vetor
    error('Input vector must be a one dimensional array!');
end
%garantir que x seja um vetor coluna para permitir multiplicar por A abaixo
x=x(:); %força x a ser um vetor-coluna
N=floor(length(x)/M); %número de blocos de M amostras cada
X=zeros(size(x)); %pré-aloca espaço em memória
for i=1:N %laço sobre todos os N blocos
    startSample = (i-1)*M+1; %amostra inicial do bloco
    endSample = (i-1)*M+M; %amostra final do bloco
    block = x(startSample:endSample); %extrair M amostras
    X(startSample:endSample)=A*block; %calcular a transformada
end

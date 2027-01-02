function [Rxx,n1,n2]=ak_correlationEnsemble(X, maxTime)
% function [Rxx,n1,n2]=ak_correlationEnsemble(X, maxTime)
%Estima a correlação para processos aleatórios não estacionários usando
%médias de conjunto (não assume ergodicidade).
%Entradas: - X, matriz com realizações de um processo em tempo discreto
%           Cada coluna é uma realização de X.
%         - maxTime, instante máximo de tempo a partir de n=1, que 
%           corresponde à primeira linha X(1,:). Padrão: número de linhas.
%Saídas:   - Rxx é maxTime x maxTime e Rxx[n1,n2]=E[X[n1] X*[n2]]
%         - n1,n2, índices para plotar os eixos corretamente. Os valores de
%           n1,n2 variam de 1 até maxTime.
[numSamples,numRealizations] = size(X); %obtém número de linhas e colunas
if nargin==1
    maxTime = numSamples; %assume o valor máximo possível
end
Rxx = zeros(maxTime,maxTime); %pré-aloca espaço em memória
for n1=1:maxTime
    for n2=1:maxTime %calcula médias de conjunto (ensemble)
        Rxx(n1,n2)=mean(X(n1,:).*conj(X(n2,:))); %estatísticas de conjunto (ensemble)
        %que dependem de numRealizations armazenadas em X
    end
end
n1=1:maxTime; n2=1:maxTime; %cria eixos de saída
if nargout < 1 %plota se não houver argumentos de saída
    %Nota:
    %x=-3:3; y=-1:1; A=rand(3,7); A(1,5)=20; mesh(x,y,A);
    %xlabel('x'), ylabel('y')
    %Quando mesh(x,y,A) plota uma matriz A, o vetor x informa os 
    %valores sobre as colunas de A, enquanto y indica os valores sobre 
    %as linhas. O elemento A(1,1) corresponde a x(1) e y(1). Logo,
    %mesh exibirá uma "imagem":
    %  A(x(1),y(2))  A(x(2),y(2)) A(x(3),y(2)) ...
    %  A(x(1),y(1))  A(x(2),y(1)) A(x(3),y(1)) ...
    %Para exibir a imagem como a matriz, pode ser necessário mesh(x,y,flipud(A))
    mesh(n1,n2,Rxx);
    xlabel('n2');ylabel('n1');zlabel('Rxx[n1,n2]');
end

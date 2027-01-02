function [A, Ainverse] = ak_dctmtx(N)
% function [A, Ainverse] = ak_dctmtx(N)
%Calcula a matriz DCT-II de dimensão N x N. A e Ainverse são
% as matrizes de transformada direta e inversa, respectivamente. Ex:
%  [A, Ainv]=ak_dctmtx(4); x=[1:4]'+1j; A*x, dct(x)
Ainverse=zeros(N,N); %pré-aloca espaço em memória
scalingFactor = sqrt(2/N); %fazer as funções de base terem norma = 1
for n=0:N-1 %um laço ajuda a esclarecer a obtenção da matriz inversa
    for k=0:N-1 %o primeiro elemento do array é 1, então use A(n+1,k+1):       
       Ainverse(n+1,k+1)=scalingFactor*cos((pi*(2*n+1)*k)/(2*N));
    end
end
Ainverse(1:N,1)=Ainverse(1:N,1)/sqrt(2); %escalonamento diferente para k=0
%transformada unitária: a transformada direta é a hermitiana da inversa
A = transpose(Ainverse); %A matriz é real, portanto a transposta é hermitiana
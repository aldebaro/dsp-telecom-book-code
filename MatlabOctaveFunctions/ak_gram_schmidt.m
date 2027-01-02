function [Ah,A]=ak_gram_schmidt(x,tol)
% function [Ah,A]=ak_gram_schmidt(x,tol)
%Procedimento de ortonormalização de Gram-Schmidt (x é real)
%Entradas:  x - matriz real: cada linha é um vetor de entrada
%         tol - tolerância para o procedimento de parada (e SVD)
%Saídas: Ah  - matriz direta, que é a hermitiana (transposta em
%               este caso) de A
%         A   - matriz inversa com as funções de base como colunas
%Exemplo de uso:
% x=[1 1; 0 2; 1 0; 1 4]
% [Ah,A]=ak_gram_schmidt(x,1e-12) %basis functions are columns of A
% testVector=[10; 10]; %test: vector in same direction as first basis
% testCoefficients=Ah*testVector %result is [14.1421; 0]

%% Notas sobre o código:
%1) O produto interno sum(y(m,:).*x(k,:)) é alternativamente
%   calculado como y(m,:)*x(k,:)' (vetores-linha)       
%2) Em geral, uma projeção é projectionOverBasis=p_xy=
%             ( <y,x> / ||y||^2 ) * y =
%             ((y(m,:)*x(k,:)')/(y(m,:)*y(m,:)'))*y(m,:);
%mas no código y(m,:)*y(m,:)'=1 e o denominador é 1
if nargin<2
    tol=min(max(size(x)')*eps(max(x))); %encontrar a tolerância
end
[m,dimension]=size(x);
if dimension>m
    warning(['Input dimension larger than number of vectors, ' ...
        'which is ok if you are aware about']);
end
N=rank(x,tol); %nota: rank é lento porque usa SVD
y=zeros(N,dimension); %pré-aloca espaço em memória
%escolhe o primeiro vetor e o normaliza
y(1,:)=x(1,:)/sqrt(sum(x(1,:).^2));
numBasis = 1;
for k=2:m
    errorVector=x(k,:); %vetor de erro (ou alvo)
    for m=1:numBasis%percorrer todas as bases selecionadas anteriormente
        %p_xy = <x,y> * y; %recall, in this case: ||y||=1
        projectionOverBasis = ((y(m,:)*x(k,:)'))*y(m,:);
        %atualizar alvo:
        errorVector = errorVector - projectionOverBasis;
    end
    magErrorVector = sqrt(sum(errorVector.^2));
    if ( magErrorVector > tol )
        %manter o novo vetor no conjunto da base
        numBasis = numBasis + 1;
        y(numBasis,:)= errorVector / magErrorVector;
        if (numBasis >= N)
            break; %Abortar. Número final de vetores atingido
        end
    end
end
A=transpose(y);  %as funções de base são as colunas da matriz inversa A
Ah=A'; %a matriz da transformada direta é a Hermitiana de A
function [L D] = ak_LDLDecomposition(A)
% function [L D] = ak_LDLDecomposition(A)
%Retorna uma decomposição de Cholesky de A tal que A=L*D*L', onde
%L é uma matriz triangular inferior
%D é uma matriz diagonal
%Esta função é usada em vez de chol(), porque chol() às vezes
%permuta as linhas da matriz de entrada.
%Exemplo:
% A=[8 2; 2 4];
% R=chol(A,'lower'); %choose the lower triangular instead of upper
% R*R'-A %verifica a decomposição via chol
% [L D] = ldl_dg(A); %invoke this function decomposition
% L*D*L'-A %verifica a decomposição via esta função
% R2=L*sqrt(D); %convert into a result similar to chol: R2 = R
L=zeros(size(A));
[n temp]=size(A);
d=zeros(1,n);
for j=1:n
    L(j,j)=1;
    S=A(j,j);
    for k=1:j-1
        S=S-d(k)*L(j,k)*conj(L(j,k));
    end
    d(j)=S;
    for i=j+1:n
        L(j,i)=0;
        S=A(i,j);
        for k=1:j-1
            S=S-d(k)*L(i,k)*conj(L(j,k));
        end
        L(i,j)=S/d(j);
    end
end
D=diag(d);
return
function [newRxx,n,lags]=ak_correlationMatrixAsLags(Rxx,n1,n2)
% function [newRxx,n,lags]=ak_correlationMatrixAsLags(Rxx,n1,n2)
%Organizar a entrada Rxx[n1,n2] como newRxx[n,lags], onde as linhas n=n1
%e as colunas de newRxx são as defasagens lags=n2-n1. Por exemplo, 
%newRxx(1,1) é o instante de tempo mais antigo n=n1(1) com o menor
%valor de defasagem (lag).
%Uso: Rxx=magic(3), [newRxx,n,lags]=ak_correlationMatrixAsLags(Rxx)
%ou     ak_correlationMatrixAsLags(Rxx) para plotar o resultado.
%% Verifica as entradas
[M,N]=size(Rxx);
if nargin < 2
    n1=1:M;
    n2=1:N;
else
    if M ~= length(n1)
        error('Length of n1 should match number of rows of Rxx');
    end
    if N ~= length(n2)
        error('Length of n2 should match number of columns of Rxx');
    end
end
%% Encontrar as defasagens (lags) mínima e máxima para converter n1,n2 em n,lag
n=n1;
minLag=min(n2)-max(n1);
maxLag=max(n2)-min(n1);
lags=minLag:maxLag;
newRxx=zeros(length(n),length(lags));
minLag=min(lags);
%% Copiar os valores
for i=1:length(n1);
    for j=1:length(n2);
        lag=n2(j)-n1(i);
        columnIndex=1+lag-minLag;
        newRxx(i,columnIndex)=Rxx(i,j);
    end
end
if nargout == 0 %plota se não houver argumentos de saída
    if 1 %utilize imagesc
        imagesc(n,lags,transpose(newRxx));
        xlabel('absolute time n'), ylabel('lag l');
        axis equal, axis tight, axis xy;
    else %utilize mesh
        mesh(n,lags,transpose(newRxx)); %transposta de newRxx tal que ...
        xlabel('absolute time n');ylabel('lag l'); %que n e l ...
        zlabel('Rxx[n,l]'); %são linha e coluna
    end
end

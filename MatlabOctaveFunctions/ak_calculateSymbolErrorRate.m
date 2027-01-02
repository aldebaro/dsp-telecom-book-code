function ser=ak_calculateSymbolErrorRate(symIndicesTx,symIndicesRx)
% function ser=ak_calculateSymbolErrorRate(symIndicesTx,symIndicesRx)
%Obter porcentagem de símbolos (sym) errados comparando duas sequências:
numErrors=sum(symIndicesTx ~= symIndicesRx); %número de erros
N=length(symIndicesTx); %N é o número de símbolos
ser = numErrors / N; %probabilidade de erro estimada
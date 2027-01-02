function [Rxx_tau, lags] = ak_convertToWSSCorrelation(Rxx)
% function [Rxx_tau,lags]=ak_convertToWSSCorrelation(Rxx)
%Converte Rxx[n1,n2] em Rxx[k], assumindo que o processo é 
%estacionário no sentido amplo (WSS).
%Entrada: Rxx -> matriz com Rxx[n1,n2]
%Saídas: Rxx_tau[lag] e lag=n2-n1.
[M,N]=size(Rxx); %Assume-se que M é igual a N
lags=-N:N; %defasagens (lags)
numLags = length(lags); %número de defasagens (lags)
Rxx_tau = zeros(1,numLags); %pré-aloca espaço em memória
for k=1:numLags;
    lag = lags(k); counter = 0; %inicializar
    for n1=1:N
        n2=n1+lag; %de: defasagem (lag) = n2 - n1
        if n2<1 || n2>N %verificar
            continue; %pular se estiver fora do intervalo
        end
        Rxx_tau(k) = Rxx_tau(k) + Rxx(n1,n2); %atualizar
        counter = counter + 1; %atualizar
    end
    if counter ~= 0
        Rxx_tau(k) = Rxx_tau(k)/counter; %normalizar
    end
end

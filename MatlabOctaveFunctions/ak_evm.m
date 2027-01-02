function EVMrms = ak_evm(referenceSignal, otherSignal, normalize)
% function EVMrms = ak_evm(referenceSignal, otherSignal, normalize)
%Calcular a Magnitude do Vetor de Erro (EVM) RMS em %. Caso normalize
%for 1, força otherSignal a ter a mesma potência que referenceSignal.
%A saída é o valor quadrático médio de 
%  error = referenceSignal - otherSignal
%normalizado pelo valor quadrático médio de referenceSignal vezes 100.
if nargin < 3
    normalize=0;
end
refSignalPower=mean(abs(referenceSignal).^2);
if normalize==1
    otherSignal=sqrt(refSignalPower / mean(abs(otherSignal).^2))* ...
        otherSignal;
end
error = referenceSignal - otherSignal;
mse = mean(abs(error).^2);
EVMrms = sqrt(mse/refSignalPower)*100;
%Ver, por exemplo, http://www.mathworks.com/help/comm/ref/evmmeasurement.html
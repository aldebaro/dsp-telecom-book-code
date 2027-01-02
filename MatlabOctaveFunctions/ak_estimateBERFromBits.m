function ber = ak_estimateBERFromBits(bitsTx, bitsRx)
% function ber = ak_estimateBERFromBits(bitsTx, bitsRx)
%Calcula a porcentagem de bits errados comparando
%duas sequências de bits (os elementos são 0 ou 1).

%obter as discrepâncias no nível de bit
%errors = bitxor(bitsTx, bitsRx);
%converte para logical apenas para garantir, pois, por exemplo, se um
%vetor é char e outro logical, a comparação falha
errors = logical(bitsTx) ~= logical(bitsRx);
N=length(errors); %N é o número de bits
numErrors = sum(errors);
ber = numErrors / N; %dividir pelo número total de bits
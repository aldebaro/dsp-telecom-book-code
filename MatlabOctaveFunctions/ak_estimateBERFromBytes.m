function ber = ak_estimateBERFromBytes(bytesTx, bytesRx)
% function ber = ak_estimateBERFromBytes(bytesTx, bytesRx)
%Calcula a porcentagem de bits errados comparando
%duas sequências de bytes.

%obter as discrepâncias no nível de bit
errors = bitxor(uint8(bytesTx), uint8(bytesRx));
N=length(errors); %N é o número de bytes
%um erro de bit pode ocorrer em qualquer posição do byte, precisa
%para encontrá-lo e contar
numErrors = 0;
for i=1:N
    for j=1:8
        if bitget(errors(i),j)==1
            numErrors = numErrors + 1;
        end
    end
end

ber = numErrors / (8*N); %dividir pelo número total de bits
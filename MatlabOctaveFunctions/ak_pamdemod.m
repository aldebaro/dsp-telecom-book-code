function [symbolIndex, x_hat]=ak_pamdemod(x,M)
% function [symbolIndex, x_hat]=ak_pamdemod(x,M)
%Entradas: x tem os valores PAM e M o número de símbolos
%Saídas: symbolIndex contém os índices de 0 a M-1
%         x_hat contém o(s) símbolo(s) mais próximo(s)
delta = 2; %supor que os símbolos são separados por 2
symbolIndex = (x+M-1) / delta; %níveis do quantizador
symbolIndex=round(symbolIndex); %inteiro mais próximo
symbolIndex(symbolIndex > M-1) = M-1; %impor máximo 
symbolIndex(symbolIndex < 0) = 0; %impor mínimo
if nargout > 1 %calcular apenas se necessário
    x_hat = (symbolIndex * delta)-(M-1);%saída quantizada
end

function [symbolIndex, x_hat]=ak_qamdemod(x,M)
% function [symbolIndex, x_hat]=ak_qamdemod(x,M)
%É restrito a constelações QAM "quadradas". Não 
%não suporta constelações "cross".
%Entradas: x tem os valores QAM e M o número de símbolos
%Saídas: symbolIndex contém os índices de 0 a M-1
%         x_hat contém o(s) símbolo(s) mais próximo(s)
b=log2(M); %número de bits
b_i = ceil(b/2); %número de bits para a componente em fase
b_q = b-b_i; %os bits restantes são para a componente em quadratura
M_i = 2^b_i; %número de símbolos para a componente em fase
M_q = 2^b_q; %número de símbolos para a componente em quadratura
ndx_i=ak_pamdemod(real(x),M_i); %PAM em fase
ndx_q=ak_pamdemod(imag(x),M_q); %PAM em quadratura
symbolIndex = ndx_i*M_q + ndx_q; %obter o índice QAM
if nargout > 1 %calcular apenas se necessário
    const=ak_qamSquareConstellation(M); %Const. QAM
    x_hat=const(symbolIndex+1);%adicionar 1 aos índices
end

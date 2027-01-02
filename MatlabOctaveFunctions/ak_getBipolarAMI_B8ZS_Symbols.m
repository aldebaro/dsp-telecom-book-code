function m = ak_getBipolarAMI_B8ZS_Symbols(bits)
% function m = ak_getBipolarAMI_B8ZS_Symbols(bits)
%Converte bits (0 e 1) em símbolos (-1,1 e 0) usando o esquema bipolar
%AMI com B8ZS (Bipolar com Substituição de Oito Zeros).
numBits = length(bits);         % número de bits
m = zeros(1, numBits);          % pré-alocar espaço para os símbolos
currentPolarity = 1;            % suposição: polaridade positiva primeiro
counterOfConsecutiveZeros = 0;  % contar zeros para implementar B8ZS
%(Bipolar com Substituição de Oito Zeros): um código de linha que substitui
%cada sequência de 8 zeros consecutivos por 000VP0VP. Onde V é um
%pulso da mesma polaridade (violação bipolar) que o pulso anterior
%e P é um pulso com a polaridade oposta.
for i = 1:numBits               % laço sobre os bits
    % note que m(i) já foi inicializado com zeros
    if bits(i) == 1
        m(i) = currentPolarity;
        currentPolarity = -currentPolarity; % inverter
        counterOfConsecutiveZeros = 0; %reiniciar o contador
    else %incrementar contador
        counterOfConsecutiveZeros = counterOfConsecutiveZeros+1;
        if counterOfConsecutiveZeros == 8 %os últimos 8 bits são zero
            %substitui pelo padrão 000VP0VP
            m(i-7:i)=[0 0 0 -currentPolarity currentPolarity ...
                0 currentPolarity -currentPolarity];
            counterOfConsecutiveZeros = 0; %reiniciar o contador
        end
    end
end
end

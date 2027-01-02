function [A,E,K] = ak_levinson_durbin(R,p)
% Recursão de Levinson-Durbin compatível com o método levinson do Matlab.
% R: sequência de autocorrelação [R(0) ... R(p)]
% p: ordem

R = R(:).'; % garantir vetor linha

% Inicialização
A = zeros(1,p+1);
K = zeros(p,1);
E = zeros(p+1,1);

A(1) = 1;
E(1) = R(1);

for i = 1:p
    if i == 1
        lambda = -R(2) / E(1);
    else
        lambda = -(R(i+1) + A(2:i) * R(i:-1:2).') / E(i);
    end

    K(i) = lambda;

    % Atualiza A
    A_prev = A;
    A(2:i+1) = A_prev(2:i+1) + lambda * fliplr(A_prev(1:i));

    % Atualiza o erro
    E(i+1) = E(i) * (1 - abs(lambda)^2);
end

% Corresponde às saídas do MATLAB
A = A;        % inclui A(1)=1
E = E(end);   % erro final de predição
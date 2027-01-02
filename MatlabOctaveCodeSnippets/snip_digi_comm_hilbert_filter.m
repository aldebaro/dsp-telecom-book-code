N = 52;           % Ordem do filtro
F = [0.05 0.95];  % Vetor de Frequência
A = [1 1];        % Vetor de amplitude
W = 1;            % Vetor de pesos
b  = firls(N, F, A, W, 'hilbert'); %projetar filtro de Hilbert


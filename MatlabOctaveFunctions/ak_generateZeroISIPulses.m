function p=ak_generateZeroISIPulses(L,N,isLinearPhase,N0)
%function p=ak_generateZeroISIPulses(L,N,isLinearPhase,N0)
%Entradas: L - fator de sobreamostragem
%        N - determina a duração de p 
%        isLinearPhase - defina como 1 se quiser fase linear
%        N0 - amostra para obter o primeiro símbolo
if isLinearPhase
    if nargin > 3
        error('N0 cannot be used when isLinearPhase=1')
    end
else
    if N0 > N
        error('Sampling instant exceeds pulse duration')
    end
end
if isLinearPhase
    p=randn(1,L*ceil(N/2+1));
    p(L:L:end)=0;
    p=[fliplr(p) 1 p];
else
    p=randn(1,N*L+1);
    p(1:L:end)=0;
    p(1+(N0-1)*L) = 1;
end


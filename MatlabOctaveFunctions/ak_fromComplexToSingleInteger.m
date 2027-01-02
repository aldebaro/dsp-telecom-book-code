function [out,delta,minimumIndex,peakValue]=ak_fromComplexToSingleInteger(X,M)
% function [out,delta,minimumIndex,peakValue]=ak_fromComplexToSingleInteger(X,M)
%quantizar converte números e representa cada um como um inteiro,
%que pode ser decodificado de volta como o número complexo, com uma quantização
%erro. Assume a faixa dinâmica das partes real e imaginária de X
%são os mesmos.
%Entradas: X - vetor coluna com números complexos
%        M - número de bins por dimensão (real e imaginária)
%Saídas: out - números inteiros representando X. O número de possíveis
%       os valores de out variam de 0 a (M^2-1) e X=0 é mapeado para out=M+1.
%       Por exemplo, um histograma de M^2-1 bins é suficiente para capturar todos
%       seus valores distintos.
%       As outras saídas são úteis para reconstruir aproximações de X.
%       Consulte o código-fonte para ver seu significado.
%Exemplo:
%X=[-4-4j; -4; -4+4j; -4j; 0; 4j; 4-4j; 4; 4+4j; 0; 0; 3+2j; 0.4-2.8j]
%M=3; %number of bins (quantization levels) per dimension
%[singleNumerRepresentation,delta,minimumIndex,peakValue]=ak_fromComplexToSingleInteger(X,M)
%para recuperar os números:
%rr = floor(singleNumerRepresentation / M)
%ri = rem (singleNumerRepresentation, M)
%Xrr = delta * (rr-minimumIndex + j*(ri-minimumIndex))
%disp ('quantization error')
%X-Xrr

if nargin==1
    M=11; %valor padrão
end
if rem(M,2)==0
    error('The number of bins per dimension (real or imag) must be an odd number')
end

if isreal(X)
    error('The data is real, not complex. Use hist instead of this function')
end
Xr = real(X);
Xi = imag(X);

peakValue = max(max(abs(Xr)),max(abs(Xi)));
delta = 2*peakValue / (M-1);

minimumIndex = (M-1)/2; %note que M é um número ímpar

%torná-los números positivos
Xr_indices = round(Xr / delta) + minimumIndex;
Xi_indices = round(Xi / delta) + minimumIndex;

out = M*Xr_indices + Xi_indices;


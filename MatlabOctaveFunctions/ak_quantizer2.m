function [x_q,x_i,quantizerLevels,partitionThresholds] = ...
    ak_quantizer2(x,b,xmin,xmax,forceZeroLevel)
%function [x_q,x_i,quantizerLevels]=ak_quantizer2(x,b,xmin,xmax,...
%    forceZeroLevel)
%Projetar um quantizador uniforme com a opção de criar um nível para
%representar "zero".
%Note que x_i tem valores de 0 a (2^b)-1.
if nargin < 3 %usar valores padrão
    xmin=min(x);
    xmax=max(x);
    forceZeroLevel=0;
end
M=2^b; %número de níveis de quantização

%Escolhe o valor mínimo de modo que o resultado coincida com o algoritmo de Lloyd
%quantizador ótimo quando a entrada é uniformemente distribuída. Em vez de
%delta=abs((xmax-xmin)/(M-1)); %as quantization step use:
delta=abs((xmax-xmin)/M); %passo de quantização
quantizerLevels=xmin+(delta/2) + (0:M-1)*delta; %valores de saída
if forceZeroLevel==1
    isZeroRepresented = find(quantizerLevels==0); %é 0 ali?
    if isempty(isZeroRepresented) %zero ainda não está representado
        min_abs=min(abs(quantizerLevels));
        %levar em conta que dois níveis, digamos -5 e 5, podem ser mínimos
        minLevelIndices=find( abs(quantizerLevels) == min_abs );
        %garantir que seja o maior, de modo que haja mais negativos
        %níveis do quantizador do que positivos
        closestInd=minLevelIndices(end); 
        closestToZeroValue=quantizerLevels(closestInd);
        quantizerLevels = quantizerLevels - closestToZeroValue;
        %xmin = quantizerLevels(1); %update levels
        %xmax = quantizerLevels(end);
    end
end

xminq=min(quantizerLevels);
xmaxq=max(quantizerLevels);
x_i= (x-xminq) / delta; %níveis do quantizador
x_i = round(x_i); %inteiro mais próximo
x_i(x_i<0) = 0; %impor mínimo
x_i(x_i>2^b-1) = 2^b-1; %impor máximo
x_q = x_i * delta + xminq;  %saída quantizada e decodificada

if nargout>3
   partitionThresholds = 0.5*(quantizerLevels(1:end-1) + ...
       quantizerLevels(2:end));
end
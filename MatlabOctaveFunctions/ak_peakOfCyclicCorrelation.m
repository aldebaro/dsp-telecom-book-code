function [peakValue,peakAlpha,peakLag] = ...
    ak_peakOfCyclicCorrelation(Cxx,alphas,lags,exclude0Alpha, ...
    onlyPositiveCycles)
if nargin < 5
    onlyPositiveCycles=0; %incluir ciclos negativos
end
if nargin < 4
    exclude0Alpha=0; %não excluir alpha=0 ao buscar o pico
end
[numOfCycles,numOfLags]=size(Cxx);

%desenrolar a fase (unwrap) (não funciona)
%Cphase=unwrap(angle(Cxx2));
%Cphase=transpose(unwrap(transpose(angle(Cxx2))));
%Cphase=angle(Cxx);

if exclude0Alpha==1 || onlyPositiveCycles==1 %encontrar alpha=0, será necessário
    zeroIndex = find(alphas==0);
    if isempty(zeroIndex) %tentar com mais empenho
        zeroIndex = find(abs(alphas)<1e-13);
        if isempty(zeroIndex) || length(zeroIndex)~=1
            error('Could not find alpha = 0');
        end
    end
end
if exclude0Alpha==1
    Cxx(zeroIndex,:)=0; %agora descartar valores para alpha=0
end
if onlyPositiveCycles==1 %eliminar ciclos negativos:
    Cxx=Cxx(zeroIndex:end,:); %manter apenas os ciclos positivos
    alphas=alphas(zeroIndex:end); %ajustar alpha
end
Cmag=abs(Cxx); %obter o pico com base no valor máximo de magnitude
[maxRow,maxCol]=find(Cmag==max(max(Cmag)),1); %,'first');
peakValue=Cxx(maxRow,maxCol);
peakAlpha=alphas(maxRow);
peakLag=lags(maxCol);
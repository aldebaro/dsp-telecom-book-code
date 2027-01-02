function [Sxx,alphas,omegas,SxxPhase]=ak_cyclicSpectrum(x,maxLag,P,nfft)
% function [Sxx,alphas,omegas,SxxPhase]=ak_cyclicSpectrum(x,maxLag,P,nfft)
%Espectro cíclico (convenção de Giannakis): DTFT sobre a defasagem (lag) l
%  Sxx(alpha,w) = sum_{l=-maxLag}^{maxLag} Cxx(alpha,l) exp(-j w l)
%Entradas:  x      - vetor (única realização) ou matriz (uma realização
%                  por coluna, médias de conjunto (ensemble))
%         maxLag - maior defasagem (lag) (janela de defasagem retangular)
%         P      - tamanho da grade de ciclos, alpha = 2*pi*k/P
%         nfft   - número de frequências w (padrão: 256 ou 2*maxLag+1)
%Saídas: Sxx    - ciclos (linhas) x frequências (colunas)
%         alphas, omegas - em rad, em [-pi,pi)
%         SxxPhase - fase, definida como 0 onde |Sxx| está abaixo de 1% de seu pico
%Nota: para x WSS complexo, Sxx(0,w) é igual à PSD usual avaliada em -w.
if isvector(x)
    [Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxLag,P);
else
    [Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(x,P,maxLag);
end
if nargin<4, nfft=max(256,2*maxLag+1); end
omegas=2*pi*(-floor(nfft/2):ceil(nfft/2)-1)/nfft;
Sxx=Cxx*exp(-1j*lags(:)*omegas); %sem normalização: é uma DTFT
SxxPhase=angle(Sxx);
SxxPhase(abs(Sxx)<max(abs(Sxx(:)))/100)=0;

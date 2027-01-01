function [Sxx,alphas,omegas,SxxPhase]=ak_cyclicSpectrum(x,maxLag,P,nfft)
% function [Sxx,alphas,omegas,SxxPhase]=ak_cyclicSpectrum(x,maxLag,P,nfft)
%Cyclic spectrum (Giannakis convention): DTFT over the lag l
%  Sxx(alpha,w) = sum_{l=-maxLag}^{maxLag} Cxx(alpha,l) exp(-j w l)
%Inputs:  x      - vector (single realization) or matrix (one realization
%                  per column, ensemble averages)
%         maxLag - largest lag (rectangular lag window)
%         P      - cycle grid size, alpha = 2*pi*k/P
%         nfft   - number of frequencies w (default: 256 or 2*maxLag+1)
%Outputs: Sxx    - cycles (rows) x frequencies (columns)
%         alphas, omegas - in rad, in [-pi,pi)
%         SxxPhase - phase, set to 0 where |Sxx| is below 1% of its peak
%Note: for complex WSS x, Sxx(0,w) equals the usual PSD evaluated at -w.
if isvector(x)
    [Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxLag,P);
else
    [Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(x,P,maxLag);
end
if nargin<4, nfft=max(256,2*maxLag+1); end
omegas=2*pi*(-floor(nfft/2):ceil(nfft/2)-1)/nfft;
Sxx=Cxx*exp(-1j*lags(:)*omegas); %no normalization: it is a DTFT
SxxPhase=angle(Sxx);
SxxPhase(abs(Sxx)<max(abs(Sxx(:)))/100)=0;

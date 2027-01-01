function [Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(X,alphaFFTLength,maxLag)
% function [Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(X, ...
%   alphaFFTLength,maxLag)
%Cyclic autocorrelation using ensemble averages (does not assume
%ergodicity). Convention (Giannakis, conjugate correlation):
%  R[n,l] = E{ x[n] x*[n+l] }
%  Cxx(alpha,l) = (1/L) sum_n R[n,l] exp(-j alpha n)
%For each lag, L=alphaFFTLength consecutive instants n are used, or all
%available ones if there are fewer. For a process with period P, choose
%alphaFFTLength as a multiple of P and have at least
%alphaFFTLength+maxLag rows in X, to avoid leakage at all lags.
%Inputs:  X - each column is a realization; row 1 is n=0
%         alphaFFTLength - cycle grid size (default: number of rows)
%         maxLag - default: min(alphaFFTLength,number of rows)-1
%Outputs: Cxx - cycles (rows) x lags (columns); alphas in rad, in [-pi,pi)
if isrow(X), X=X(:); end
numSamples=size(X,1);
if nargin<2, alphaFFTLength=numSamples; end
if nargin<3, maxLag=min(alphaFFTLength,numSamples)-1; end
if maxLag>=numSamples
    error('maxLag must be smaller than the number of time samples')
end
lags=-maxLag:maxLag;
Cxx=zeros(alphaFFTLength,length(lags));
for i=1:length(lags)
    l=lags(i);
    first=max(0,-l); %first n such that n+l exists
    L=min(alphaFFTLength,numSamples-abs(l));
    n=(first:first+L-1).';
    R=mean(X(n+1,:).*conj(X(n+l+1,:)),2); %R[n,l]
    folded=accumarray(mod(n,alphaFFTLength)+1,R,[alphaFFTLength 1]);
    Cxx(:,i)=fft(folded)/L;
end
Cxx=fftshift(Cxx,1);
alphas=2*pi*(-floor(alphaFFTLength/2):ceil(alphaFFTLength/2)-1)/alphaFFTLength;
if nargout==0
    mesh(lags,alphas,abs(Cxx));
    xlabel('lag l'); ylabel('cycle \alpha'); zlabel('|C_x|')
end

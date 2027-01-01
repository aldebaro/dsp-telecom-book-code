function [Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxLag,P)
% function [Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxLag,P)
%Cyclic autocorrelation from a SINGLE realization (assumes ergodicity).
%Convention (Giannakis, conjugate correlation):
%  Cxx(alpha,l) = (1/N) sum_n x[n] x*[n+l] exp(-j alpha n)
%The sum runs over all n (starting at 0) for which n and n+l are in range.
%Inputs:  x      - vector with N samples
%         maxLag - lags are -maxLag:maxLag (default: min(N-1,32))
%         P      - number of cycles, alpha = 2*pi*k/P (default: N)
%Outputs: Cxx    - P x (2*maxLag+1), cycles in rows and lags in columns
%         alphas - cycles in rad, in [-pi,pi)
%         lags   - -maxLag:maxLag
x=x(:);
N=length(x);
if nargin<2, maxLag=min(N-1,32); end
if nargin<3, P=N; end
if maxLag>=N
    error('maxLag must be smaller than the number of samples')
end
lags=-maxLag:maxLag;
Cxx=zeros(P,length(lags));
for i=1:length(lags)
    l=lags(i);
    n=(max(0,-l):min(N,N-l)-1).'; %absolute time, also for negative lags
    y=x(n+1).*conj(x(n+l+1));
    %exp(-j*2*pi*k*n/P) has period P in n: fold y modulo P and use the FFT
    folded=accumarray(mod(n,P)+1,y,[P 1]);
    Cxx(:,i)=fft(folded)/N;
end
Cxx=fftshift(Cxx,1);
alphas=2*pi*(-floor(P/2):ceil(P/2)-1)/P;
if nargout==0
    subplot(211), mesh(lags,alphas,abs(Cxx));
    xlabel('lag l'); ylabel('cycle \alpha'); zlabel('|C_x|')
    subplot(212), mesh(lags,alphas,angle(Cxx));
    xlabel('lag l'); ylabel('cycle \alpha'); zlabel('phase (rad)')
end

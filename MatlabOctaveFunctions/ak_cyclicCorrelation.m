function [Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxLag,P)
% function [Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxLag,P)
%Autocorrelação cíclica a partir de uma ÚNICA realização (assume ergodicidade).
%Convenção (Giannakis, correlação conjugada):
%  Cxx(alpha,l) = (1/N) sum_n x[n] x*[n+l] exp(-j alpha n)
%O somatório percorre todos os n (começando em 0) para os quais n e n+l estão dentro do intervalo.
%Entradas:  x      - vetor com N amostras
%         maxLag - as defasagens (lags) são -maxLag:maxLag (padrão: min(N-1,32))
%         P      - número de ciclos, alpha = 2*pi*k/P (padrão: N)
%Saídas: Cxx    - P x (2*maxLag+1), ciclos nas linhas e defasagens (lags) nas colunas
%         alphas - ciclos em rad, em [-pi,pi)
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
    n=(max(0,-l):min(N,N-l)-1).'; %tempo absoluto, também para defasagens (lags) negativas
    y=x(n+1).*conj(x(n+l+1));
    %exp(-j*2*pi*k*n/P) tem período P em n: dobre y módulo P e use a FFT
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

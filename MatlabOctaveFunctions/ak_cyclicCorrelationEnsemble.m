function [Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(X,alphaFFTLength,maxLag)
% function [Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(X, ...
%   alphaFFTLength,maxLag)
%Autocorrelação cíclica usando médias de conjunto (ensemble) (não assume
%ergodicidade). Convenção (Giannakis, correlação conjugada):
%  R[n,l] = E{ x[n] x*[n+l] }
%  Cxx(alpha,l) = (1/L) sum_n R[n,l] exp(-j alpha n)
%Para cada defasagem (lag), L=alphaFFTLength instantes consecutivos n são usados, ou todos
%os disponíveis se houver menos. Para um processo com período P, escolha
%alphaFFTLength como um múltiplo de P e ter pelo menos
%alphaFFTLength+maxLag linhas em X, para evitar vazamento em todas as defasagens (lags).
%Entradas:  X - cada coluna é uma realização; a linha 1 é n=0
%         alphaFFTLength - tamanho da grade de ciclo (padrão: número de linhas)
%         maxLag - padrão: min(alphaFFTLength,número de linhas)-1
%Saídas: Cxx - ciclos (linhas) x defasagens (lags) (colunas); alphas em rad, em [-pi,pi)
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
    first=max(0,-l); %primeiro n tal que n+l exista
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

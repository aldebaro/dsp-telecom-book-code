function ak_validateCyclic
%Valida as funções cicloestacionárias em relação à teoria exata. Sinal de teste:
%complexo, com ciclos 0 e +-w0 e defasagens (lags) não nulas -1, 0, 1, tais que
%erros de conjugação, sinal da defasagem (lag), sinal do ciclo e eixo da transformada são visíveis.
%  x[n] = p[n] v[n],  p[n] = 1 + a exp(j w0 n),  v[n] = w[n] + b w[n-1]
%w[n] é ruído branco complexo próprio com variância unitária.
if exist('OCTAVE_VERSION','builtin'), randn('state',1); else, rng(1); end
P=8; w0=2*pi/P; a=0.5*exp(0.7j); b=0.6j; maxLag=3;

x=generate(P*40000,1,w0,a,b);   %uma realização longa
X=generate(3*P+maxLag,20000,w0,a,b); %muitas realizações curtas

[C1,al1,lags]=ak_cyclicCorrelation(x,maxLag,P);
[C2,al2]=ak_cyclicCorrelationEnsemble(X,3*P,maxLag);
T1=theory(al1,lags,w0,a,b); T2=theory(al2,lags,w0,a,b);
report('C, single realization',max(abs(C1(:)-T1(:))),0.04);
report('C, ensemble',max(abs(C2(:)-T2(:))),0.04);

[S,al,om]=ak_cyclicSpectrum(x,maxLag,P);
TS=theory(al,lags,w0,a,b)*exp(-1j*lags(:)*om);
report('S, single realization',max(abs(S(:)-TS(:))),0.08);

%simetria de defasagem (lag) negativa: C(alpha,-l)=exp(-j alpha l) C*(-alpha,l)
l=1; e=0;
for k=0:P-1
    alpha=al1(k+1); km=find(abs(angle(exp(1j*(al1+alpha))))<1e-9);
    lhs=C1(k+1,lags==-l); rhs=exp(-1j*alpha*l)*conj(C1(km,lags==l));
    e=max(e,abs(lhs-rhs));
end
report('negative-lag symmetry',e,1e-3); %difere apenas pelos termos de borda

%WGN modulado do livro: portadora cos, apenas a defasagem (lag) 0 é não nula
Pm=30; phi=pi/5; N=1000*Pm;
xm=randn(N,1).*cos(2*pi/Pm*(0:N-1).'+phi);
[C,al,lg]=ak_cyclicCorrelation(xm,2,Pm);
T=zeros(size(C));
T(abs(al)<1e-9,lg==0)=1/2;
T(abs(al-4*pi/Pm)<1e-9,lg==0)=exp(2j*phi)/4;
T(abs(al+4*pi/Pm)<1e-9,lg==0)=exp(-2j*phi)/4;
report('modulated WGN',max(abs(C(:)-T(:))),0.02);

function x=generate(N,M,w0,a,b)
w=(randn(N+1,M)+1j*randn(N+1,M))/sqrt(2);
v=w(2:end,:)+b*w(1:end-1,:);
p=1+a*exp(1j*w0*(0:N-1).');
x=repmat(p,1,M).*v;

function T=theory(alphas,lags,w0,a,b)
T=zeros(length(alphas),length(lags));
for i=1:length(lags)
    l=lags(i);
    rv=(1+abs(b)^2)*(l==0)+conj(b)*(l==1)+b*(l==-1); %E{v[n]v*[n+l]}
    T(abs(alphas)<1e-9,i)=(1+abs(a)^2*exp(-1j*w0*l))*rv;
    T(abs(alphas-w0)<1e-9,i)=a*rv;
    T(abs(alphas+w0)<1e-9,i)=conj(a)*exp(-1j*w0*l)*rv;
end

function report(name,err,tol)
status='PASS'; if err>tol, status='FAIL'; end
fprintf('%-24s max error %.4f (tol %.3f)  %s\n',name,err,tol,status);

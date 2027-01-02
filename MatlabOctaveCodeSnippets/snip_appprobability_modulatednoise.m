M=5000; %número de realizações para estatísticas de conjunto (ensemble)
N=1000; %número de amostras de cada realização
P=30; %período da senoide (em amostras)
X=zeros(N,M); %pré-aloca espaço em memória
Wc=2*pi/P; Phc=pi/5; %frequência e fase da portadora, ambas em radianos
n=0:N-1; carrier=transpose(cos(Wc*n+Phc)); %o mesmo para todas as realizações
%carrier(carrier>0)=1; carrier(carrier<0)=-1; %if wants square wave
for m=1:M %para cada realização
    X(:,m)=randn(N,1).*carrier; %WGN modulado por portadora senoidal
end

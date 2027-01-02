M=4; %Ordem PAM
constellation = -(M-1):2:M-1; %Constelação PAM
N=10000000; %número de símbolos PAM
m=constellation(floor(rand(1,N)*M)+1); %símbolos PAM aleatórios
Ec=mean(m.^2); %energia média da constelação
L=4; %fator de sobreamostragem 
p=[1:8]; %pulso formatador arbitrário com duração maior que L
mu=zeros(1,L*N); mu(1:L:end)=m; %sinal com upsampling
s=filter(p,1,mu); %gerar sinal PAM
Ep=sum(p.^2); Pu=mean(mu.^2); Ps=mean(s.^2); 
disp(['Ec=' num2str(Ec) ' and Pu=Ec/L=' num2str(Pu)])
disp(['Pu*Ep=' num2str(Pu*Ep) ' should be equal to Py=' num2str(Ps)])


numRealizations = 500; numSamples = 4000; %500 formas de onda
X=2*[floor(2*rand(numSamples,numRealizations))-0.5];
L=4; %fator de sobreamostragem (upsampling neste contexto)
Xu=zeros(L*numSamples,numRealizations);%pré-aloca espaço em memória
Xu(1:L:end,:)=X; %gerar realizações sobreamostradas
[Rx,n1,n2] = ak_correlationEnsemble(Xu,15); %estimar correlação
mesh(n1,n2,Rx); %Gráfico 3D


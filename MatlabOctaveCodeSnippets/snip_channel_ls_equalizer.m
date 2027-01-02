rng('default'), rng(10); %definir uma semente
Nw=10; %número de coeficientes do equalizador
h=[5.1; 0; 0; 0.5; 3; 0.2; -0.1]; %resposta ao impulso do canal
Nh=length(h); %número de coeficientes da resposta ao impulso
Hhat=convmtx(h,Nw); %matriz de convolução. Note que Hhat*w = conv(w,h)
Nc=Nw+Nh-1; %número de elementos na saída da convolução
MSEvalues=zeros(Nc,1); %pré-aloca espaço em memória
for Delta=1:Nc %buscar o melhor atraso Delta
    e=zeros(Nc,1); e(Delta)=1; %criar vetor para imitar impulso
    w=pinv(Hhat)*e; %encontrar o equalizador
    %w2=inv(Hhat'*Hhat)*Hhat'*e; %use pseudoinverse property
    %max(abs(w-w2)) %comparar com pinv
    MSEvalues(Delta)=mean(abs(Hhat*w - e).^2); %calcular o MSE
end
stem(1:Nc,MSEvalues), xlabel('delay \Delta'), ylabel('MSE') %plotar
[minMSE,bestDelta]=min(MSEvalues) %encontrar o melhor atraso e seu MSE
guessBestDelta=round((Nc-1)/2) %estimar o melhor valor de atraso
e=zeros(Nc,1); e(bestDelta)=1; %criar vetor com o melhor atraso
wbest=inv(Hhat'*Hhat)*Hhat'*e; %melhor equalizador
%% Verifica o desempenho da equalização
stem(e), hold on, stem(conv(h,wbest),'r')
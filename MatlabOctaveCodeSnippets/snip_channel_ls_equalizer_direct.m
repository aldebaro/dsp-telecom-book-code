rng('default'), rng(10); %definir uma semente
Nw=5; %número de coeficientes do equalizador
h=[0.1; 0; 0; 0.5; 3; 0.2; -0.1]; %resposta ao impulso do canal
x=transpose(1:11); %sequência de treinamento arbitrária como vetor coluna
Nx=length(x);
if Nw >= Nx
    error('System should be overdetermined. Use Nw < Nx')
end
y=conv(x,h); %convolver a entrada com a resposta ao impulso do canal
Ycomplete=convmtx(y,Nw); %matriz de convolução completa
%Ycomplete=convmtx(transpose(1:Ny),Nw) %complete convolution matrix
[Ny temp]=size(Ycomplete); %Ny=Nx+length(h)+Nw-2, result of 2 conv's
MSEvalues=zeros(Ny-Nx+1,1); %pré-aloca espaço em memória
for Delta=1:Ny-Nx+1 %Ny-Nx+1 %busca pelo melhor atraso Delta
    Yhat=Ycomplete(Delta:Delta+Nx-1,:); %matriz de convolução atrasada
    w=pinv(Yhat)*x; %encontrar o equalizador    
    %w2=inv(Yhat'*Yhat)*Yhat'*x; %design using the property
    %max(abs(w-w2)) %comparar com pinv
    MSEvalues(Delta)=mean(abs(Yhat*w - x).^2); %calcular o MSE
end
stem(1:Ny-Nx+1,MSEvalues), xlabel('delay \Delta'), ylabel('MSE')%plotar
[minMSE,bestDelta]=min(MSEvalues) %encontrar o melhor atraso e seu MSE
Yhat=Ycomplete(bestDelta:bestDelta+Nx-1,:); %matriz de convolução
wbest=pinv(Yhat)*x; %encontrar o equalizador    
%wbest2=inv(Yhat'*Yhat)*Yhat'*x; %find the equalizer
%% Verifica o desempenho da equalização
stem(conv(h,wbest))
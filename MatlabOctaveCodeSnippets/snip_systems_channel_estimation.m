Nx=10; %número de amostras da sequência de treinamento de entrada
x=randn(Nx,1); %sinal de entrada arbitrário, como um vetor coluna
h=[1;0.4;0.3;-0.2;0.1]; %canal arbitrário, também como um vetor coluna
X=convmtx(x,length(h)); %preparar para convolução como matriz
y=X*h; %ou y=conv(x,h), passar o sinal de entrada pelo canal
y=y+0.3*randn(size(y)); %adicionar algum ruído aleatório
h_est=pinv(X)*y %Estimativa LS via pseudoinversa de M-P usando pinv
h_est2=inv(X'*X)*X'*y %estimativa LS alternativa via pseudoinversa de M-P
MSE=mean(abs(h-h_est).^2) %erro quadrático médio com pinv
MSE2=mean(abs(h-h_est2).^2) %erro quadrático médio via propriedade
NMSE=10*log10(MSE/mean(abs(h).^2)) %MSE normalizado em dB
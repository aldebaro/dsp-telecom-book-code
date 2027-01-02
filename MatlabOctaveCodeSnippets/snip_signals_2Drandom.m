N = 100000; %número de vetores 2-D
mu=[2 3]; %média
C=[1 0.5 ; 0.5 10]; %matriz de covariância
r = octave_mvnrnd(mu,C,N); %octave_mvnrnd ou mvnrnd 
numbiny = 30; numbinx = 30; %número de bins para o histograma
Cest=cov(r) %verificar a matriz de covariância estimada (deve ser próxima de C)
mu_est=mean(r) %média estimada
R=C+mu'*mu %matriz de correlação teórica
Rest=Cest + mu_est'*mu_est %matriz de correlação estimada
[n,xaxis,yaxis]=ak_hist2d(r(:,1),r(:,2),numbinx,numbiny); %histograma
mesh(xaxis,yaxis,n); pause %plotar histograma
contour(xaxis,yaxis,n); xlabel('x1'); ylabel('x2'); %e seu contorno



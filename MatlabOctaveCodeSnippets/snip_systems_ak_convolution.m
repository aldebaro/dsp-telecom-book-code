x1=1:3; %definir sequência x1
x2=5:8; %definir sequência x2
nx1=-3:-1; %definir abscissa para x1
nx2=2:5; %definir abscissa para x2
subplot(311); stem(nx1,x1)
subplot(312); stem(nx2,x2)
[y,n]=ak_convolution2(x1,x2,-3,2); %calcular a convolução
subplot(313); stem(n,y) %mostrar resultado com eixo de tempo adequado


%gerar uma representação 3D do sistema H(z)=3 - 2z^(-1).
clear all
%% Figura do livro [linear_systems]: Uma representação 3-d do sistema $H(z)=3 - 2z^{-1}$. Quando
%  $x[n]=x[n-1]=0$, então $y[n]=3x[n]-2x[n-1]=0$, como exigido para todos os sistemas lineares.
close all
clf
randn('state',0) %definir semente
%primeiro apenas obter alguns valores de saída a partir de um exemplo da entrada x[n]
N=20;

if 0 %a figura estava difícil de entender, remover
    r=linspace(1,2,N); %um segmento de reta
    x=r+randn(1,N); %adicionar ruído
    %y=filter([3 -2],1,x); %filter with B(z)=3-2z^(-1) and A(z)=1
    xnm1=[0 x(1:N-1)]; %organizar x[n-1] em vetor
    y=3*x-2*xnm1;
    subplot(121)
    plot3(x,xnm1,y)
    xlabel('x[n]')
    ylabel('x[n-1]')
    zlabel('y[n]')
    grid
    subplot(122)
end
%agora usar uma grade para facilitar a visualização
x=[0 linspace(-2,4,N)]; %tornar (0,0) o primeiro ponto
xnm1=[0 linspace(-2,4,N)];
y=zeros(N,N);
for i=1:N+1
    for j=1:N+1
        y(i,j)=3*x(j)-2*xnm1(i);
    end
end
hobj=mesh(x,xnm1,y)
xlabel('x[n]')
ylabel('x[n-1]')
zlabel('y[n]')
makedatatip(hobj,[1; 1; 1]) %use este truque porque (0,0) é o primeiro ponto

writeEPS('linear_systems')
function figs_signals_correlationcoeff
%% Figura do livro [examplecorrelations]: Gráfico de dispersão da idade do cliente versus unidades compradas para três
%  produtos. Essas duas variáveis apresentam correlação positiva para o produto B, negativa para o C e são
%  descorrelacionado para o produto A.
clf
randn('seed',1);
subplot(311)
%gerar N vetores gaussianos bidimensionais
C=[4 0;0 1]; %matriz de covariância
mu=[30 6];  %média
plotOneGaussian(mu,C);
text(23,8,'product A')
%legend('product A')

subplot(312)
C=[4 0.99;0.99 1]; %matriz de covariância
mu=[30 12];  %média
plotOneGaussian(mu,C);
ylabel('y (number of purchased units)')
text(24.6,14,'product B')

if 0
    C=[4 0.1;0.1 1]; %matriz de covariância
    mu=[30 6];  %média
    plotOneGaussian(mu,C); pause %atualmente desabilitado
end

subplot(313)
C=[4   -1.4593;   -1.4593    2];
mu=[30 8];  %média
plotOneGaussian(mu,C);
xlabel('x (customer age)'); 
text(23,6,'product C')

if 0
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(3)=floor(x(3)*0.6); %ajustar o tamanho tornando-o mais "largo"
set(gcf, 'Position',x);
end
if 0
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(4)=floor(x(4)*1.2); %ajustar o tamanho tornando-o mais "alto"
set(gcf, 'Position',x);
end

writeEPS('examplecorrelations','font12Only');
end

function plotOneGaussian(mu,C)
N=1000;     %número de exemplos
x=octave_mvnrnd(mu,C,N); %cada linha é um vetor gaussiano 2-d
disp(['Below are the following info: specified Cov, empirical cov(), ' ...
    'empirical corrcoef() and empirical mean'])
if 0
    [row,col]= find(x(:,1)<0);
    x([row;col])=[0,0];
end
%mostrar algumas informações
C
corrcoef(x)
cov(x)
mean(x)
plot(x(:,1),x(:,2),'x') %plotar dados
end
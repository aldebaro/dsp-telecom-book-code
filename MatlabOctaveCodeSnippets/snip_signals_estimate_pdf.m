B=10; %número de bins
x=randn(1,100); %números aleatórios ~ G(0,1)
[n2,x2]=ak_normalize_histogram(x,B);%PDF via histograma normalizado
a=-3:0.1:3; %use intervalo de [-3std, 3std] em torno da média
plot(x2,n2,'o-',a,normpdf(a),'x-') %estimativa vs. PDF teórica


x=[1 -2 3 4 5 -1]; %algum sinal
y=[3 1 -2 -2 1 -4 -3 -5 -10]; %o outro sinal
[c,lags]=xcorr(x,y); %encontrar a correlação cruzada
L = lags(find(abs(c)==max(abs(c)))); %defasagem (lag) para o máximo
if L>0
	x(1:L)=[]; %excluir as primeiras L amostras de x
else
	y(1:-L)=[]; %excluir as primeiras L amostras de y
end
if length(x) > length(y) %garantir que os comprimentos sejam os mesmos
	x=x(1:length(y));
else
	y=y(1:length(x));
end
plot(x-y); title('error between aligned x and y');


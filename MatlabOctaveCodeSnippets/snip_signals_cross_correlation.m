x=1:3; %algum sinal
y=[(3:-1:1) x]; %o outro sinal
[c,lags]=xcorr(x,y); %encontrar a correlação cruzada
max(c) %mostrar o valor máximo de correlação cruzada
L = lags(find(c==max(c))) %defasagem (lag) para a máxima correlação cruzada
stem(lags,c); %plotar
xlabel('lag (samples)'); ylabel('cross-correlation') 


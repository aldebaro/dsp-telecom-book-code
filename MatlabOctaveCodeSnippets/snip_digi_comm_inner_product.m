N=4; %comprimento dos vetores para produto interno
x=(1:N)+j*(N:-1:1); %definir alguns sinais complexos como vetores linha, tais
y=rand(1,N)+j*rand(1,N); %que fliplr inverte a ordenação
innerProduct = sum(x.*conj(y))
innerProductViaXcorr=xcorr(x,y,0) %correlação cruzada na origem
innerProductViaConv=conv(x,conj(fliplr(y))); %use o segundo argumento
innerProductViaConv=innerProductViaConv(N) %amostra de interesse

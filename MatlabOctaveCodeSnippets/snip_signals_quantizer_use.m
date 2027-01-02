delta=0.5; %passo de quantização
b=3; %número de bits, a ser usado aqui no intervalo -2^(b-1) a 2^(b-1)-1
x=[-5:.01:4]; %definir faixa dinâmica de entrada
[xq,x_integers] = ak_quantizer(x,delta,b); %quantizar
plot(x,xq), grid    %gerar gráfico


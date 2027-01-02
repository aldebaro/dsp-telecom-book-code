x=[3 0 4 0 5]; %algumas amostras de sinal
y=fliplr(x); %reversão temporal
n1=0:4; %o eixo de 'tempo'
n2=-4:0; %o eixo 'invertido no tempo'
subplot(211); stem(n1,x); title('x[n]'); 
subplot(212); stem(n2,y); title('y[n]'); 


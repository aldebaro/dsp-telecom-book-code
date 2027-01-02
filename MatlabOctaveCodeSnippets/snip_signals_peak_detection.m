load sunspot.dat; %o arquivo de dados
year=sunspot(:,1); %primeira coluna
wolfer=sunspot(:,2); %segunda coluna
%plot(year,wolfer); title('Sunspot Data') %plot raw data
x=wolfer-mean(wolfer); %remover a média
[R,lag]=xcorr(x); %calcular a autocorrelação
plot(lag,R); hold on;
index=find(lag==11); %sabemos que o 2º pico tem defasagem (lag)=11
plot(lag(index),R(index),'r.', 'MarkerSize',25);
text(lag(index)+10,R(index),['2nd peak at lag=11']);


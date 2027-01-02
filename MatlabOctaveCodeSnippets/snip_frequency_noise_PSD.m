N = 300; % número de amostras e tamanho da FFT
power_x = 600; %potência de ruído desejada em Watts
Fs = 1; %frequência de amostragem = BW = 1
x=sqrt(power_x) * randn(1,N); %Ruído branco gaussiano
actualPower = mean(x.^2) %a potência realmente obtida 
[Sk,F]=periodogram(x,[],[],Fs,'twosided'); %periodograma 
subplot(211), plot(2*pi*F,Sk); %plotar periodograma
Sx_th=power_x*ones(1,length(F)); %PSD teórica
mean(Sk) %neste caso, coincide com actualPower
disp(['Periodogram standard deviation=' num2str(std(Sk))])
hold on; h=plot(2*pi*F,Sx_th,'r:','lineWidth',3);
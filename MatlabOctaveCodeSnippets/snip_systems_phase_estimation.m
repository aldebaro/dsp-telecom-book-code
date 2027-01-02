[h,Fs,b]=readwav('impulseResponses.wav');
nstart=11026; %quando o segundo \delta[n] ocorre em impulses.wav
nend=22050; %o segmento termina antes do terceiro \delta[n] em impulses.wav
h=double(h(nstart:nend)); %segmentar e converter h para double
N=length(h)-1; %é conveniente tornar N um número par para usar N/2
H=fft(h,N); %calcular a FFT
p = unwrap(angle(H(1:N/2+1))); %desenrolar a fase (unwrap) para frequências positivas.
f=Fs/N*(0:N/2)/1000; %criar abscissa em kHz. Fs/N é a largura do bin
handler=plot(f,p); xlabel('f (kHz)'),ylabel('\angle{H(f)} (rad)')
k1=1500; k2=4000; makedatatip(handler,[k1,k2]); %escolha quaisquer 2 pontos
%Calcular a derivada como a inclinação. Converter de kHz para rad/s primeiro:
groupDelayInSeconds = -atan2(p(k2)-p(k1),2*pi*1000*(f(k2)-f(k1)))


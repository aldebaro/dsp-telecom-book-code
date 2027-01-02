subplot(222); pwelch(yce,[],[],[],Fs); %yce e Fs definidos anteriormente
Pyce=pwelch(yce,[],[],[],Fs); %recalcular a PSD, armazenar o resultado em Pyce
f=linspace(-Fs/2,Fs/2,length(Pyce)); %criar um eixo de frequências
subplot(224); plot(f,fftshift(10*log10(Pyce))); %de -Fs/2 a Fs/2

%3) DTFS via FFT
N=8000;
n=0:N-1;
w1=2*pi/4;
w2=2*pi/400;
x=10+8*cos(w1*n)+5*cos(w2*n+3);
fp=fopen('dtfs_via_fft.floatbigendian','w','b');
fwrite(fp,x,'float');
fclose(fp);
if 0
    fp=fopen('dtfs_via_fft.floatbigendian','r','b');
    y=fread(fp,Inf,'float');
    fclose(fp);
end
%4) DTFT via FFT: snip_transforms_DTFT_pulse.m
N=512; %Tamanho da DFT
N1=5; %núm. de amostras não nulas no pulso (aperiódico)
x=[ones(1,N1) zeros(1,N-N1)]; %sinal x[n]
writewav(x,1,'dtft_via_fft');
%[y,Fs]=readwav('dtft_via_fft');

%análise de frequência
N=256; %número de amostras disponíveis de x1 e x2
n=0:N-1; %abscissa
kweak=32; %Bin da FFT onde o cosseno fraco está localizado
kstrong1=38; %Bin da FFT para o cosseno forte em x1
weakSigal = 1*cos((2*pi*kweak/N)*n+pi/3); %parcela comum
x1=100*cos((2*pi*kstrong1/N)*n+pi/4) + weakSigal; %x1[n]
writewav(x1/101,8000,'sinusoids1.wav');
[y,Fs]=readwav('sinusoids1.wav');

kstrong2=39.5; %localização para cosseno forte em x2
x2=100*cos((2*pi*kstrong2/N)*n+pi/4) + weakSigal; %x2[n]
writewav(x2/101,8000,'sinusoids2.wav');



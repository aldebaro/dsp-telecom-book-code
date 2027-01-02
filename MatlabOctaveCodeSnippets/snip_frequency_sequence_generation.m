N=256; %número de amostras disponíveis de x1 e x2
n=0:N-1; %abscissa
kweak=32; %Bin da FFT onde o cosseno fraco está localizado
kstrong1=38; %Bin da FFT para o cosseno forte em x1
weakSignal = 1*cos((2*pi*kweak/N)*n+pi/3); %termo comum
x1=100*cos((2*pi*kstrong1/N)*n+pi/4) + weakSignal; %x1[n]
kstrong2=37.5; %localização para cosseno forte em x2
x2=100*cos((2*pi*kstrong2/N)*n+pi/4) + weakSignal; %x2[n]


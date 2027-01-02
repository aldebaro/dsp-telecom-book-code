B=[1+3j -0.8-2j]; %Filtro passa-altas MA com coeficientes complexos
%B=[1 0.8]; %MA lowpass filter with real coefficients
x=randn(1,10000); %gerar ruído branco
Px=mean(abs(x).^2) %potência do sinal de entrada
Fs=1; %Fs = BW = 1 Dhz to obtain discrete-time PSD
y=filter(B,1,x); %gerar processo MA(1)
[Syy,f]=ak_psd(y,Fs); %encontrar a PSD pelo método de Welch
plot(2*pi*f,Syy), hold on %plotar PSD estimada em dBm/Dhz
Hmag2=(B(1)*conj(B(2))*exp(1j*2*pi*f))+sum(abs(B).^2)+ ...
    (conj(B(1))*B(2)*exp(-1j*2*pi*f));
plot(2*pi*f,10*log10(Hmag2/1e-3),'r')%teórico, em dBm/Dhz
xlabel('\Omega (rad)'); ylabel('S(e^{j\Omega})  dBm/Dhz'), axis tight
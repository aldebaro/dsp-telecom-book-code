%Simulação de Monte Carlo para comparar com o teórico
%expressão para código de linha RZ unipolar
close all
Rsym=6; %símbolos (bits neste caso) por segundo
Tsym=1/Rsym; %período de símbolo
A=1;
B=1;
M=4; %Tsym/M é o suporte do pulso formatador
oversampling=24; %precisa ser um múltiplo de M
N=100000; %número de símbolos
Fs=oversampling*Rsym;
x=rand(1,N)>=0.5; %converter para amplitudes 0 ou 1
x=B*x;
%x=2*(x-0.5); %convert to -1 or 1 amplitudes
%p=ones(oversampling/4,1); %p=ones(oversampling,1);
p=[ones(oversampling/M,1); ... %mimics a RZ pulse 
    zeros(oversampling-oversampling/M,1)]; %(sobreamostragem é "Tsym")
p=A*p;
%p=[ones(oversampling/2,1); -ones(oversampling/2,1)]; 
s=zeros(N*oversampling,1);
s(1:oversampling:end)=x;
s=filter(p,1,s);

%% Estimação da PSD com bins de FFT grandes (variância pequena)
window=512; %comprimento da janela
noverlap=window/2; %número de amostras sobrepostas
fftsize=window; 
%se você usar abaixo, o resultado fica deslocado em 3 dB:
%[P,f]=pwelch(s,window,noverlap,fftsize,fs,'onesided');
[P,f]=pwelch(s,window,noverlap,fftsize,Fs,'twosided');
f=f(1:window/2); %f vai de 0 a fs...
P=P(1:window/2); %manter apenas de 0 a fs/2
plot(f,10*log10(P),'r');
xlabel('frequency (Hz)')
ylabel('PSD (dBW / Hz)')
%axis([0 20 -50 0])
grid
hold on

%% Expressão teórica da PSD 
%rzunipolar=1^2*Tsym*sinc(f*Tsym).^2; %theoretical expression
constantFactor=A^2*B^2*Tsym/(4*M^2);
rzunipolar=constantFactor*sinc(f*Tsym/M).^2;
psddB = 10*log10(rzunipolar);
plot(f,psddB,'b-')
%gerar impulsos
maxMultiple=ceil(max(f)/Rsym);
impAbscissa=[];
for i=1:maxMultiple
    if i/M ~= round(i/M)
        impAbscissa = [impAbscissa i];
    end
end
%impAbscissa = Rsym*[-fliplr(impAbscissa) 0 impAbscissa];
impAbscissa = Rsym*[0 impAbscissa];
impulsesArea=(1/Tsym)*constantFactor*sinc(impAbscissa*Tsym/M).^2;
impulsesStarts=constantFactor*sinc(impAbscissa*Tsym/M).^2;
impulsesStops=impulsesStarts+impulsesArea;
ak_impulseplotOnCurve(impAbscissa,10*log10(impulsesStarts),...
    10*log10(impulsesStops),axis)
legend('Simulated','Theoretical');
axis([-2 72 -80 -10])

writeEPS('psd_rz_unipolar_small_variance','font12Only');
%% Estimação da PSD com bins de FFT pequenos (variância grande)
clf
[P2,f2]=ak_psd(s,Fs);
plot(f2,P2-30,'r'); %converter dBm/Hz em dBW/Hz subtraindo 30 dB
hold on
plot(f,psddB,'b-')
ak_impulseplotOnCurve(impAbscissa,10*log10(impulsesStarts),...
    10*log10(impulsesStops),axis)
legend('Simulated','Theoretical');
xlabel('frequency (Hz)')
ylabel('PSD (dBW / Hz)')
%axis([0 20 -50 0])
grid
axis([-2 72 -80 20])
writeEPS('psd_rz_unipolar_large_variance','font12Only');

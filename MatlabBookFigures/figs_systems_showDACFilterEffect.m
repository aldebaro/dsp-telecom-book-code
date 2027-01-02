function figs_systems_showDACFilterEffect(BW)
% BW - largura de banda do sinal BW
%Exemplo: Fc=80e3 para situação ruim e Fc=25e3 para situação boa
Fc = BW; %Fc é a frequência de corte que impõe a largura de banda (BW) do sinal
%% Simula o filtro de reconstrução analógico após um DAC usando dois
%frequências de amostragem, com a mais alta desempenhando o papel de analógico
%processamento. 
randn('state',0); %reiniciar o gerador de números aleatórios gaussianos
N=10000; %número de amostras
Fs=200e3; %frequência de amostragem em Hz
P=10; %fator de upsampling
Fs2=P*Fs; %nova frequência de amostragem, para simular processamento analógico
x=sqrt(100)*randn(1,N); %gaussiano branco com potência arbitrária=10 Watts
[B1,A1]=butter(20,Fc/(Fs/2)); %filtro com freq. de corte de 100 kHz
y=filter(B1,A1,x); %gerar um sinal limitado em banda
xu=zeros(1,P*length(y)); %criar zeros para superamostragem
xu(1:P:end)=y; %realiza o upsampling
[B2,A2]=butter(5,Fc/(Fs2/2)); %filtrar em Fs2 e f_cutoff=100 kHz
yu=filter(B2,A2,xu); %gerar sinais limitados em banda
%% Plotar gráficos
% 1º gráfico
[S,f]=ak_psd(xu,Fs2); %plotar o sinal a uma taxa de amostragem mais alta
clf, subplot(211)
plot(f/1e3,S);xlabel('f (kHz)');ylabel('PSD (dBm/Hz)');
hold on
[H,w]=freqz(B2,A2); %sobrepõe o filtro
plot(Fs2*w/(2*pi)/1e3,20*log10(abs(H)),'r'); %positivo e negativo..
plot(-Fs2*(fliplr(w))/(2*pi)/1e3,fliplr(20*log10(abs(H))),'r');%frequências
grid, set(gca,'XTick',[(-10*Fs:Fs:10*Fs)/1e3])
axis([-5*Fs/1e3 5*Fs/1e3 -150 10]) %aplicar zoom
title(['Fs=' num2str(Fs/1e3) ' kHz and BW=' num2str(Fc/1e3) ' kHz'])
h=legend('Sampled signal','Analog Filter');
set(h,'Location','SouthWest');
ylabel('|Y(e^{2\pi T_s f}| (dB)')%é PSD, mas explicar como |.| em vez disso
% 2º gráfico
[S,f]=ak_psd(yu,Fs2); %sinal após o "filtro de reconstrução" do DAC
subplot(212)
plot(f/1e3,S);xlabel('f (kHz)');ylabel('PSD (dBm/Hz)');
grid, set(gca,'XTick',[(-10*Fs:Fs:10*Fs)/1e3])
myaxis = axis; 
axis([-2*Fs/1e3 2*Fs/1e3 myaxis(3) myaxis(4)]); %aplicar zoom
h=legend('Analog signal');
set(h,'Location','NorthWest');
ylabel('|Y(f)| (dB)') %é uma PSD, mas explicar como |Y(f)| em vez disso
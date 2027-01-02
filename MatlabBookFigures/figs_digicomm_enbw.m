Fs = 1000; %frequência de amostragem em Hz
fc = 50; %frequência de corte do filtro em Hz
[B,A]=butter(4,fc/(Fs/2)); %Filtro Butterworth de 4ª ordem
N=100; %número de amostras na resposta ao impulso hn
hn = impz(B,A,100); %resposta ao impulso
Hf = fftshift(fft(hn)); %DTFT amostrada
equivalentBW = enbw(hn,Fs); %estimar largura de banda equivalente de ruído
%o código para plotar a figura continua a partir daqui...
freq = -(Fs/2):Fs/N:Fs/2-(Fs/N);
HfdB = 20*log10(abs(Hf));
maxHfMagnitude = max(HfdB);
thresholdPlot = 160; %dB
minHfMagnitude = max(maxHfMagnitude-thresholdPlot,min(HfdB));
%% Plotar
%% Figura do livro [digi_comm_enbw]: Magnitude bilateral da DTFT em dB de um Butterworth de quarta ordem
%  filtro com frequência de corte de 50 Hz e o filtro ideal equivalente. O título do gráfico informa o
%  ENBW bilateral retornada por enbw do Matlab ($102.4$ Hz, o dobro da ENBW unilateral de $51.2$ Hz em
%  Eq. enbw); observe que as linhas de referência tracejadas na Listagem figs_digicomm_enbw são desenhadas em $\pm
%  102.4$ Hz usando esse valor bilateral, enquanto o retângulo passa-baixas ideal de mesma potência de ruído
%  abrange $[-ENBW, +ENBW] = [-51.2, +51.2]$ Hz.
clf
s1 = ak_plotStyle(1);
s3 = ak_plotStyle(3);
plot(freq,HfdB, s1.args{:}); xlabel('f (Hz)'); ylabel('dB');
hold on;
plot([-equivalentBW -equivalentBW],[minHfMagnitude maxHfMagnitude],'--', ...
    [equivalentBW equivalentBW],[minHfMagnitude maxHfMagnitude],'--', ...
    'Color', s3.color, 'LineWidth', 2.0, 'Tag', 'AK_STYLED');
plot([-equivalentBW equivalentBW],[maxHfMagnitude maxHfMagnitude],'--', ...
    'Color', s3.color, 'LineWidth', 2.0, 'Tag', 'AK_STYLED');
grid on;
axis([-Fs/2 Fs/2 minHfMagnitude maxHfMagnitude+1])
title(['ENBW = ' num2str(equivalentBW) ' Hz'])
legend('Actual filter','Equivalent')
writeEPS('digi_comm_enbw');
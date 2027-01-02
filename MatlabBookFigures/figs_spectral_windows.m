%% Gráficos ilustrando vazamento espectral
% Assume que pwd é algo como 
% C:\ak_bootor\dsp-telecom-book-code\MatlabOctaveFunctions
function figs_spectral_windows()
%% Figura do livro [leakage_example]: Vazamento espectral quando um cosseno $x[n]=3 \cos(\dw_c n)$, com
%  $\dw_c=1$ rad, é janelado com uma janela retangular $w[n]$ de duração $N=14$ amostras.
outputFolder = '../../latex/ak_dspbook/Figures/';
W0 = 1; % frequência angular do sinal em rad
A = 3; % amplitude do sinal em V
N = 14; % duração da janela em amostras
M = 10000; % amostras para representar sinal de duração infinita
subplot(311)
w=[-W0 W0]; Xw=0.5*pi*[A A]; 
h=ak_impulseplot(Xw,w,[]);
xlabel(''), ylabel('X(e^{j\Omega})')
axis([-pi pi 0 A*N/2+2])
%ak_makedatatip(h,[-W0, Xw(1)])
whereToPlace='northwest'; ak_makedatatip(h,[W0, Xw(2)], whereToPlace)
subplot(312)
% discretizar o eixo de frequência em um grande número M de pontos
Omega = linspace(-pi, pi, M); 
%adicionar valores de frequência de interesse para facilitar os gráficos
Omega = sort([Omega -W0 W0 0]);
W_div_2 = Omega/2; %acelera as coisas calculando apenas uma vez
rect_window_dtft=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
rect_window_dtft(isnan(rect_window_dtft))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
h=plot(Omega, abs(rect_window_dtft));
xlabel(''), ylabel('|W(e^{j\Omega})|')
axis([-pi pi 0 A*N/2+2])
whereToPlace='northwest'; ak_makedatatip(h,[0, N], whereToPlace)
subplot(313)
W_div_2 = (Omega+W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel1=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel1(isnan(dtft_parcel1))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
W_div_2 = (Omega-W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel2=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel2(isnan(dtft_parcel2))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
Xw = (A/2)*(dtft_parcel1 + dtft_parcel2);
h=plot(Omega, abs(Xw));
axis([-pi pi 0 A*N/2+2])
W0_index = find(Omega==-W0);
whereToPlace='southeast'; ak_makedatatip(h,[-W0, Xw(W0_index)], whereToPlace)
xlabel('\Omega (rad)'), ylabel('|X_w(e^{j\Omega})|')
writeEPS('leakage_example','none',outputFolder)

%% Figura do livro [leakage_example2]: Vazamento espectral quando o cosseno $x[n]=3 \cos(n)$ da Fig.
%  leakage_example agora é janelado com uma janela retangular $w[n]$ de duração $N=50$ amostras.
N = 50; % duração da janela em amostras
M = 10000; % amostras para representar sinal de duração infinita
subplot(311)
w=[-W0 W0]; Xw=0.5*pi*[A A]; 
h=ak_impulseplot(Xw,w,[]);
xlabel(''), ylabel('X(e^{j\Omega})')
axis([-pi pi 0 A*N/2+2])
%ak_makedatatip(h,[-W0, Xw(1)])
whereToPlace='northwest'; ak_makedatatip(h,[W0, Xw(2)], whereToPlace)
subplot(312)
% discretizar o eixo de frequência em um grande número M de pontos
Omega = linspace(-pi, pi, M); 
%adicionar valores de frequência de interesse para facilitar os gráficos
Omega = sort([Omega -W0 W0 0]);
W_div_2 = Omega/2; %acelera as coisas calculando apenas uma vez
rect_window_dtft=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
rect_window_dtft(isnan(rect_window_dtft))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
h=plot(Omega, abs(rect_window_dtft));
xlabel(''), ylabel('|W(e^{j\Omega})|')
axis([-pi pi 0 A*N/2+2])
whereToPlace='northwest'; ak_makedatatip(h,[0, N], whereToPlace)
subplot(313)
W_div_2 = (Omega+W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel1=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel1(isnan(dtft_parcel1))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
W_div_2 = (Omega-W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel2=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel2(isnan(dtft_parcel2))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
Xw = (A/2)*(dtft_parcel1 + dtft_parcel2);
h=plot(Omega, abs(Xw));
axis([-pi pi 0 A*N/2+2])
W0_index = find(Omega==-W0);
whereToPlace='southeast'; ak_makedatatip(h,[-W0, Xw(W0_index)], whereToPlace)
xlabel('\Omega (rad)'), ylabel('|X_w(e^{j\Omega})|')
writeEPS('leakage_example2','none',outputFolder)

%% Figura do livro [leakage_example3]: Vazamento espectral quando o cosseno $x[n]=3 \cos(n)$ da Fig.
%  leakage_example agora é janelado com uma janela retangular $w[n]$ de duração $N=1000$ amostras.
N = 1000; % duração da janela em amostras
M = 10000; % amostras para representar sinal de duração infinita
subplot(311)
w=[-W0 W0]; Xw=0.5*pi*[A A]; 
h=ak_impulseplot(Xw,w,[]);
xlabel(''), ylabel('X(e^{j\Omega})')
axis([-pi pi 0 A*N/2+2])
%ak_makedatatip(h,[-W0, Xw(1)])
whereToPlace='northwest'; ak_makedatatip(h,[W0, Xw(2)], whereToPlace)
subplot(312)
% discretizar o eixo de frequência em um grande número M de pontos
Omega = linspace(-pi, pi, M); 
%adicionar valores de frequência de interesse para facilitar os gráficos
Omega = sort([Omega -W0 W0 0]);
W_div_2 = Omega/2; %acelera as coisas calculando apenas uma vez
rect_window_dtft=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
rect_window_dtft(isnan(rect_window_dtft))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
h=plot(Omega, abs(rect_window_dtft));
xlabel(''), ylabel('|W(e^{j\Omega})|')
axis([-pi pi 0 A*N/2+2])
whereToPlace='northwest'; ak_makedatatip(h,[0, N], whereToPlace)
subplot(313)
W_div_2 = (Omega+W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel1=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel1(isnan(dtft_parcel1))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
W_div_2 = (Omega-W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel2=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel2(isnan(dtft_parcel2))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
Xw = (A/2)*(dtft_parcel1 + dtft_parcel2);
h=plot(Omega, abs(Xw));
axis([-pi pi 0 A*N/2+2])
W0_index = find(Omega==-W0);
whereToPlace='southeast'; ak_makedatatip(h,[-W0, Xw(W0_index)], whereToPlace)
xlabel('\Omega (rad)'), ylabel('|X_w(e^{j\Omega})|')
writeEPS('leakage_example3','none',outputFolder)

%% Gráficos ilustrando o efeito combinado de vazamento espectral e cerca de estacas (picket-fence)
outputFolder = '../../latex/ak_dspbook/Figures/';
%% Figura do livro [leak_picket_ex1]: Comparação entre DTFT e DFT/FFT para centrado em bin
%  $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=2$ e $\nfft=8$ usando uma janela retangular.
clf
snip_frequency_fftCosineExample(8,2)
writeEPS('leak_picket_ex1','none',outputFolder)

%% Figura do livro [leak_picket_ex2]: Versão da Fig. leak_picket_ex1 para um (pior caso) não centrado em bin-
%  centralizado $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=2.5$ e $\nfft=8$ usando uma
%  janela retangular.
clf
snip_frequency_fftCosineExample(8,2.5)
writeEPS('leak_picket_ex2','none',outputFolder)

%% Figura do livro [leak_picket_ex3]: Comparação entre DTFT e DFT/FFT para um sinal constante
%  $x[n]=6\cos((\alpha 2 \pi /N) n) = A$, com $\alpha=0$ (centrado em DC) e $N=8$, usando uma
%  janela retangular.
clf
snip_frequency_fftCosineExample(8,0)
writeEPS('leak_picket_ex3','none',outputFolder)

clf
snip_frequency_fftCosineExample(32, 8.3)
writeEPS('leak_picket_ex4','none',outputFolder)

%% Figura do livro [leak_picket_ex5]: Os gráficos superiores são obtidos a partir do periódico, mas não centrado em bin
%  $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=2.5$ e sua DTFT e FFT com uma retangular
%  janela e $N=\nfft=10$. Os gráficos inferiores correspondem ao $x[n]$ não periódico com $\alpha=\pi$.
clf
subplot(221)
N=10;
n=0:N-1;
alpha=2.5;
xwn=6*cos(alpha*2*pi/N*n);
stem(n,xwn)
ylabel('x_w[n]')
subplot(222)
snip_frequency_fftCosineExample(N, alpha)
xlabel('')
subplot(223)
alpha=pi;
xwn=6*cos(alpha*2*pi/N*n);
stem(n,xwn)
xlabel('n'), ylabel('x_w[n]')
subplot(224)
snip_frequency_fftCosineExample(N, alpha)
writeEPS('leak_picket_ex5','none',outputFolder)

%% Figura do livro [leak_picket_ex6]: Comparação entre DTFT e DFT para $x[n]=6\cos((\alpha 2 \pi /N) n)$
%  com $\alpha=50$ (esquerda) e $\alpha=30.5$ (direita), com $N=256$ usando uma janela retangular.
clf
subplot(121)
N=256;
alpha=50;
snip_frequency_fftCosineExample(N, alpha)
alpha=30.5;
subplot(122)
snip_frequency_fftCosineExample(N, alpha)
ylabel('')
writeEPS('leak_picket_ex6','none',outputFolder)

%% Janelas
%% Figura do livro [windowsTimeDomain]: Janelas selecionadas $w[n]$ de duração $N=32$ amostras no domínio do tempo
%  domínio.
clf
numW = 5; %número de janelas
N=32;
allWin = zeros(N,numW);
allWin(:,1)=rectwin(N);
allWin(:,2)=hamming(N);
allWin(:,3)=hanning(N);
allWin(:,4)=kaiser(N,7.85);
allWin(:,5)=flattopwin(N);

Npad=1024-N;
bin=(2*pi)/(N+Npad);
w=-pi:bin:pi-bin;
n=0:N-1;

h = plot(n,allWin);
ak_styleCurves(h);
legend('Rectangular','Hamming','Hann','Kaiser','Flat top');
grid
xlabel('Time (n)');
ylabel('Window w[n]');
axis([0,N-1,-0.2,1.2])
writeEPS('windowsTimeDomain')

% Análise de Frequência
%% Figura do livro [windowsFreqDomain]: As DTFTs $W(e^{j \dw})$ das janelas na Fig.
%  windowsTimeDomain.
close all
allSpectra = fft(allWin,N+Npad); %não normalizado
allSpectraNormalized = zeros(size(allSpectra)); %normalizado pelo valor DC
%Não posso usar fftshift para a matriz inteira porque ele realiza o deslocamento em ambas as dimensões!
for ii=1:numW
    allSpectraNormalized(:,ii) = allSpectra(:,ii) / allSpectra(1,ii); %fazer DC = 1
    allSpectra(:,ii) = fftshift(allSpectra(:,ii)); %fazer fftshift
    allSpectraNormalized(:,ii) = fftshift(allSpectraNormalized(:,ii)); %fazer fftshift
end

%ak_plotSeveralCurves(w,fftshift(20*log10(abs(allSpectra))));
h = plot(w,20*log10(abs(allSpectra)));
ak_styleCurves(h); grid on;
legend('Rectangular','Hamming','Hann','Kaiser','Flat top');
xlabel('\Omega (radians)');
axis([-pi,pi,-100,40])
ylabel('|W(e^{j \Omega})| (dB)');
writeEPS('windowsFreqDomain')

%% Figura do livro [windowsFreqDomainNormalized]: A DTFT das janelas na Fig. windowsTimeDomain com
%  seus valores normalizados de modo que $|W(e^{j \dw})|=1$ para $\dw=0$ rad.
h = plot(w,(20*log10(abs(allSpectraNormalized))));
ak_styleCurves(h); grid on;
xlabel('\Omega (radians)');
%plot(w,fftshift(20*log10(abs(allSpectraNormalized(:,1)))),'-x');
legend('Rectangular','Hamming','Hann','Kaiser','Flat top');
axis([0,pi,-110,10])
ylabel('|W(e^{j \Omega})| (dB)');
writeEPS('windowsFreqDomainNormalized')

% Comparação do decaimento dos lóbulos laterais
%a figura não está muito boa, então vou removê-la
if 0
    N=512;
    allWin = zeros(N,numW);
    allWin(:,1)=rectwin(N);
    allWin(:,2)=hamming(N);
    allWin(:,3)=hanning(N);
    allWin(:,4)=kaiser(N,7.85);
    allWin(:,5)=flattopwin(N);

    Npad=4096-N;
    bin=(2*pi)/(N+Npad);
    w=-pi:bin:pi-bin';

    allSpectra = fft(allWin,N+Npad); %irá normalizar
    for ii=1:numW
        allSpectra(:,ii) = allSpectra(:,ii) / allSpectra(1,ii); %fazer DC = 1
        allSpectra(:,ii) = fftshift(allSpectra(:,ii)); %fazer fftshift
    end

    clf
    plot(w,20*log10(abs(allSpectra)),'x');
    axis([0.3 pi -150 -40]);
    ylabel('Normalized dB Magnitude');
    xlabel('Frequency (radians)');
    title('Comparison of side-lobe fall-off of windows');
    legend('Rectangular','Hamming','Hann','Kaiser','Flat top');
end

%Avaliando os espectros de senoides fraca e forte
N=256;%número de amostras disponíveis de x1 e x2
bin=(2*pi)/N; %Espaçamento da DFT em rad
w=-pi:bin:pi-bin'; %abscissa para gráficos
n=0:N-1; %abscissa
kweak=32; %Bin da FFT onde o cosseno fraco está localizado
kstrong1=38; %Bin da FFT para o cosseno forte em x1
weakSigal = 1*cos((2*pi*kweak/N)*n+pi/3); %parcela comum
x1=100*cos((2*pi*kstrong1/N)*n+pi/4) + weakSigal;
kstrong2=37.5; %localização para cosseno forte em x2
x2=100*cos((2*pi*kstrong2/N)*n+pi/4) + weakSigal;

subplot(421)
x=x1.*rectwin(N)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Rectangular') % Window - Stronger cosine is bin centered');
%xlabel('Frequency (radians)');
%ylabel(yl)
ylabel('Rectangular')
title('Bin-centered')
axis([-pi pi -80 0]);
set(gca,'Xtick',[])
%pause

subplot(422)
x=x2.*rectwin(N)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Rectangular Window - Stronger cosine is not bin centered');
%xlabel('Frequency (radians)');
%ylabel(yl)
title('Not bin-centered')
axis([-pi pi -80 0]);
set(gca,'Xtick',[])
%pause

subplot(423)
x=x1.*hanning(N)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Hann Window - Stronger cosine is bin centered');
%xlabel('Frequency (radians)');
ylabel('Hann')
axis([-pi pi -80 0]);
set(gca,'Xtick',[])
%pause

subplot(424)
x=x2.*hanning(N)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Hann Window - Stronger cosine is not bin centered');
%xlabel('Frequency (radians)');
%ylabel(yl)
axis([-pi pi -80 0]);
set(gca,'Xtick',[])
%pause

subplot(425)
x=x1.*hamming(N)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Hamming Window - Stronger cosine is bin centered');
%xlabel('Frequency (radians)');
ylabel('Hamming')
axis([-pi pi -80 0]);
set(gca,'Xtick',[])
%pause

subplot(426)
x=x2.*hamming(N)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Hamming Window - Stronger cosine is not bin centered');
%xlabel('Frequency (radians)');
%ylabel(yl)
axis([-pi pi -80 0]);
set(gca,'Xtick',[])
%pause

subplot(427)
x=x1.*kaiser(N,7.85)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Kaiser Window - Stronger cosine is bin centered');
xlabel('\Omega (rad)');
ylabel('Kaiser')
axis([-pi pi -80 0]);
%pause

%% Figura do livro [windowsHarmonicAnalysis]: Comparação de espectros obtidos com quatro janelas no caso
%  ambas as senoides estão centralizadas nos bins (gráficos à esquerda) e não centralizadas (gráficos à direita).
subplot(428)
x=x2.*kaiser(N,7.85)';
factor=max(abs(fft(x)));
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
%title('Kaiser Window - Stronger cosine is not bin centered');
xlabel('\Omega (rad)');
%ylabel(yl)
axis([-pi pi -80 0]);
%pause
writeEPS('windowsHarmonicAnalysis','font12Only')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Comparações adicionais para o caso não centrado no bin
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Figura do livro [windowsRectangularNotCentered]: Espectros individuais das duas senoides
%  sobrepostos, obtidos usando a janela retangular.
clf
x2a=100*cos((2*pi*kstrong2/N)*n+pi/4);
x2b=1*cos((2*pi*kweak/N)*n+pi/3);
factor=max([max(abs(fft(x2a))) max(abs(fft(x2b)))]);
h = plot(w,fftshift(20*log10(abs(fft(x2a)/factor))), ...
    w,fftshift(20*log10(abs(fft(x2b)/factor))));
ak_styleCurves(h, 'Markers', 'off'); grid on;
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
title('Rectangular Window');
legend('stronger','weaker')
xlabel('Frequency (radians)');
ylabel('Normalized magnitude (dB)')
axis([-pi pi -80 0]);
writeEPS('windowsRectangularNotCentered')

%% Figura do livro [windowsKaiserNotCentered]: Espectros individuais das duas senoides sobrepostos
%  obtido usando a janela de Kaiser.
clf
x2a=100*cos((2*pi*kstrong2/N)*n+pi/4);
x2b=1*cos((2*pi*kweak/N)*n+pi/3);
x2a=x2a.*kaiser(N,7.85)';
x2b=x2b.*kaiser(N,7.85)';
factor=max([max(abs(fft(x2a))) max(abs(fft(x2b)))]);
h = plot(w,fftshift(20*log10(abs(fft(x2a)/factor))), ...
    w,fftshift(20*log10(abs(fft(x2b)/factor))));
ak_styleCurves(h, 'Markers', 'off'); grid on;
%yl=sprintf('dB Magnitude (normalizing factor = %.2f dB)',20*log10(1/factor));
title('Kaiser Window');
legend('stronger','weaker')
xlabel('Frequency (radians)');
ylabel('Normalized magnitude (dB)')
axis([-pi pi -80 0]);
writeEPS('windowsKaiserNotCentered')

%% Bancos de filtros %%%%%%%%%%%%%%%
% DFT como um banco de filtros. Usando janela retangular
%% Figura do livro [dftFilterBankRectangular]: Banco de filtros DFT com janela retangular de $\nfft=8$
%  amostras. Os círculos marcam os centros dos bins da DFT. O filtro para $k=6$ (centrado em $\dw = -\pi/2$
%  rad) é enfatizado.
clf
w=linspace(-pi,pi,256);
N=8;
n=0:N-1;
hn=zeros(N,N);
hold on
for k=0:N-1
    hn(k+1,:)=rectwin(N)'.*exp((i*2*pi*k*n)/N);
end
filter_response=abs(fft(hn,256));
hBank = plot(w,fftshift(20*log10(filter_response/max(filter_response(:)))));
if strcmp(getenv('AK_BW_FIGURES'), '1')
    set(hBank, 'Color', [0.58 0.58 0.58], 'LineStyle', '--', 'LineWidth', 1.0, 'Tag', 'AK_STYLED');
else
    set(hBank, 'LineWidth', 1.0, 'Tag', 'AK_STYLED');
end
axis([-pi pi -40 0]);
title('DFT filter bank with rectangular window.');
xlabel('\Omega (rads)');
ylabel('Normalized dB Magnitude');
plot([-pi:2*pi/N:pi-2*pi/N],-40*[ones(1,N)],'ko','markersize',10,'MarkerFaceColor','w','Tag','AK_STYLED');
sHi = ak_plotStyle(1);
hHi = plot(w,fftshift(20*log10(filter_response(:,7)/max(filter_response(:)))), ...
    '-', 'Color', sHi.color, 'LineWidth', 2.6, 'Tag', 'AK_STYLED');
if isprop(hHi, 'MarkerIndices')
    set(hHi, 'Marker', 'o', 'MarkerSize', 6, 'MarkerFaceColor', 'w', ...
        'MarkerIndices', round(linspace(1, length(w), 14)));
end
grid on;
writeEPS('dftFilterBankRectangular','font12Only')

% DFT como um banco de filtros. Usando janela de Kaiser
%% Figura do livro [dftFilterBankKaiser]: Banco de filtros DFT com janela de Kaiser de $\nfft=8$ amostras. O
%  filtro para $k=2$ (centrado em $\dw = \pi/2$ rad) é enfatizado.
clf
w=linspace(-pi,pi,256);
N=8;
n=(0:N-1)';
hn=zeros(N,N);
filter_response=zeros(256,N);
hold on
for k=0:N-1
    hn(:,k+1)=kaiser(N,7.85).*exp((i*2*pi*k*n)/N);
    filter_response(:,k+1)=fftshift(abs(fft(hn(:,k+1),256)));
    filter_response(:,k+1)=20*log10(filter_response(:,k+1)/max(filter_response(:)));
end
hBank = plot(w,filter_response);
if strcmp(getenv('AK_BW_FIGURES'), '1')
    set(hBank, 'Color', [0.58 0.58 0.58], 'LineStyle', '--', 'LineWidth', 1.0, 'Tag', 'AK_STYLED');
else
    set(hBank, 'LineWidth', 1.0, 'Tag', 'AK_STYLED');
end
axis([-pi pi -100 0]);
title('DFT filter bank with Kaiser window.');
xlabel('\Omega (rads)');
ylabel('Normalized dB Magnitude');
plot([-pi:2*pi/N:pi-2*pi/N],-100*[ones(1,N)],'ko','markersize',10,'MarkerFaceColor','w','Tag','AK_STYLED');
sHi = ak_plotStyle(1);
hHi = plot(w,filter_response(:,3), '-', 'Color', sHi.color, 'LineWidth', 2.6, 'Tag', 'AK_STYLED');
if isprop(hHi, 'MarkerIndices')
    set(hHi, 'Marker', 'o', 'MarkerSize', 6, 'MarkerFaceColor', 'w', ...
        'MarkerIndices', round(linspace(1, length(w), 14)));
end
grid on;
writeEPS('dftFilterBankKaiser','font12Only')

%% Figura do livro [scalloping_rect_centered]: Comparação entre DTFT e DFT/FFT de um sinal centrado em bin
%  $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=8$ e $\nfft=32$, usando uma retangular
%  janela.
window_choice = 1; %escolha uma entre 3 janelas possíveis
alpha=8; %especifica a frequência do cosseno
plot_fft_with_impulses(window_choice, alpha)
writeEPS('scalloping_rect_centered','font12Only')

%% Figura do livro [scalloping_flattop_centered]: Comparação entre DTFT e DFT/FFT de um sinal centrado em bin
%  sinal $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=8$ e $\nfft=32$, usando uma flat-top
%  janela.
window_choice = 3; %escolha uma entre 3 janelas possíveis
alpha=8; %especifica a frequência do cosseno
plot_fft_with_impulses(window_choice, alpha)
writeEPS('scalloping_flattop_centered','font12Only')

%% Figura do livro [scalloping_rect_noncentered]: Comparação entre DTFT e DFT/FFT de um não centrado em bin
%  sinal $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=8.5$ e $\nfft=32$, usando uma
%  janela retangular.
window_choice = 1; %escolha uma entre 3 janelas possíveis
alpha=8.5; %especifica a frequência do cosseno
plot_fft_with_impulses(window_choice, alpha)
writeEPS('scalloping_rect_noncentered','font12Only')

%% Figura do livro [scalloping_hann_noncentered]: Comparação entre DTFT e DFT/FFT de um não centrado em bin
%  sinal $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=8.5$ e $\nfft=32$, usando uma Hann
%  janela.
window_choice = 2; %escolha uma entre 3 janelas possíveis
alpha=8.5; %especifica a frequência do cosseno
plot_fft_with_impulses(window_choice, alpha)
writeEPS('scalloping_hann_noncentered','font12Only')

%% Figura do livro [scalloping_flattop_noncentered]: Comparação entre DTFT e DFT/FFT de um não-bin-
%  sinal centralizado $x[n]=6\cos((\alpha 2 \pi /\nfft) n)$, com $\alpha=8.5$ e $\nfft=32$, usando uma
%  janela flat-top.
window_choice = 3; %escolha uma entre 3 janelas possíveis
alpha=8.5; %especifica a frequência do cosseno
plot_fft_with_impulses(window_choice, alpha)
writeEPS('scalloping_flattop_noncentered','font12Only')


%% Função para plotar. O mesmo que o script snip_frequency_scalloping.m
function plot_fft_with_impulses(window_choice, alpha)
clf, N=32; A=6; %limpar figura, comprimento da FFT, amplitude do cosseno
Wc=(alpha*2*pi)/N; %frequência do cosseno em radianos
n=0:N-1; x=A*cos(Wc*n); %gerar N amostras do cosseno
switch (window_choice)
  case 1
    this_window = rectwin(N);
  case 2
    this_window = hanning(N);
  case 3
  this_window = flattopwin(N);
end
amplitude_scaling = sum(this_window); %fator para mitigar a perda por escalonamento (scalloping loss)
xw = x.* transpose(this_window); %multiplicar no domínio do tempo
Xw_scaled_fft = fft(xw)/amplitude_scaling; %FFT de N pontos e aplica escala
max_fft_amplitude = max(abs(Xw_scaled_fft));
disp(['Max(abs(scaled FFT))=' num2str(max_fft_amplitude )])
scalloping_loss=(A/2)-max_fft_amplitude;
disp(['Scalloping loss = ' num2str(scalloping_loss)])
disp(['Correct amplitude (Volts) = ' num2str(A)])
disp(['Estimated amplitude (Volts) = ' num2str(2*max_fft_amplitude)])
amplitude_error = A - 2*max_fft_amplitude;
disp(['Amplitude error (Volts) = ' num2str(amplitude_error)])
disp(['Amplitude error (%) = ' num2str(100*amplitude_error/A)])
ak_impulseplot([A/2, A/2],[Wc,2*pi-Wc]/pi,[]); %plotar impulsos de cosseno
s2 = ak_plotStyle(2);
hold on, hStem = stem([0:N-1]*(2*pi/N)/pi,abs(Xw_scaled_fft),'o', ...
    'Color',s2.color,'MarkerFaceColor','w','LineWidth',1.4,'Tag','AK_STYLED');
xlabel('Angular frequency \Omega (rad) normalized by \pi')
ylabel('Spectrum magnitude'), grid
legend('DTFT (impulse area divided by \pi)', 'FFT magnitude')

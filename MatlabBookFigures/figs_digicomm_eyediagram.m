function figs_digicomm_eyediagram
    
%Geração de um diagrama de olho.
clear all, close all
rand('twister', 5489); %permitir replicar resultados
randn('seed', 100); %permitir replicar resultados
%Sequência 4-PAM, alfabeto {-3 1 1 3}, 100 símbolos
N = 100; %número de símbolos 
a = [-3 -1 1 3]; % Alfabeto de símbolos
ind = floor(4*rand(N,1));  %Inteiros entre 0 e 3
ind = ind+1; % Agora, o vetor inclui inteiros aleatórios entre 1 e 4
pam = a(ind); % Gerar sequência de símbolos 4-PAM
Fs = 24000; % Frequência de amostragem (Hz)
Tsym = 1/8000; % Intervalo de tempo de símbolo (seg)
L = Fs*Tsym; % Fator de sobreamostragem
t = -5*Tsym:1/Fs:5*Tsym; % Intervalos de amostragem

%Caso 1: pulso
p = ones(1,L);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams); % Filtragem de formatação de pulso
%Gráficos:
subplot(411);
P=30;
stem(0:P-1,pam(1:P)); % Plota o fluxo de símbolos
title('PAM symbols'); 
subplot(412)
stem(0:3*P-1,pams(1:3*P)); title('PAM with zeros'); axis tight
subplot(413)
stem([p zeros(1,10)]); ylabel('Amplitude'); %plot(t,p);hold;xlabel('Tsymime [s]');
title('Square pulse');
subplot(414)
stem(0:3*P-1,xn(1:3*P)); title('filtered PAM'); axis tight
writeEPS('pulseForEyeDiagram','font12Only');
%Plotagem do diagrama de olho
firstSample = 2; %firstSample = (length(p) + 1)/2;
increment = 2 * L;
clf
ak_plotEyeDiagram(firstSample,increment,xn)
writeEPS('eyeDiagramPulse','font12Only');

%Caso 2: cosseno levantado r=1
r = 1; % Fator de roll-off
p=getRaisedCosine(r,Fs,Tsym,N,t);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams); % Filtragem de formatação de pulso
%Gráficos:
subplot(411);
P=30;
stem(0:P-1,pam(1:P)); % Plota o fluxo de símbolos
title('PAM symbols'); 
subplot(412)
stem(0:3*P-1,pams(1:3*P)); title('PAM with zeros'); axis tight
subplot(413)
stem(p); ylabel('Amplitude'); %plot(t,p);hold;xlabel('Tsymime [s]');
title('Raised cosine pulse r=1');
subplot(414)
stem(0:3*P-1,xn(1:3*P)); title('filtered PAM'); axis tight
writeEPS('rcosineForEyeDiagramr1','font12Only');
%Plotagem do diagrama de olho
firstSample = 5*L+2; %firstSample = (length(p) + 1)/2;
increment = 2 * L;
clf
ak_plotEyeDiagram(firstSample,increment,xn)
writeEPS('eyeDiagramRcosiner1','font12Only');

%Caso 3: cosseno levantado r=0
r = 0; % Fator de roll-off
p=getRaisedCosine(r,Fs,Tsym,N,t);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams); % Filtragem de formatação de pulso
%Gráficos:
subplot(411);
P=30;
stem(0:P-1,pam(1:P)); % Plota o fluxo de símbolos
title('PAM symbols'); 
subplot(412)
stem(0:3*P-1,pams(1:3*P)); title('PAM with zeros'); axis tight
subplot(413)
stem(p); ylabel('Amplitude'); %plot(t,p);hold;xlabel('Tsymime [s]');
title('Raised cosine pulse r=0');
subplot(414)
stem(0:3*P-1,xn(1:3*P)); title('filtered PAM'); axis tight
writeEPS('rcosineForEyeDiagramr0','font12Only');
%Plotagem do diagrama de olho
firstSample = 5*L+2; %firstSample = (length(p) + 1)/2;
increment = 2 * L;
clf
ak_plotEyeDiagram(firstSample,increment,xn)
writeEPS('eyeDiagramRcosiner0','font12Only');

%comunicação binária com AWGN
N=1000;
a = [-1 1]; % Alfabeto de símbolos
ind = floor(2*rand(N,1));  %Inteiros entre 0 e 1
ind = ind+1; % Agora, o vetor inclui inteiros aleatórios 1 ou 2
pam = a(ind); % Gerar sequência de símbolos 4-PAM
Fs = 24000; % Frequência de amostragem (Hz)
Tsym = 1/8000; % Intervalo de tempo de símbolo (seg)
L = Fs*Tsym; % Fator de sobreamostragem
t = -5*Tsym:1/Fs:5*Tsym; % Intervalos de amostragem
firstSample = 5*L+2; %firstSample = (length(p) + 1)/2;
increment = 2 * L;
myaxis=[0 5 -2 2];
clf
%a) r=0 e sem AWGN
r = 0; % Fator de roll-off
p = ak_rcosine(1,L,'fir/normal',r,5);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams); % Filtragem de formatação de pulso
subplot(221);
ak_plotEyeDiagram(firstSample,increment,xn)
axis(myaxis);
title('r=0 and noise-free');
%b) r=1 e sem AWGN
r = 1; % Fator de roll-off
p = ak_rcosine(1,L,'fir/normal',r,5);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams); % Filtragem de formatação de pulso
subplot(223);
ak_plotEyeDiagram(firstSample,increment,xn)
axis(myaxis)
title('r=1 and noise-free');
%Definir a SNR
SNRdB=15;
SNR=10^(0.1*SNRdB);
Ps=mean(xn.^2);
Pr=Ps/SNR;
noise = sqrt(Pr)*randn(size(xn));
EstimatedSNRdB = 10*log10(mean(xn.^2)/mean(noise.^2));
%c) r=0 e AWGN
r = 0; % Fator de roll-off
p = ak_rcosine(1,L,'fir/normal',r,5);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams) + noise; % Filtragem de formatação de pulso e AWGN
subplot(222);
ak_plotEyeDiagram(firstSample,increment,xn)
axis(myaxis);
title('r=0 and SNR=15 dB (AWGN)');
%d) r=1 e AWGN
r = 1; % Fator de roll-off
p = ak_rcosine(1,L,'fir/normal',r,5);
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; % Sequência de pulsos {a1 0 0 a2 0 0 a3 0 0 a4 0 ...}
xn = filter(p,1,pams) + noise; % Filtragem de formatação de pulso e AWGN
subplot(224);
ak_plotEyeDiagram(firstSample,increment,xn)
axis(myaxis)
title('r=1 and SNR=15 dB (AWGN)');
writeEPS('eyeDiagramAWGN','font12Only');
end

function p=getRaisedCosine(r,Fs,Tsym,N,t)
    %N = length(pam); % Number of symbols
    t = t+0.00000001; % Caso contrário, o denominador seria zero em t=0
    % Filtro FIR cosseno levantado:
    p = (sin(pi*t/Tsym)./(pi*t/Tsym)) .* ...
        (cos(r*pi*t/Tsym)./(1-(2*r*t/Tsym).^2)); 
end
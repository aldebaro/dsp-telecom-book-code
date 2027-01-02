P=30; %período da senoide (em amostras)
N=1e3*P; %número de amostras desta realização (forçar múltiplo de P)
Wc=2*pi/P; Phc=pi/5; %frequência e fase da portadora, ambas em radianos
n=0:N-1; carrier=transpose(cos(Wc*n+Phc)); %o mesmo para todas as realizações
x=randn(N,1).*carrier; %WGN modulado por portadora senoidal
L = length(x);      % comprimento do sinal
Nw = 128;           % comprimento da janela
Nv = fix(2/3*Nw);   % sobreposição de blocos
nfft = 2*Nw;        % Comprimento da FFT
da = 1/L;           % resolução em frequência cíclica (freq normalizada)
cycleIndex = round(2*Wc/(2*pi*da)); %encontrar o ciclo correto
a1 = cycleIndex-20; % primeiro bin de freq. cíclica a varrer (ciclo a1*da)
a2 = cycleIndex+20; % último bin de freq. cíclica a varrer (ciclo a2*da)
S = zeros(nfft,a2-a1+1); %pré-aloca espaço em memória
for k = a1:a2; % Laço sobre todas as frequências cíclicas escolhidas
    spectralObject = cps_w(x,x,k/L,nfft,Nv,Nw,'sym'); %ciclo k/L
    S(:,k-a1+1) = spectralObject.S; %extrair S(alpha,f) do objeto
end
alphas = 2*pi*da*(a1:a2); %obter todos os ciclos em rad
sumMagOverFreq=sum(abs(S)); %para cada ciclo, soma todas as magnitudes
indMax=find(sumMagOverFreq == max(sumMagOverFreq),1);
WEstimated=alphas(indMax)/2; %frequência estimada a partir do ciclo do pico
periodEstimated=round(2*pi/WEstimated); %período em amostras
phaseEstimated=angle(sum(S(:,indMax)))/2; %fazer a média dos fasores, não dos ângulos
phaseOffset=wrapToPi(Phc) - wrapToPi(phaseEstimated); %força [-pi,pi]
disp(['Period:  Correct=' num2str(P) ', Estimated=' ...
    num2str(periodEstimated) ' (samples)'])
disp(['Cycle:  Correct=' num2str(Wc) ', Estimated=' ...
    num2str(WEstimated) '(rad). Error=' num2str(Wc-WEstimated)])
disp(['Phase:  Correct=' num2str(Phc) ', Estimated=' ...
    num2str(phaseEstimated) '(rad). Error=' num2str(phaseOffset)])
%% Plota gráficos
Wfrequencies = 2*pi*spectralObject.f; %f está em ciclos/amostra
Wfrequencies = fftshift(Wfrequencies); S = fftshift(S,1);
Wfrequencies(Wfrequencies>=pi) = Wfrequencies(Wfrequencies>=pi)-2*pi;
subplot(211), mesh(alphas,Wfrequencies,abs(S)); %plotar magnitude
xlabel('cycle \alpha'); ylabel('\Omega');zlabel('|S(\alpha,\Omega)|')
phaseOfPeakCycle=zeros(size(S));
phaseOfPeakCycle(:,indMax)=angle(S(:,indMax));
subplot(212), mesh(alphas,Wfrequencies,phaseOfPeakCycle); %plotar fase
xlabel('cycle \alpha'); ylabel('\Omega'); zlabel('Phase (rad)')

if 0 %caso queira investigar como a fase varia
    for i=1:length(alphas)
        phaseEstimated=mean(angle(S(:,i)))/2; %a fase é metade 
        phaseOffset=wrapToPi(Phc) - wrapToPi(phaseEstimated);
        phaseOfPeakCycle=zeros(size(S));
        phaseOfPeakCycle(:,i)=angle(S(:,indMax));
        mesh(alphas,Wfrequencies,phaseOfPeakCycle); %plotar fase
        xlabel('cycle \alpha'); ylabel('\Omega'); 
        zlabel('Phase (rad)')
        disp(['Phase:  Correct=' num2str(Phc) ', Estimated=' ...
            num2str(phaseEstimated) '(rad). Error=' ...
            num2str(phaseOffset)])
        pause
    end
end
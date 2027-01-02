%% Exemplo de FFT de senoide com frequência variável. Ilustra o vazamento.
close all, clear all
A=6; %amplitude do cosseno
N=8; %%Comprimento da FFT. Deve ser um número par
deltaW=2*pi/N; %Resolução da FFT em rad
fftFrequencyGrid=-pi:deltaW:pi-deltaW; %Frequências da FFT em rad
Nlarge=N*10; %use uma grade de frequências com um múltiplo de N
w=-pi:2*pi/Nlarge:pi; %grade de frequência: resolução melhor que a grade da FFT
%% Criar uma sinc apenas para plotagem, de -8*pi a 8*pi
wsinc=-8*pi:2*pi/Nlarge:8*pi-(2*pi/Nlarge); %frequência para gráficos de sinc
if 0 %a janela é centralizada, com valores não nulos de n=-M a M
    M=4; %o número total de amostras não nulas é 2*M+1
    mySinc = (A/2)*sin(((2*M+1)/2)*wsinc)./sin(wsinc/2);
else %a janela não é centralizada, com valores não nulos de n=0 a N-1
    mySinc = (A/2)*sin((N/2)*wsinc)./sin(wsinc/2) .* ...
        exp(-j*((N-1)/2)*wsinc); %precisa adicionar componente de fase linear
end
if 0 %habilite caso queira ver a sinc que será usada
    subplot(211); plot(wsinc/pi,abs(mySinc)), axis tight,
    title('Mag and phase of sinc');
    subplot(212); plot(wsinc/pi,angle(mySinc)), axis tight, pause
end
%% Mostrar o resultado para um cosseno com frequência wc
for k=1:length(w)  %laço sobre todas as frequências na grade escolhida
    clf, hold on; %limpar a figura e manter os gráficos
    wc=w(k); %escolhe a frequência do cosseno
    %mostrar as duas funções sinc após a convolução com os 2 impulsos do cosseno
    %Usa um truque e apenas desloca a abscissa
    plot((wsinc-wc)/pi,abs(mySinc),'b') %sinc à direita
    plot((wsinc+wc)/pi,abs(mySinc),'y') %sinc à esquerda
    if wc==-pi || wc==pi || wc==0 %nestes casos a FFT mostra apenas um tom
        stem(wc/pi,A*N,'b'); %um tom com amplitude A*N
        stem(wc/pi,A*N,'y'); %repetir apenas para manter a legenda correta
        plot([-1,1],[1 1]*A*N,'--k');
    else %há os tons de frequência positiva e negativa
        stem(-wc/pi,A*N/2,'b'); stem(wc/pi,A*N/2,'y'); %amplitudes=A*N/2
        plot([-1,1],[1 1]*A*N/2,'--k');
    end
    %Agora, plote o somatório das duas sincs (obtenha seu efeito combinado)
    w2=-pi:2*pi/512:pi; %queremos apenas no intervalo de -pi a pi rad
    wr=w2-wc; wl=w2+wc; %frequências à esquerda e à direita
    sumSincs = (A/2)*sin((N/2)*wr)./sin(wr/2).*exp(-j*((N-1)/2)*wr) + ...
        (A/2)*sin((N/2)*wl)./sin(wl/2).*exp(-j*((N-1)/2)*wl); %somatório
    plot(w2/pi,abs(sumSincs),'g-') %plotar apenas a magnitude
    x=A*cos(wc*(0:N-1)); %gerar o cosseno
    stem(fftFrequencyGrid/pi,fftshift(abs(fft(x))),'rx'); %mostrar resultado da FFT
    title(['Cosine frequency \Omega_c = ' num2str(wc) ' rad.' ...
        ' FFT is sampling the DTFT (sum of sincs)']);
    axis([-1 1 A*N*[-0 1]]) %recortar o gráfico
    xlabel('Normalized frequency \Omega / \pi');
    ylabel('FFT  X[k] and DTFT   {X(e^{j\Omega})} magnitudes');    
    legend('sinc 1','sinc 2','tone 1','tone 2','reference','DTFT','FFT');
    pause
end
function figs_systems_system_identification()
clear all
rand('seed',0); randn('seed',52); %52 foi encontrado após tentativa e erro, não estrague
%% Opção com preâmbulo de 63 amostras de treinamento e SNR=20 dB
inputLengthLog2=6;
inputSequenceChoice=3;
SNRdB = 20;
plot_3_estimates(inputLengthLog2,inputSequenceChoice,SNRdB);
writeEPS('ls_channel_estimation','font12Only');

%% Opção com preâmbulo de 1023 amostras de treinamento e SNR=20 dB
% inputLengthLog2=10;
% inputSequenceChoice=3;
% SNRdB = 20;
% plot_3_estimates(inputLengthLog2,inputSequenceChoice,SNRdB);
% writeEPS('ls_channel_estimation_better','font12Only');

%% Opção com preâmbulo de 63 amostras de treinamento e SNR=Inf dB
inputLengthLog2=6;
inputSequenceChoice=3;
SNRdB = Inf;
plot_3_estimates(inputLengthLog2,inputSequenceChoice,SNRdB);
writeEPS('ls_channel_estimation_snrinf','font12Only');

%% Opção com preâmbulo de 2047 amostras de treinamento e SNR=20 dB
inputLengthLog2=11;
inputSequenceChoice=3;
SNRdB = 20;
plot_3_estimates(inputLengthLog2,inputSequenceChoice,SNRdB);
writeEPS('ls_channel_estimation_longtrain','font12Only');

%% Correlação
inputLengthLog2=5;
x=mseq(2,inputLengthLog2); %sequência de "comprimento máximo"
X=convmtx(x,181); %criar matriz de convolução X
x=mseq(2,inputLengthLog2); %sequência de "comprimento máximo"
[R,lag]=xcorr(x);
subplot(121), stem(lag,R); xlabel('lag k'), ylabel('R_x(k)');
subplot(122), mesh(X'*X); colorbar, title('X^H X')
%Para tornar a figura mais larga:
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(3)=floor(x(3)*1.6); %ajustar o tamanho tornando-o mais "largo"
set(gcf, 'Position',x);
writeEPS('autocorrelationSignalAndMatrix','font12Only');

return %fim da função principal

%% Apenas plotar
function plot_3_estimates(inputLengthLog2,inputSequenceChoice,SNRdB)
[h,h_est,h_est2,h_est3]= ...
ex_systems_LS_channel_estimation(inputLengthLog2, inputSequenceChoice,SNRdB);
[H,w]=freqz(h); [Hpinv,w]=freqz(h_est); [Hsimple,w]=freqz(h_est3);
[H2,w]=freqz(h_est2);
clf, line_fewer_markers(w,20*log10(abs(H)),9,'-bs');
line_fewer_markers(w,20*log10(abs(Hpinv)),9,'-xk');
line_fewer_markers(w,20*log10(abs(H2)),9,'-*g');
line_fewer_markers(w,20*log10(abs(Hsimple)),9,'-ro');
xlabel('\Omega (rad)'); ylabel('|H(e^{j \Omega})| (dB)');
inputLength=2^inputLengthLog2-1; %número de amostras de entrada
title(['SNR = ' num2str(SNRdB) ' dB and ' num2str(inputLength) ' training samples'])
legend('Channel',...
    'Using pinv (method 1)',...
    'Cross-correlation (method. 2)',...
    'Peak search + cross-correlation (met. 3)',...
'Location','SouthEast')
return
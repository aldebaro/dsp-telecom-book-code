%AK: O primeiro arquivo não tem FCCH e assumi que era um de 26 quadros
%multiquadro, e tentou fazer a correlação cruzada com a sequência de treinamento de
%rajada normal, mas não funcionou
clear * %limpa todas as variáveis, exceto breakpoints
close all
gsm_setGlobalVariables %definir algumas variáveis globais
ak_step1a %certifique-se de ter escolhido o primeiro arquivo aqui

[Interpolation,Decimation]=rat(SymbolRate/SampleRate);
t = resample(r,Interpolation,Decimation); %t está na taxa de símbolos

%Sequência de treinamento com 26 bits usada em bursts normais
%As 8 sequências de treinamento usadas em bursts normais:
TRAINING = [0 0 1 0 0 1 0 1 1 1 0 0 0 0 1 0 0 0 1 0 0 1 0 1 1 1];
T_SEQ = T_SEQ_gen(TRAINING);
%T_SEQ = T_SEQ(6:21); 

figure(2)
[Rxy,lags]=xcorr(t,T_SEQ);
plot(lags,Rxy)
function isNotSilence=endpointsDetector(x,L,S,silenceThresholddB)
% function isNotSilence=endpointsDetector(x,L,S,silenceThresholddB)
%Retorna um vetor com elementos 0 para silêncio e 1 para fala, e
%comprimento M=ceil((length(x)-L)/S). Entradas:
%x é o sinal real de entrada
%L é o comprimento da janela, ou seja, o número de amostras por janela (quadro)
%S é o deslocamento da janela (em amostras)
%silenceThresholddB é o limiar abaixo da potência máxima que
%indica silêncio.
M=ceil((length(x)-L)/S); %número de quadros descartando o último
power=zeros(M,1);
for i=1:M
    firstSample = 1+(i-1)*S;
    lastSample = firstSample + L - 1;
    xf=x(firstSample:lastSample); %extrair um quadro do alvo
    power(i)=mean(xf.^2);
end
powerdB=10*log10(power);
maxPower=max(powerdB);
threshold=maxPower-silenceThresholddB;
isNotSilence=powerdB>threshold;
if 1
    clf
    subplot(311),plot(x)
    subplot(312),plot(powerdB), hold on,
    plot(maxPower*ones(size(powerdB)),'r')
    plot(threshold*ones(size(powerdB)),'k')
    subplot(313), plot(isNotSilence,'-x');
end
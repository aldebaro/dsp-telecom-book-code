function x=ak_amDemodulator(rx,Fs,fcarrier)
% function x=ak_amDemodulator(rx,Fs,fcarrier)
%Esta função realiza demodulação AM no sinal multiplexado x com
%frequência de amostragem Fs (Hz) e assumindo que a frequência da portadora é
%fcarrier (Hz). A largura de banda (BW) é assumida como 3 kHz para o
%Sinal AM ("estação") a ser demultiplexado.
if Fs > 200e3
    warning('Sampling frequency may be too large for filtering')
end
Foff=3.0e3; %frequência de corte do filtro passa-baixas (BW=3 kHz)
Norder=100; %ordem do filtro
B=fir1(Norder,Foff/(Fs/2)); %projetar filtro FIR passa-baixas
w_digital=(2*pi*fcarrier)/Fs; %frequência digital da portadora (rad)
carrier = cos(w_digital*[0:length(rx)-1]); %gerar portadora
rbb = rx.*carrier(:); %rbb tem uma réplica do sinal em banda base
rbb = conv(B,rbb); %filtrar o sinal
numTransientSamples=floor(Norder/2); %número de amostras no transitório
mx = rbb(numTransientSamples:end); %remover o transitório
mx = abs(mx); %processar apenas a magnitude: detecção de envoltória
mx = mx-mean(mx); %subtrai a média
x=filter(B,1,mx); %filtrar o sinal novamente para melhorar o resultado
x = x(numTransientSamples:end); %remover o transitório
x = x(1:length(rx)); %força a saída a ter o mesmo tamanho da entrada rx

%% Figura do livro [butter_8_impulse_response]: Resposta ao impulso e atraso de grupo de filtro IIR obtido
%  com [B,A]=butter(8,0.3). A resposta ao impulso foi truncada para 50 amostras.
clf
x=[1:20,20:-1:1]; %sinal de entrada a ser filtrado, em Volts
[B,A]=butter(8,0.3); %Filtro IIR
h=impz(B,A,50); %truncar h[n] usando 50 amostras
%analisar filtro
plotHandler = stem(0:length(h)-1,h);
xlabel('n')
ylabel('h[n]')
%makedatatip(plotHandler,7) %não funciona com stem
writeEPS('butter_8_impulse_response')
%% Figura do livro [butter_8_group_delay]: Resposta ao impulso e atraso de grupo de filtro IIR obtido com
%  [B,A]=butter(8,0.3). The impulse response was truncated to 50 samples.
clf
grpdelay(B,A); %plota o atraso de grupo do filtro
axis tight
writeEPS('butter_8_group_delay')
%analisar entrada
%% Figura do livro [butter_8_input_signal]: Sinal de entrada $x[n]$ e sua FFT.
clf
stem(0:length(x)-1,x);
xlabel('n'), ylabel('x[n]')
axis([0 50 0 22])
writeEPS('butter_8_input_signal')
%% Figura do livro [butter_8_input_fft]: Sinal de entrada $x[n]$ e sua FFT.
clf
X=fft(x)/length(x); %FFT de x, a ser lida em Volts
stem(0:length(X)-1,abs(X))
xlabel('k'), ylabel('|X[k]|')
writeEPS('butter_8_input_fft')
%% Figura do livro [filtered_triangle]: Sinais de entrada $x[n]$ e saída $y[n]$ obtidos via convolução
%  com $h[n]$ truncado.
clf
%filtragem
y=conv(x,h);  %convolução y=x*h
h1 = stem(0:length(x)-1,x);
hold on
h2 = stem(0:length(y)-1,y);
ak_styleCurves([h1 h2]);
grid on;
xlabel('n')
legend('x[n]','y[n]')
axis tight
writeEPS('filtered_triangle','font12Only')
%% Figura do livro [filtered_triangle_with_filter]: Sinais de entrada $x[n]$ e saída $y[n]$ obtidos via
%  filtro.
clf
y=filter(B,A,x); %agora filtrar com filter
h1 = stem(0:length(x)-1,x);
hold on
h2 = stem(0:length(y)-1,y);
ak_styleCurves([h1 h2]);
grid on;
xlabel('n')
legend('x[n]','y[n]')
axis([0 50 0 22])
writeEPS('filtered_triangle_with_filter','font12Only')


%% Figura do livro [filtered_triangle_aligned]: Saída $y[n]$ alinhada com a entrada $x[n]$ e
%  erro correspondente $x[n]-y[n]$.
clf
clear all
x=[1:20,20:-1:1]; %sinal de entrada a ser filtrado, em Volts
[B,A]=butter(8,0.3); %Filtro IIR
h=impz(B,A,50); %truncar h[n] usando 50 amostras
y=conv(x,h);  %convolução y=x*h
y=transpose(y); %fazer x e y terem a mesma dimensão
meanGroupDelay=5 %"melhor" atraso estimado do filtro
y(1:meanGroupDelay)=[]; %compensar o atraso do filtro
y(length(x)+1:end)=[]; %eliminar a cauda da convolução
mse=mean( (x-y).^2 ) %calcular o erro quadrático médio
SNR=10*log10(mean(x.^2)/mse) %estimar a relação sinal-ruído
h1 = stem(0:length(x)-1,x); hold on
h2 = stem(0:length(y)-1,y);
h3 = stem(0:length(y)-1,x-y);
ak_styleCurves([h1 h2 h3]);
grid on;
legend('x[n]','y[n]','x[n]-y[n]')
xlabel('n')
axis([0 40 0 22])
writeEPS('filtered_triangle_aligned','font12Only')

if 0 %exemplo:
    [B,A]=butter(8,0.1); %Filtro IIR
    h=impz(B,A,50); %truncar h[n] usando 50 amostras
    y=conv(x,h);  %convolução y=x*h
    y=transpose(y); %fazer x e y terem a mesma dimensão
    meanGroupDelay=16 %"melhor" atraso estimado do filtro
    y(1:meanGroupDelay)=[]; %compensar o atraso do filtro
    y(length(x)+1:end)=[]; %eliminar a cauda da convolução
    mse=mean( (x-y).^2 ) %calcular o erro quadrático médio
    SNR=10*log10(mean(x.^2)/mse) %estimar a relação sinal-ruído
    stem(0:length(x)-1,x); hold on
    stem(0:length(y)-1,y,'r','Marker','x');
    stem(0:length(y)-1,x-y,'k','Marker','+');
    legend('x[n]','y[n]','x[n]-y[n]')
    xlabel('n')
    axis([0 40 0 22])
end

%% Figura do livro [filtered_triangle_without_memory]: Filtragem em blocos de $N=5$ amostras, mas sem
%  atualizando a memória do filtro.
clf
clear all
x=[1:20,20:-1:1]; %sinal de entrada a ser filtrado, em Volts
[B,A]=butter(8,0.3); %Filtro IIR
N=5; %comprimento do bloco
numBlocks=floor(length(x)/N); %número de blocos
Zi=filtic(B,A,0); %inicializar a memória do filtro com amostras zero
y=zeros(size(x)); %pré-alocar espaço para a saída
for i=0:numBlocks-1
    startSample = i*N + 1; %início do bloco atual 
    endSample = startSample+N -1; %fim do bloco atual
    xb=x(startSample:endSample); %extrair o bloco atual
    %[yb,Zi]=filter(B,A,xb,Zi); %filter and update filter's memory
    [yb,Zi]=filter(B,A,xb); %filtrar sem levar em conta a memória do filtro
    y(startSample:endSample)=yb; %atualizar o vetor y
end
h1 = stem(0:length(x)-1,x); hold on
h2 = stem(0:length(y)-1,y);
ak_styleCurves([h1 h2]);
grid on;
legend('x[n]','y[n]')
xlabel('n')
axis([0 40 0 22])
writeEPS('filtered_triangle_without_memory','font12Only')
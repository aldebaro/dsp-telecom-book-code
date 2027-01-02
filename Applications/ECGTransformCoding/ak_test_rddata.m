%script para ilustrar como usar a função ak_rddata
%o caminho atual precisa ter o seguinte subdiretório:
PATH='./ecg_data'; %diretório de interesse (onde os arquivos estão)
%FILENAME='08730_03'; %file name
%FILENAME='11442_01'; %file name
FILENAME='12531_04'; %nome do arquivo
SAMPLES2READ = inf; %número de amostras a ler. Use inf para todas
shouldPlot = 1; %se 0 não mostra o gráfico, mas se 1 mostra
%ler o sinal e armazenar a saída em M e TIME. TIME é o tempo
%instantes e M tem dois canais de ECG
[M, TIME] = ak_rddata(PATH, FILENAME, SAMPLES2READ, shouldPlot);
clf
plot(TIME,M(:,1))
hold on
plot(TIME,M(:,2),'r')
xlabel('Time (s)'); ylabel('Voltage (mV)');
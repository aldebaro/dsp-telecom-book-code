%execute este script a partir do seu diretório ou use a função run
%isto é necessário para encontrar os arquivos de dados de ECG sem fornecer um
%caminho absoluto.
%run altera o diretório atual para aquele no qual o script
%o arquivo reside, executa o script e retorna o diretório atual
%para o que era.
%% Figura do livro [ecg_signal]: Um segmento de um canal dos dados originais de ECG.
clf
PATH='./ecg_data'; %diretório de interesse (onde os arquivos estão)
FILENAME='12531_04'; %nome do arquivo
SAMPLES2READ = inf; %número de amostras a ler. Use inf para todas
shouldPlot = 0; %se 0 não mostra o gráfico, mas se 1 mostra
[M, TIME,sfreq,bitres,gain,zerovalue] = ak_rddata(PATH, FILENAME, SAMPLES2READ, shouldPlot);
N=1500;
plot(TIME(1:N),M(1:N,1))
xlabel('Time (s)'); ylabel('Voltage (mV)');
writeEPS('ecg_signal');
sfreq,bitres,gain,zerovalue
delta = (1/gain(1)) * (10^-3) %passo de quantização em Volts


%% Figura do livro [ecg_reconstructedsignal]: Sinais de ECG original e reconstruído com DCT de $N=32$
%  pontos e descartando 26 coeficientes (de alta frequência). Portanto, o erro é predominante em
%  regiões de alta frequência conforme indicado no gráfico.
clf
x=M(1:250,1);
N=32;
Ainverse=octave_dctmtx(N); %dctmtx gera matrizes para a transformada direta
A=inv(Ainverse); %Matriz DCT
%exemplo simples de codificação/decodificação
K=6; %K é o número de coeficientes que devem ser mantidos (os
%outros são descartados)
X=ak_1dBlockCoding(x,Ainverse,K); %codificação
x2=ak_1dBlockDecoding(X,A,K); %decodificação
%análise
x=x(1:length(x2));
error = x-x2; %calcular o erro
abscissa=(1:length(x2))/sfreq;
clf; %limpar figura anterior, se existir
h = plot(abscissa,x, abscissa,x2, abscissa,error); %mostrar gráficos
ak_styleCurves(h);
grid on;
legend('original','reconstructed','error');
xlabel('Time (s)'); ylabel('Voltage (mV)');
writeEPS('ecg_reconstructedsignal','font12Only');

%taxa-distorção
%% Figura do livro [ecg_ratedistortion]: Desempenho de cinco esquemas de codificação de ECG baseados em DCT. O número de
%  pontos é variado $N \in \{4,8,32,64,128\}$ e $K=1,2,\ldots,N-1$. Quanto maior $N$, melhor a
%  desempenho de codificação, mas maior o custo computacional.
clf
[h1,signalPower]=ak_testBlockCodingRateDistortionCurve(4);
hold on
h2=ak_testBlockCodingRateDistortionCurve(8);
h3=ak_testBlockCodingRateDistortionCurve(32);
h4=ak_testBlockCodingRateDistortionCurve(64);
h5=ak_testBlockCodingRateDistortionCurve(128);
ak_styleCurves([h1 h2 h3 h4 h5]);
grid on;
makedatatip(h5,[10]) %valor de exemplo
legend('N=4','8','32','64','128');

writeEPS('ecg_ratedistortion');

%estimar SNR de quantização
RSR = signalPower / ((delta^2)/12)
RSRdB = 10 * log10(RSR) 

close all
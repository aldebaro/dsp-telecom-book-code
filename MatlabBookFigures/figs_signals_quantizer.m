%% Quantização não uniforme de uma mistura de Gaussianas com o algoritmo de Lloyd
%% Figura do livro [gaussian_mixture_quantization]: Resultados para o quantizador projetado com a mistura
%  da Eq. mixture_of_gaussians como entrada.
clear all, clf
N=100000; %número de amostras aleatórias
weight1=0.8; %peso de 0 a 1
weight2=1-weight1; %peso de 0 a 1
mean1 = -4;
var1 = 0.5;
mean2 = 3;
var2 = 4;
b=3; %número de bits
N1=round(weight1*N);
N2=N-N1;
x1=mean1+sqrt(var1)*randn(1,N1); %Amostras gaussianas
x2=mean2+sqrt(var2)*randn(1,N2); %Amostras gaussianas
x=[x1, x2]; %concatenar, misturar as 2 Gaussianas
M=2^b;
numBins=100; %número de bins
[partition,codebook] = lloyds(x,M); %projetar o quantizador
[pdf_approximation,abcissa] = ak_normalize_histogram(x,numBins);
s1 = ak_plotStyle(1);
s2 = ak_plotStyle(2);
s3 = ak_plotStyle(3);
plot(abcissa, pdf_approximation, s1.args{:});
hold on
fxx = weight1*normpdf(linspace(abcissa(1),abcissa(end),numBins),mean1,sqrt(var1)) + ...
    (1-weight1)*normpdf(linspace(abcissa(1),abcissa(end),numBins),mean2,sqrt(var2));
plot(abcissa, fxx, s2.args{:});
for i=1:length(partition) %plotar cada fronteira de partição
    plot([partition(i), partition(i)],[0, 1],':','Color',s3.color,'LineWidth',1.2,'Tag','AK_STYLED');
end
plot(codebook,zeros(size(codebook)),'o','Color',s1.color,'MarkerFaceColor',s1.color,'MarkerSize',6,'Tag','AK_STYLED'); %níveis de quantização
myaxis=axis;
myaxis(4)=max(pdf_approximation); %limitar valor máximo
axis(myaxis) %definir novo eixo
grid on;
legend('Estimated PDF','Theoretical PDF');
xlabel('Input')
ylabel('PDF likelihood')
writeEPS('gaussian_mixture_quantization','font12Only');

%% Figura do livro [gaussian_mixture_stairs]: Resultados para o quantizador projetado com a mistura da Eq.
%  mixture_of_gaussians como entrada.
clf
x=linspace(abcissa(1),abcissa(end),50000); 
x_hat=ak_nonuniform_quantizer(x,codebook);
plot(x,x_hat)
grid
xlabel('Input')
ylabel('Output')
axis tight
writeEPS('gaussian_mixture_stairs');

%% Entrada-saída da quantização não uniforme para Gaussiana
%% Figura do livro [gauss_quantization]: Mapeamento entrada/saída para o quantizador projetado com uma gaussiana
%  entrada e saídas dadas por $\setM=\{-6.8, -4.2, -2.4, -0.8, 0.8, 2.4, 4.2, 6.8\}$.
codebook=[-6.8, -4.2, -2.4, -0.8, 0.8, 2.4, 4.2, 6.8];
x=linspace(-8,8,50000); 
x_hat=ak_nonuniform_quantizer(x,codebook);
plot(x,x_hat)
grid
xlabel('Input')
ylabel('Output')
writeEPS('gauss_quantization');

%% Entrada-saída da quantização não uniforme
%% Figura do livro [nonuniform_quantization]: Mapeamento entrada/saída para o quantizador não uniforme
%  especificado por $\setM = \{-4,-1,0,3 \}$.
codebook=[-4,-1,0,3];
x=linspace(-6,6,50000); 
x_hat=ak_nonuniform_quantizer(x,codebook);
plot(x,x_hat)
grid
xlabel('Input')
ylabel('Output')
writeEPS('nonuniform_quantization');

%% Quantização não uniforme com o algoritmo de Lloyd
%% Figura do livro [gaussian_quantization]: Densidade de probabilidade gaussiana teórica e estimada
%  funções com limiares representados por linhas tracejadas e os níveis de saída indicados com
%  círculos na abscissa.
clf
N=1000000; %número de amostras aleatórias
b=3; %número de bits
variance = 10;
x=sqrt(variance)*randn(1,N); %Amostras gaussianas
M=2^b;
numBins=100; %número de bins
[partition,codebook] = lloyds(x,M); %projetar o quantizador
[pdf_approximation,abcissa] = ak_normalize_histogram(x,numBins);
s1 = ak_plotStyle(1);
s2 = ak_plotStyle(2);
s3 = ak_plotStyle(3);
plot(abcissa, pdf_approximation, s1.args{:});
hold on
fxx = normpdf(linspace(abcissa(1),abcissa(end),numBins),0,sqrt(variance));
plot(abcissa, fxx, s2.args{:});
for i=1:length(partition) %plotar cada fronteira de partição
    plot([partition(i), partition(i)],[0, 1],':','Color',s3.color,'LineWidth',1.2,'Tag','AK_STYLED');
end
plot(codebook,zeros(size(codebook)),'o','Color',s1.color,'MarkerFaceColor',s1.color,'MarkerSize',6,'Tag','AK_STYLED'); %níveis de quantização
myaxis=axis;
myaxis(4)=max(pdf_approximation); %limitar valor máximo
axis(myaxis) %definir novo eixo
grid on;
legend('Estimated PDF','Theoretical PDF');
xlabel('Input')
ylabel('PDF likelihood')
writeEPS('gaussian_quantization','font12Only');

%% Precisão float vs. double
%% Figura do livro [singleVsDoublePrecision]: Comparação dos tamanhos de passo para pontos flutuantes IEEE 754 com
%  precisão simples e dupla no intervalo $[-8,8]$. Observe como $\Delta(x)$ aumenta com $|x|$.
clf
N=300; delta_x_s=zeros(1,N); delta_x_d=zeros(1,N); x=linspace(-8,8,N); %definir faixa
for i=1:N, delta_x_s(i) = eps(single(x(i))); end %use laço para ser compatível com Octave
for i=1:N, delta_x_d(i) = eps(x(i)); end %use laço para ser compatível com Octave
h = semilogy(x,delta_x_s, x,delta_x_d);
ak_styleCurves(h);
legend1 = legend('float','double');
xlabel('x'), ylabel('\Delta(x)')
set(legend1,'Position',[0.7158 0.7067 0.1714 0.1]);
grid
writeEPS('singleVsDoublePrecision')

%um quantizador mid-tread de 3 bits
%% Figura do livro [quantizerdelta1]: Relação entrada/saída de um quantizador de 3 bits com $\Delta=1$.
close all
figure1 = figure;
maxX=5;
hold on, plot([-maxX,maxX],[0,0],'k') %eixos x e y
plot([0,0],[-maxX,maxX],'k')
delta = 1;
x=delta*[-maxX -5 -4 -3  -2  -1 0 1 2 3 4 5 maxX]-delta/2;
y=delta*[-4 -4 -4  -3 -2 -1 0  1  2  3  3 3 3];
stairs(x,y,'linewidth',3)
plot(-4.5*[1,1],[-maxX,maxX],'r--','linewidth',2) %regiões de sobrecarga
plot(3.5*[1,1],[-maxX,maxX],'r--','linewidth',2) %regiões de sobrecarga
z = abs(max(x));
xlabel('input x')
ylabel('output x_q')
set(gca,'XTick',[-7.5 -6.5 -5.5 -4.5 -3.5 -2.5 -1.5 -0.5 0.5 1.5 2.5 3.5 4.5 5.5 6.5 7.5]);
set(gca,'YTick',-maxX:maxX)
axis([-z z -z z])
grid
% Criar textarrow
annotation(figure1,'textarrow',[0.3036 0.1732],...
    [0.8038 0.6429],'TextEdgeColor','none',...
    'String',{'Negative','overload','region'});

% Criar textarrow
annotation(figure1,'textarrow',[0.6589 0.8714],...
    [0.799 0.7333],'TextEdgeColor','none',...
    'String',{'Positive','overload','region'});

axis equal
% Criar textbox
annotation(figure1,'textbox','String',{'...'},...
    'FontSize',18,...
    'FontName','Arial Narrow',...
    'FitHeightToText','off',...
    'EdgeColor',[1 1 1],...
        'LineStyle','none',...
    'Position',[0.1289 0.2181 0.06607 0.05138]);

% Criar textbox
annotation(figure1,'textbox','String',{'...'},...
    'FontSize',18,...
    'FontName','Arial Narrow',...
    'FitHeightToText','off',...
    'EdgeColor',[1 1 1],...
        'LineStyle','none',...
    'Position',[0.8339 0.8071 0.06607 0.05138]);

writeEPS('quantizerdelta1','font12Only');


%outro quantizador mid-tread de 3 bits
%% Figura do livro [quantizerdelta05]: Relação entrada/saída de um quantizador de 3 bits com $\Delta=0.5$.
close all
figure1 = figure;
maxX=5;
hold on, plot([-maxX,maxX],[0,0],'k') %eixos x e y
plot([0,0],[-maxX,maxX],'k')
delta = 0.5;
x=delta*[-maxX -5 -4 -3  -2  -1 0 1 2 3 4 5 maxX]-delta/2;
y=delta*[-4 -4 -4  -3 -2 -1 0  1  2  3  3 3 3];
stairs(x,y,'linewidth',3)
plot(-2.25*[1,1],[-maxX,maxX],'r--','linewidth',2) %regiões de sobrecarga
plot(1.75*[1,1],[-maxX,maxX],'r--','linewidth',2) %regiões de sobrecarga
z = abs(max(x));
xlabel('input x')
ylabel('output x_q')
set(gca,'XTick',[-2.25:delta:1.75]);
set(gca,'XTickLabel',{'-2.25',' ','-1.25',' ','-0.25','0.25',' ','1.25','1.75'});
set(gca,'YTick',-4:delta:3)
grid
% Criar textarrow
annotation(figure1,'textarrow',[0.247 0.1996],...
    [0.4252 0.2333],'TextEdgeColor','none',...
    'TextBackgroundColor',[1 1 1],...
    'String',{'Negative','overload','region'});

% Criar textarrow
annotation(figure1,'textarrow',[0.6946 0.8161],...
    [0.8323 0.8071],'TextEdgeColor','none',...
    'TextBackgroundColor',[1 1 1],...
    'String',{'Positive','overload','region'});

axis([-3.25 2.75 -z z])
axis equal

% Criar textbox
annotation(figure1,'textbox','String',{'...'},...
    'FontSize',18,...
    'FontName','Arial Narrow',...
    'FitHeightToText','off',...
    'EdgeColor',[1 1 1],...
    'LineStyle','none',...
    'Position',[0.8286 0.7381 0.05536 0.08471]);

% Criar textbox
annotation(figure1,'textbox','String',{'...'},...
    'FontSize',18,...
    'FontName','Arial Narrow',...
    'FitHeightToText','off',...
    'EdgeColor',[1 1 1],...
    'LineStyle','none',...
    'Position',[0.1396 0.2038 0.05536 0.08471]);

writeEPS('quantizerdelta05','font12Only');

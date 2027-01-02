function [yq_my, y_my, y_matlab]=figs_systems_roundoffErrors
% function [yq_my, y_my, y_matlab]=figs_systems_roundoffErrors
randn('seed',0); %reiniciar a semente de randn
N=30; %número de amostras
x=7*randn(1,N); %gerar N amostras aleatórias
y=zeros(size(x)); %pré-alocar espaço para a saída
M=4; %ordem do filtro
[B,A]=butter(M,0.3); %projetar filtro IIR
bi=2; % número de bits para a parte inteira
bf=3; % número de bits para a parte fracionária
b=bi+bf+1; %número total de bits, incluindo o bit de sinal
signed=1; %use números com sinal (isto é, não "unsigned")
xf=fi(x,signed,b,bf); %criar variáveis em ponto fixo, entrada
yf=fi(y,signed,b,bf); %saída do filtro
Bq=fi(B,signed,b,bf); %coeficientes de B(z) quantizados
Aq=fi(A,signed,b,bf); %coeficientes de A(z) quantizados
if sum(abs(Bq))==0 || sum(abs(Aq))==0
    error('Quantized filter has B(z) or A(z) only with zero values!')
end
%1) tudo quantizado: coeficientes, entrada, processamento interno:
zeroReference=fi(0,1,2*b,2*bf+1);%usando para tornar acc um objeto de ponto fixo
yq_my=myFilter(Bq,Aq,xf,yf,zeroReference); %todas as entradas em ponto fixo
%2) sem quantização, mas usando a função myFilter:
zeroReference=0; %é um double, então será o acumulador (acc) em myFilter
y_my=myFilter(B,A,x,y,zeroReference); %note que x,y,etc são do tipo double
%3) sem quantização, mas usando filter do Matlab:
y_matlab=filter(B,A,x);
if nargout == 0
    % Figura do livro [roundoffErrors]: Exemplo de saídas de filtro com precisão dupla em ponto flutuante
    %  e ponto fixo usando Q2.3 gerado com a Listagem roundoffErrors.
    clf
    n=0:length(y_my)-1;
    % Estilização dupla em cores + compatível com P&B via auxiliar compartilhado ak_plotStyle.
    % Defina a variável de ambiente AK_BW_FIGURES=1 para forçar tons puros de escala de cinza.
    s1 = ak_plotStyle(1);
    s2 = ak_plotStyle(2);
    s3 = ak_plotStyle(3);
    plot(n, yq_my, s1.args{:}); hold on
    plot(n, y_my, s2.markerArgs{:});
    plot(n, y_matlab, ':', 'Color', s3.color, 'LineWidth', 1.6, ...
        'Marker', 'x', 'MarkerSize', 7, 'Tag', 'AK_STYLED');
    grid on; box on;
    legend('Quantized (myFilter)', 'Not quant. (myFilter)', ...
        'Not quant. (Matlab''s filter)', 'Location', 'best');
    xlabel('n'); ylabel('Filter outputs y[n]');
    writeEPS('roundoffErrors','font12Only')
end
end
function y = myFilter(Bq,Aq,xn,yn,zeroReference)
M=length(Bq)-1; %obter a ordem do numerador do filtro ...
N=length(Aq)-1; %e denominador
%Nota: este código não trata o transitório nas primeiras amostras e
%diferirá do filter do Matlab durante o transitório.
for n=N+1:length(xn) %após o transitório
    acc = zeroReference;%reinicia o acumulador, assume fi(0,1,2*b,2*bf+1)
    for i=0:M %implementar Direta-II Transposta como a função filter do Matlab
        acc = acc + Bq(i+1)*xn(n-i); %implementa o numerador
    end
    for i=1:N %Note que o código assume A(1) = 1
        acc = acc - Aq(i+1)*yn(n-i);%implementa o denominador
    end
    yn(n) = acc; %atualizar a saída
end
y=yn; %tornar a saída igual a yn (yn é double ou ponto fixo)
end
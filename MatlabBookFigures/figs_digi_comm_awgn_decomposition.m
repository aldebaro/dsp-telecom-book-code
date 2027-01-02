%adaptado do script snip_digi_comm_correlative_decoding.m
clear all, close all
rand('seed',1); %garantir que todas as simulações sejam iguais
randn('seed',1);
S=100000; %número de símbolos a serem gerados
L=16; %dimensão do espaço, equivalente ao fator de sobreamostragem
x=[ones(1,L) %definir todos os possíveis sinais de transmissão como vetores linha
    -ones(1,L)
    ones(1,L/2) zeros(1,L/2)
    zeros(1,L/2) ones(1,L/2)];
[M, temp] = size(x); %M é o número de vetores de entrada, obs: temp = D
%M também é a ordem de modulação (cardinalidade do conjunto de símbolos)
[Ah,A]=ak_gram_schmidt(x,1e-12); %as funções de base são as colunas de A
[D, temp] = size(Ah); %N é o número de funções base (temp = D)
% Receptor via convolução: caso 'conv'
rxSymbols = zeros(D,S); %pré-aloca espaço em memória
innerProductViaConv = zeros(D,S*L+L-1); %pré-aloca espaço em memória
%... (precedido por algum código)
noisePower = 20; %Potência do AWGN em Watts
noise=sqrt(noisePower)*randn(S*L,1); %gerar ruído AWGN
for n=1:D %laço sobre todas as funções de base    
    innerProductViaConv(n,:)=transpose(conv(noise,fliplr(A(:,n)')));
    rxSymbols(n,:)=innerProductViaConv(n,L:L:end); %decimar
end
[R1,lags]=xcorr(innerProductViaConv(1,:),30); %sem decimação
[R2,lags]=xcorr(innerProductViaConv(2,:),30); %sem decimação
[R1d,lags]=xcorr(rxSymbols(1,:),30); %decimação 16:1 (D=16)
[R2d,lags]=xcorr(rxSymbols(2,:),30); %decimação 16:1 (D=16)
P=floor(S/L); %núm. de vetores para estimar covariâncias (P <= S/D)
C=cov(transpose(innerProductViaConv(:,L:P))) %covariância
Cd=cov(transpose(rxSymbols(:,1:P-L+1))) %use sequências com P valores
%... (seguido por algum código)
C_outdiag = C-diag(diag(C)); %verificar os valores fora da diagonal
Cd_outdiag = Cd-diag(diag(Cd));
sum(C_outdiag(:).^2)
sum(Cd_outdiag(:).^2)

%% Gráficos
subplot(211)
stem(lags,R1)
hold on
stem(lags,R2,'r','Marker','x','MarkerSize',12)
title('No decimation (T_{sym} = T_s)')
ylabel('Autocorrelation R[k]');
legend('Basis 1','Basis 2');
subplot(212)
stem(lags,R1d)
hold on
stem(lags,R2d,'r','Marker','x','MarkerSize',12)
xlabel('lag k');
ylabel('Autocorrelation R[k]');
title('With decimation (T_{sym}=16)')
writeEPS('wgnExpansion','font12Only')

clf
subplot(311), [H,w]=freqz(A(:,1)); plot(w/pi,20*log10(abs(H))), grid
ylabel('|H_1(e^{j\Omega}| (dB)'); axis([0 1 -40 13])%axis tight 
subplot(312), pwelch(innerProductViaConv(1,:)), xlabel(''); 
ylabel('no decimation'); title(''); axis tight
subplot(313), pwelch(rxSymbols(1,:));  ylabel('decimation');
xlabel('Normalized frequency \Omega/\pi'); title(''); axis tight
writeEPS('wgnExpansionFrequency','font12Only')

%ak_hist2d(innerProductViaConv(1,:),innerProductViaConv(2,:),30,30)
clf
ak_hist2d(rxSymbols(1,:),rxSymbols(2,:),30,30);
xlabel('N_1'), ylabel('N_2'), zlabel('Occurrences')
axis tight
writeEPS('wgnExpansionHistogram','font12Only')
%plot(decimatedInnerProductViaConv1,decimatedInnerProductViaConv2,'x')
%plot(innerProductViaConv1,innerProductViaConv2,'x')
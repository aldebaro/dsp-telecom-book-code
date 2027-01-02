%% Ilustra o particionamento de canal via SVD
%h=[1 0.9]; %Impulse response of a simple channel H(z) = 1 + .9 z^-1
h=[1+3j 0.9+4j 0.5+0.j 0.3]; %Exemplo de um canal complexo
h=transpose(h); %força todos os vetores a serem vetores-coluna
N=5; %número escolhido de canais independentes. Número de colunas de H
%X=transpose([1:N]);  %An example of real transmit symbols
X=transpose((1:N)+i*(N:-1:1));  %exemplo de símbolos de transmissão complexos
H=convmtx(h,N); %matriz para implementar a convolução
[F,S,Mhermitian] = svd(H); %Decomposição SVD
M=Mhermitian'; %obs: ' obtém a hermitiana (transposta conjugada)
x=M'*X %"modular": x é o sinal transmitido
y=conv(h,x); %passa x pelo canal
Y=F' * y; %"demodular" a saída do canal
lambdas = diag(S); %lambdas são os valores singulares de H
Y=Y(1:length(lambdas)); %ignorar valores singulares que são zero
Xp = Y ./ lambdas; %equivalente à "equalização" (FEQ) em DMT
disp('Compare the received Xp with the transmitted symbols X'); X, Xp
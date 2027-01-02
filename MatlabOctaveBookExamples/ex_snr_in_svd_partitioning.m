h=[1 0.9]; %Resposta ao impulso do canal H(z) = 1 + .9 z^-1
N=3; %número de subcanais
H=convmtx(h,N); %matriz para implementar a convolução
[F,S,Mhermitian] = svd(H); %Decomposição SVD
lambdas = diag(S); %lambdas são os valores singulares
N0d2 = 0.181; %ruído do canal: valor da PSD bilateral N0 / 2
gn = lambdas.^2 / N0d2 %obter a SNR de cada subcanal

f=[0 0.25 0.3 0.55 0.6 0.85 0.9 1]; %frequências
A=[1 1 0 0 1 1 0 0]; %amplitudes
M=20; %ordem do filtro
W=[1000 1 1 1]; %pesos, a primeira banda passante é priorizada
B=firls(M,f,A,W);
freqz(B);


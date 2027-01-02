N=5; %ordem do filtro para o protótipo passa-baixas (ex.: passa-faixa é 2*N)
Rp=0.1; %ondulação (ripple) máxima na banda passante (dB)
Rs=30; %atenuação mínima na banda de rejeição (dB)
[B,A]=ellip(N,Rp,Rs,0.4,'high'); %passa-altas, corte=0.4 rad
[B,A]=ellip(N,Rp,Rs,[0.5 0.8]); %passa-faixa, BW=[0.5, 0.8], ordem=2*N
[B,A]=ellip(N,Rp,Rs,[0.5 0.8],'stop'); %BW=[0.5, 0.8], order=2*N
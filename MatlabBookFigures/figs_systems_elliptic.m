%% Figura do livro [lowpassElliptic]: Resposta em frequência de filtros projetados na Listagem
%  figs_systems_elliptic. As máscaras de especificação de magnitude são indicadas. Note que a fase foi
%  desenrolada com o comando unwrap para melhor visualização.
Apass=5; %ondulação (ripple) máxima na banda passante
Astop=80; %atenuação mínima na banda de rejeição
%% Elíptico passa-baixas %%%%%%%%% 
Fp=100; Wp=2*pi*Fp; %frequência da banda passante
Fr=120; Wr=2*pi*Fr; %frequência da banda de rejeição
[N, Wp] = ellipord(Wp, Wr, Apass, Astop, 's') %encontrar a ordem
[z,p,k]=ellip(N,Apass,Astop,Wp,'s'); %projetar filtro
B=k*poly(z); A=poly(p); %converter zeros-polos para função de transferência
[H,w]=freqs(B,A); %calcular a resposta em frequência
ak_plotFrequencyResponseAndMask(H,w,Apass,Astop,Wp,Wr,'lowpass');
writeEPS('lowpassElliptic');
%% Elíptico passa-altas %%%%%%%%%
%% Figura do livro [highpassElliptic]: Resposta em frequência de filtros projetados na Listagem
%  figs_systems_elliptic. As máscaras de especificação de magnitude são indicadas. Note que a fase foi
%  desenrolada com o comando unwrap para melhor visualização.
Fr=100; Wr=2*pi*Fr; %frequência da banda de rejeição
Fp=120; Wp=2*pi*Fp; %frequência da banda passante
[N, Wp] = ellipord(Wp, Wr, Apass, Astop, 's') %encontrar a ordem
[z,p,k]=ellip(N,Apass,Astop,Wp,'high','s'); %projetar filtro
B=k*poly(z); A=poly(p); %converter zero-polo para função de transferência
[H,w]=freqs(B,A); %calcular a resposta em frequência
ak_plotFrequencyResponseAndMask(H,w,Apass,Astop,Wp,Wr,'highpass');
writeEPS('highpassElliptic');
%% Elíptico passa-faixa %%%%%%%%
%% Figura do livro [bandpassElliptic]: Resposta em frequência dos filtros projetados na Listagem
%  figs_systems_elliptic. As máscaras de especificação de magnitude são indicadas. Note que a fase foi
%  desenrolada com o comando unwrap para melhor visualização.
Fr1=10; Wr1=2*pi*Fr1; %primeira frequência da banda de rejeição
Fp1=20; Wp1=2*pi*Fp1; %primeira frequência da banda passante
Fp2=120; Wp2=2*pi*Fp2; %segunda frequência da banda passante
Fr2=140; Wr2=2*pi*Fr2; %segunda frequência da banda de rejeição
[N,Wp]=ellipord([Wp1 Wp2],[Wr1 Wr2],Apass,Astop,'s') %encontrar a ordem
[z,p,k]=ellip(N,Apass,Astop,Wp,'s');%projetar filtro
B=k*poly(z); A=poly(p); %converter zero-polo para função de transferência
[H,w]=freqs(B,A); %calcular a resposta em frequência
ak_plotFrequencyResponseAndMask(H,w,Apass,Astop,Wp,...
    [Wr1 Wr2],'bandpass');
writeEPS('bandpassElliptic');
%% Butterworth passa-faixa %%%%%%%%%%%
%% Figura do livro [bandpassButterworth]: Resposta em frequência dos filtros projetados na Listagem
%  figs_systems_elliptic. As máscaras de especificação de magnitude são indicadas. Note que a fase foi
%  desenrolada com o comando unwrap para melhor visualização.
[N, Wn]=buttord([Wp1 Wp2],[Wr1 Wr2],Apass,Astop,'s')%encontrar a ordem
[z,p,k]=butter(N,Wn,'s'); %projetar filtro Butterworth
B=k*poly(z); A=poly(p); %converter zero-polo para função de transferência
[H,w]=freqs(B,A); %calcular a resposta em frequência
ak_plotFrequencyResponseAndMask(H,w,Apass,Astop,Wp,...
    [Wr1 Wr2],'bandpass');
subplot(211); axis([1e-2 1e4 -150 0])
writeEPS('bandpassButterworth');
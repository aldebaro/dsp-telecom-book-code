%% Projeto de FIR passa-baixas via janelamento
N=2; %a ordem do FIR é M=2N neste caso
n=-N:N; %índices de tempo
wc = pi/3 %frequência de corte especificada
h_ideal = sin(wc * n) ./ (pi * n) %resposta do filtro ideal
h_ideal(N+1)=wc/pi %corrigir o valor indeterminado 0/0 em n=0
%% Projetar FIR "manualmente" com janela retangular
% uma janela retangular tem valores 1, não há necessidade de multiplicar
hn = h_ideal/sum(h_ideal) %normalizar para ter ganho 1 em DC
%% Projetar FIR "automaticamente" usando janelamento via fir1
B=fir1(2*N,wc/pi,rectwin(2*N+1)) %alternativamente, use fir1
max(abs(hn-B)) %comparar hn com B obtido com fir1
%% Projetar "manualmente" (outro) FIR com janela de Hamming
window_hamming = transpose(hamming(2*N+1)); %janela
hn = h_ideal .* window_hamming; %multiplicar no domínio do tempo
hn = hn/sum(hn) %normalizar o filtro para ter ganho 1 em DC
%% Projetar FIR "automaticamente" usando janelamento via fir1
B=fir1(2*N,wc/pi,hamming(2*N+1)) %alternativamente, use fir1
max(abs(hn-B)) %comparar hn com B obtido com fir1
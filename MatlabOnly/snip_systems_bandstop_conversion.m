Wc=0.5; %frequência de corte (normalizada) do filtro protótipo
Wstop = [0.5 0.8]; %frequências de corte da banda de rejeição
N=3; %ordem do filtro protótipo
[B,A] = butter(N,Wc); %Protótipo Butterworth
[Bnew,Anew]=iirlp2bs(B,A,Wc,Wstop); %Butterworth rejeita-faixa
[B2, A2] = ellip(N, 3, 30, Wc); %Protótipo elíptico
[Bnew2,Anew2]=iirlp2bs(B2,A2,Wc,Wstop); %Elíptico rejeita-faixa
fvtool(Bnew2, Anew2, Bnew, Anew); %comparar respostas em freq.


S=32;       %número de amostras por símbolo
Period=8;   %período das senoides
n=(0:S-1)'; %índice de tempo
%matriz inversa:
A=[cos(2*pi/Period*n) sin(2*pi/Period*n)]*sqrt(2/S); 
innerProduct=sum(A(:,1).*A(:,2)) %as colunas são ortogonais?
if 1  %testar duas alternativas para obter Ah a partir de A
	Ah=A'; %a pseudoinversa é a Hermitiana
else
	Ah=pinv(A); %equivalentemente, use a função pseudoinversa
end
Ac=3; As=-1;
x=Ac*A(:,1)+As*A(:,2); %compor o sinal no domínio do tempo
X=Ah*x  %demodulação no receptor: recuperar amplitudes


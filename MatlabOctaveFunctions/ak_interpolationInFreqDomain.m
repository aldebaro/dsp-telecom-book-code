function y=ak_interpolationInFreqDomain(x,P)
% function y=ak_interpolationInFreqDomain(x,P)
%  Entradas: x - sinal a ser interpolado
%          P - fator de interpolação
%Obs: similar à função interpft no MATLAB / Octave
x=x(:); %torná-lo um vetor coluna
if P<2
	error('P must be an integer greater than 2');
end
N=length(x);
if rem(N,2)~=0 %suporta apenas N par
	error('N must be even');
end
X=fft(x); %ir para o domínio da frequência
Y=zeros(P*N,1);
Y(1:N/2+1)=X(1:N/2+1); %ângulos positivos, incluir Nyquist
Y(P*N-N/2+2:P*N)=X(N/2+2:N); %ângulos negativos, não inclui Nyquist
Y(P*N-N/2+1)=conj(X(N/2+1)); %freq. de Nyquist conjugada (é real para x real)
y=P*ifft(Y); %escalar por P
if isreal(x)
	y = real(y); %corrige erros numéricos
end

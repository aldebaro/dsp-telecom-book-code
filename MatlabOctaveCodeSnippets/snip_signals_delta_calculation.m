N=300; delta_x=zeros(1,N); x=linspace(-8,8,N); %definir faixa
%use laços para ser compatível com Octave. O Matlab permite delta_x=eps(x)
for i=1:N, delta_x(i) = eps(single(x(i))); end %precisão simples
semilogy(x,delta_x); hold on
for i=1:N, delta_x(i) = eps(x(i)); end  %precisão dupla
semilogy(x,delta_x,'r:'); legend('float','double'); grid


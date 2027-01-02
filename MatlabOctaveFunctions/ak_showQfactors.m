function ak_showQfactors
N=6; %ordem do filtro
Wc=100; %frequência de corte
disp('- Butterworth filter:');
[z,p,k]=butter(N,Wc,'s'); %projetar Butterworth
calculateQfactors(p) %calcular e exibir os fatores Q
disp('- Chebyshev 1 filter:');
Rp=1; %ondulação (ripple) máxima na banda passante
[z,p,k]=cheby1(N,Rp,Wc,'s'); %projetar Chebyshev tipo 1
calculateQfactors(p) %calcular e exibir os fatores Q
disp('- Elliptic filter:');
Rs=30; %atenuação mínima na banda de rejeição
Wp=Wc; %frequência natural elíptica igual à frequência de corte
[z,p,k]=ellip(N,Rp,Rs,Wp,'s'); %projetar filtro elíptico
calculateQfactors(p) %calcular e exibir os fatores Q
end % fim da função ak_showQfactors
function calculateQfactors(p) %p tem os polos
p=p(find(imag(p)>0)); %excluir polos reais e conjugados complexos
N=length(p); %número de polos complexos com partes imaginárias não nulas
for i=1:N
    pole = p(i);
    Q = abs(pole) / (2*(-real(pole)));
    disp(['Poles=' num2str(real(pole)) ' +/- j' ...
        num2str(imag(pole)) ' => Q=' num2str(Q)]);
end %fim do for
end %fim da função calculateQfactors
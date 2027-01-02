Ts=0.5; %período de amostragem
Bs=4; As=poly([-2 -3]); % Definir H(s)=Bs/As
[Bz,Az] = impinvar(Bs,As,1/Ts);%conversão por invariância ao impulso para H(z)
t=0:Ts:10; ht=4*(exp(-2*t)-exp(-3*t)); %criar h(t) para comparar
hn=impz(Bz,Az,length(ht)); %h[n] em tempo discreto a partir de H(z)=Bz/Az
h_Error=Ts*ht(:) - hn(:); %erro a partir de vetores coluna
disp(['mean square error (MSE) = ' num2str(mean(h_Error.^2))]);
plot(t,Ts*ht); hold on; plot(t,hn,'rx'); %comparar curvas
legend('T_s \times h(t)','h(nT_s) that has same amplitudes of h[n]')
xlabel('time (s)')
ak_increaseFigureItems
clf
B_roots = [2*exp(j*pi/4) 2*exp(-j*pi/4) ... %define roots
    0.7*exp(j*pi/8) 0.7*exp(-j*pi/8)];
B=poly(B_roots) %construir B(z) de H(z)=B(z)/A(z)
A=poly([0.4 0.5 0.6 0.5j -0.5j 0.3j -0.3j]); %arbitrário
Bmin = ak_forceStableMinimumPhase(B) %mover os zeros para dentro
[H,w]=freqz(B,A); %resposta em frequência para H(z) original
[Hmin,w]=freqz(Bmin,A); w=w/pi; %para H(z) de fase mínima
subplot(211), plot(w,abs(H),w,abs(Hmin),'--'), axis tight
legend1 = legend('non-min','min-phase'), subplot(212)
set(legend1,'Position',[0.6274 0.6365 0.2339 0.1095]);
plot(w,unwrap(angle(H)),w,unwrap(angle(Hmin)),'--')

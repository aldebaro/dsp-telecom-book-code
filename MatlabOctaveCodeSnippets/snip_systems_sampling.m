a=1; %zeros no plano s
b=-2; c=-1+1j*4; d=-0.1+1j*20; %polos no plano s
Hs_num=poly(a); %numerador de H_s(s)
Hs_den=poly([b c conj(c) d conj(d)]) %Denominador de H_s(s)
k=Hs_den(end)/Hs_num(end); %calcular o fator 
Hs_num=k*Hs_num %força um ganho=1 em DC (s=0)
Fs=10; %frequência de amostragem (Hz)
[Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs) %bilinear


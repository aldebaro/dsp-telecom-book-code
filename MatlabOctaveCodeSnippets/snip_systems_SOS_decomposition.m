B=[0.6 0.1 2.3 4.5]; %numerador
A=[1 -1.2 0.4 5.2 1.1]; %denominador 
[z,p,k]=tf2zp(B,A); %converter para zero-polo para melhor 
[sos,g] = zp2sos(z, p, k) %para SOS, g é o ganho global


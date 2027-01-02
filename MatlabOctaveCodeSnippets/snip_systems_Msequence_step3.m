Rsegment = R(maxIndex-M:maxIndex+M)/maxR; %segmento de R
X=convmtx(Rsegment,length(h)); %matriz de convolução
z3=X*h; %o centro de convolução de z3 é igual ao centro de z
h_hat2 = z3(M+1:2*M+1) %igual a h_hat
A=X'*X %note que é aproximadamente a matriz identidade


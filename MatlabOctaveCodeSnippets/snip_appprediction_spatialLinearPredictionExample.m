%Exemplo 10-11 de Barry, 2004 (observe um erro tipográfico na matriz R no livro)
Ryy=[16 8 4; 8 20 10; 4 10 21] %autocorrelação do ruído, correlacionado
%Ryy=[10, 8, 2; 8 10 10; 2 10 10]; %another option, higher gain
[L D] = ldl_dg(Ryy)%LDL própria, não use chol(A) porque ela troca linhas
Ryy-L*D*L' %comparar com Ryy, deve ser o mesmo
P=eye(size(L))-inv(L) %preditor linear MMSE ótimo
minMSE=trace(D) %o MSE mínimo é trace{Ree} = trace{D}
sumPowerX=trace(Ryy); %soma de todos os "usuários"
predictionGain = 10*log10(sumPowerX/minMSE)

i=transpose([1,1]), j=transpose([0,1]) %não ortogonal
x=3*i+2*j %criar um vetor arbitrário x a ser analisado
A=[i j]; %organizar os vetores de base como uma matriz
temp=inv(A)*x; alpha=temp(1), beta=temp(2) %coeficientes


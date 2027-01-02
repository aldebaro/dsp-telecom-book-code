p1=-300+j*4000; p2=-300-j*4000; %polo e seu conjugado
A=poly([p1 p2]); %convertê-lo em um polinômio A(s)
omega_n = sqrt(A(3)); alpha = A(2)/2; %usar definições
Q = omega_n / (2*alpha) %calcular o fator Q


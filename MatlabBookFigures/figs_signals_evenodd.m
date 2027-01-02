%% Figura do livro [evenodd_step]: Componentes par e ímpar de um sinal $x[n]$ representando um finito-
%  segmento de duração da função degrau $u[n]$. Observe as propriedades de simetria: $x_e[n]=x_e[-n]$ e
%  $x_o[n]=-x_o[-n]$.
clf
close all

x=[0 0 0 1 1 1 1 1]; n=-3:4; ak_getEvenOddParts(x,n);
writeEPS('evenodd_step')

%% Figura do livro [evenodd_parabola]: Componentes par e ímpar de um sinal $x[n]=n^2 u[n]$ representando
%  uma função parabólica.
n=1:100; x=n.^2; ak_getEvenOddParts(x,n);
writeEPS('evenodd_parabola')

%% Figura do livro [evenodd_triangle]: Componentes par e ímpar de um sinal $x[n]$ representando um
%  triângulo que começa em $n=21$ e tem seu pico com uma amplitude $x[60]=40$ em $n=60$. Note que
%  a amplitude de pico das duas componentes é 20.
M=40;x=[(0:M) (M-1:-1:0)]; n=20+(0:2*M); ak_getEvenOddParts(x,n);
writeEPS('evenodd_triangle')
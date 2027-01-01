%% Book figure [evenodd_step]: Even and odd components of a signal $x[n]$ representing a finite-
%  duration segment of the step function $u[n]$. Note the symmetry properties: $x_e[n]=x_e[-n]$ and
%  $x_o[n]=-x_o[-n]$.
clf
close all

x=[0 0 0 1 1 1 1 1]; n=-3:4; ak_getEvenOddParts(x,n);
writeEPS('evenodd_step')

%% Book figure [evenodd_parabola]: Even and odd components of a signal $x[n]=n^2 u[n]$ representing
%  a parabolic function.
n=1:100; x=n.^2; ak_getEvenOddParts(x,n);
writeEPS('evenodd_parabola')

%% Book figure [evenodd_triangle]: Even and odd components of a signal $x[n]$ representing a
%  triangle that starts at $n=21$ and has its peak with an amplitude $x[60]=40$ at $n=60$. Note that
%  the peak amplitude of the two components is 20.
M=40;x=[(0:M) (M-1:-1:0)]; n=20+(0:2*M); ak_getEvenOddParts(x,n);
writeEPS('evenodd_triangle')
%Mostra como mapear pontos do plano z para o plano s e vice-versa
%% Figura do livro [bilinear_map1]: Exemplos (a) e (b) de mapeamentos bilineares a partir do círculo unitário em
%  plano $z$ para $s$. Mapeamentos (c) e (d) de pontos escolhidos no plano $s$ para $z$. Cada exemplo mostra
%  os pontos identificados por números em seus planos original e mapeado.
close all
%figure(1)
N=11; 
%círculo unitário no plano z
z_plane_points=exp(1j*linspace(0,2*pi-(2*pi/N),N));
Fs=8;
ak_map_z_into_s(z_plane_points,Fs);
writeEPS('bilinear_map1');

%figure(2)
%% Figura do livro [bilinear_map2]: Exemplos (a) e (b) de mapeamentos bilineares a partir do círculo unitário em
%  plano $z$ para $s$. Mapeamentos (c) e (d) de pontos escolhidos no plano $s$ para $z$. Cada exemplo mostra
%  os pontos identificados por números em seus planos original e mapeado.
clf
N=11; 
%círculo unitário no plano z
%círculo unitário no plano z
z_plane_points=exp(1j*linspace(0,2*pi-(2*pi/N),N));
Fs=150;
ak_map_z_into_s(z_plane_points,Fs);
writeEPS('bilinear_map2');

%figure(3)
%% Figura do livro [bilinear_map3]: Exemplos (a) e (b) de mapeamentos bilineares a partir do círculo unitário em
%  plano $z$ para $s$. Mapeamentos (c) e (d) de pontos escolhidos no plano $s$ para $z$. Cada exemplo mostra
%  os pontos identificados por números em seus planos original e mapeado.
clf
N=11; 
smin=-20;
smax=20;
%jw no plano s
s=linspace(smin,smax,N);
s_plane_points=0+1j*s;
Fs=8;
ak_map_s_into_z(s_plane_points,Fs);
writeEPS('bilinear_map3');

%figure(4)
%% Figura do livro [bilinear_map4]: Exemplos (a) e (b) de mapeamentos bilineares a partir do círculo unitário em
%  plano $z$ para $s$. Mapeamentos (c) e (d) de pontos escolhidos no plano $s$ para $z$. Cada exemplo mostra
%  os pontos identificados por números em seus planos original e mapeado.
clf
N=11; 
smin=-20;
smax=20;
%números do plano s à esquerda e à direita de jw
s=linspace(smin,smax,N);
s_plane_points=s+1j*s;
Fs=8;
ak_map_s_into_z(s_plane_points,Fs);
writeEPS('bilinear_map4');


%Shows how to map points in z plane to s plane and vice-versa
%% Book figure [bilinear_map1]: Examples (a) and (b) of bilinear mappings from the unit circle in
%  $z$ to $s$ plane. Mappings (c) and (d) of chosen points in $s$ to $z$ plane. Each example shows
%  the points identified by numbers in their original and mapped planes.
close all
%figure(1)
N=11; 
%unit circle in z plane
z_plane_points=exp(1j*linspace(0,2*pi-(2*pi/N),N));
Fs=8;
ak_map_z_into_s(z_plane_points,Fs);
writeEPS('bilinear_map1');

%figure(2)
%% Book figure [bilinear_map2]: Examples (a) and (b) of bilinear mappings from the unit circle in
%  $z$ to $s$ plane. Mappings (c) and (d) of chosen points in $s$ to $z$ plane. Each example shows
%  the points identified by numbers in their original and mapped planes.
clf
N=11; 
%unit circle in z plane
%unit circle in z plane
z_plane_points=exp(1j*linspace(0,2*pi-(2*pi/N),N));
Fs=150;
ak_map_z_into_s(z_plane_points,Fs);
writeEPS('bilinear_map2');

%figure(3)
%% Book figure [bilinear_map3]: Examples (a) and (b) of bilinear mappings from the unit circle in
%  $z$ to $s$ plane. Mappings (c) and (d) of chosen points in $s$ to $z$ plane. Each example shows
%  the points identified by numbers in their original and mapped planes.
clf
N=11; 
smin=-20;
smax=20;
%jw in s plane
s=linspace(smin,smax,N);
s_plane_points=0+1j*s;
Fs=8;
ak_map_s_into_z(s_plane_points,Fs);
writeEPS('bilinear_map3');

%figure(4)
%% Book figure [bilinear_map4]: Examples (a) and (b) of bilinear mappings from the unit circle in
%  $z$ to $s$ plane. Mappings (c) and (d) of chosen points in $s$ to $z$ plane. Each example shows
%  the points identified by numbers in their original and mapped planes.
clf
N=11; 
smin=-20;
smax=20;
%s plane numbers at left and right side of jw
s=linspace(smin,smax,N);
s_plane_points=s+1j*s;
Fs=8;
ak_map_s_into_z(s_plane_points,Fs);
writeEPS('bilinear_map4');


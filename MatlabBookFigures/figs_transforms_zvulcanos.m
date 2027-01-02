% Plotar magnitude e fase de X(z)=(z-a)/[(z-b)(z-c)(z-c*)] variando
% os valores de z em uma grade.
% Usa y como linhas e x como colunas para melhor visualização
% isto é: parte imaginária nas linhas e parte real nas colunas.
%% Figura do livro [z_mag]: Magnitude (em dB) de $X(z) = \frac{z+0.9}{(z-0.8)(z-0.5-j0.6)(z-0.5+j0.6)}$
%  (Eq. example_z_transform).
close all
clear all
clf

%% Calcular X(z)
a=-0.9; b=0.8; c=0.5+1j*0.6; %escolha polos e zeros
zmin=-1; zmax=1;
N=100;
zvalues=linspace(zmin,zmax,N);
Xz=zeros(N,N);
for x=1:N
    for y=1:N
        z=zvalues(x)+1j*zvalues(y);
        %Usa y como linhas e x como colunas para melhor visualização
        %isto é: parte imaginária nas linhas e parte real nas colunas
        Xz(y,x)=(z-a)/((z-b)*(z-c)*(z-conj(c)));
    end
end

%% Plotar a magnitude de X(z)
clf
meshc(zvalues,zvalues,20*log10(abs(Xz)));
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('20 log_{10} |X(z)|');
view([-20 35]);
writeEPS('z_mag')
%pause

%plotar fase
%% Figura do livro [z_phase]: Fase (em rad) da Eq. example_z_transform.
mesh(zvalues,zvalues,unwrap(angle(Xz)));
hold on;
%mostrar também a localização de polos e zeros
minValue=-10;
plot3(real(a),imag(a),minValue,'o','markersize',12)
plot3(real(b),imag(b),minValue,'x','markersize',12)
plot3(real(c),imag(c),minValue,'x','markersize',12)
plot3(real(c),-imag(c),minValue,'x','markersize',12)
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('angle of X(z) (rad)');
view([-29 24]);
writeEPS('z_phase')
%pause

%representação zero-polo
%% Figura do livro [z_polezero]: Diagrama de polos / zeros para a Eq. example_z_transform.
clf
zplane(a,[b;c;conj(c)]) %em vetores coluna
xlabel('real(z)')
ylabel('imaginary(z)')
writeEPS('z_polezero')
%pause

%irá sobrepor o círculo unitário
%% Figura do livro [z_mag_and_circle]: Gráfico da magnitude (em dB) de $X(z) =$
%  \frac{z+0.9}{(z-0.8)(z-0.5-j0.6)(z-0.5+j0.6)}$ (Fig. z_mag) com a identificação dos
%  valores correspondentes da DTFT (círculo unitário $|z|=1$).
clf
meshc(zvalues,zvalues,20*log10(abs(Xz)));
hold on
zangles = linspace(0,2*pi,2*N);
z=exp(1j*zangles);
Xz_circle=(z-a)./((z-b).*(z-c).*(z-conj(c)));
plot3(real(z),imag(z),20*log10(abs(Xz_circle)),'k','linewidth',2);
%plotar
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('20 log_{10} |X(z)|');
%view([-67 24]);
view([-20 35]);
writeEPS('z_mag_and_circle')
%pause

%plotar apenas a resposta no círculo unitário
%% Figura do livro [z_circle]: Os valores da magnitude da DTFT correspondentes à Fig.
%  z_mag_and_circle.
clf
plot3(real(z),imag(z),20*log10(abs(Xz_circle)),'k','linewidth',2);
%plotar
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('20 log_{10} |X(z)|');
view([-20 35]);
%view([-67 24]);
writeEPS('z_circle')
%pause

%plotar a resposta em frequência
%% Figura do livro [z_freqresponse]: Magnitude (parte superior) e fase (parte inferior) da DTFT correspondentes à Eq.
%  example_z_transform. Estes gráficos podem ser obtidos com o comando freqz do MATLAB e são mais
%  representação conveniente do que, por exemplo, a Fig. z_circle.
[B,A]=zp2tf(a,[b;c;conj(c)],1); %em vetores coluna
freqz(B,A,'whole')
subplot(211);
% primeira opção:
xlabel('Normalized frequency $f_N$ ($\mathrm{rad}/\pi$)', 'Interpreter', 'latex');
subplot(212);
% segunda opção (legenda completa em latex):
xlabel('$\mathrm{Normalized\ frequency}\ f_N\ (\mathrm{rad}/\pi)$', ...
       'Interpreter', 'latex');
writeEPS('z_freqresponse')

% Plot magnitude and phase of X(z)=(z-a)/[(z-b)(z-c)(z-c*)] varying
% the values of z in a grid.
% Use y as rows and x as columns for better visualization
% that is: imaginary in rows and real part in columns.
%% Book figure [z_mag]: Magnitude (in dB) of $X(z) = \frac{z+0.9}{(z-0.8)(z-0.5-j0.6)(z-0.5+j0.6)}$
%  (Eq. example_z_transform).
close all
clear all
clf

%% Calculate X(z)
a=-0.9; b=0.8; c=0.5+1j*0.6; %choose poles and zeros
zmin=-1; zmax=1;
N=100;
zvalues=linspace(zmin,zmax,N);
Xz=zeros(N,N);
for x=1:N
    for y=1:N
        z=zvalues(x)+1j*zvalues(y);
        %Use y as rows and x as columns for better visualization
        %that is: imaginary in rows and real part in columns
        Xz(y,x)=(z-a)/((z-b)*(z-c)*(z-conj(c)));
    end
end

%% Plot the magnitude of X(z)
clf
meshc(zvalues,zvalues,20*log10(abs(Xz)));
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('20 log_{10} |X(z)|');
view([-20 35]);
writeEPS('z_mag')
%pause

%plot phase
%% Book figure [z_phase]: Phase (in rad) of Eq. example_z_transform.
mesh(zvalues,zvalues,unwrap(angle(Xz)));
hold on;
%show also pole and zero location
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

%zero pole representation
%% Book figure [z_polezero]: Pole / zero diagram for Eq. example_z_transform.
clf
zplane(a,[b;c;conj(c)]) %in column vectorrs
xlabel('real(z)')
ylabel('imaginary(z)')
writeEPS('z_polezero')
%pause

%will superimpose the unity circle
%% Book figure [z_mag_and_circle]: Graph of the magnitude (in dB) of $X(z) =
%  \frac{z+0.9}{(z-0.8)(z-0.5-j0.6)(z-0.5+j0.6)}$ (Fig. z_mag) with the identification of the
%  corresponding values of the DTFT (unit circle $|z|=1$).
clf
meshc(zvalues,zvalues,20*log10(abs(Xz)));
hold on
zangles = linspace(0,2*pi,2*N);
z=exp(1j*zangles);
Xz_circle=(z-a)./((z-b).*(z-c).*(z-conj(c)));
plot3(real(z),imag(z),20*log10(abs(Xz_circle)),'k','linewidth',2);
%plot
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('20 log_{10} |X(z)|');
%view([-67 24]);
view([-20 35]);
writeEPS('z_mag_and_circle')
%pause

%plot only the response at the unity circle
%% Book figure [z_circle]: The values of the magnitude of the DTFT corresponding to Fig.
%  z_mag_and_circle.
clf
plot3(real(z),imag(z),20*log10(abs(Xz_circle)),'k','linewidth',2);
%plot
xlabel('real(z)')
ylabel('imaginary(z)')
zlabel('20 log_{10} |X(z)|');
view([-20 35]);
%view([-67 24]);
writeEPS('z_circle')
%pause

%plot the frequency response
%% Book figure [z_freqresponse]: Magnitude (top) and phase (bottom) of the DTFT corresponding to Eq.
%  example_z_transform. These plots can be obtained with the MATLAB command freqz and are a more
%  convenient representation than, e. g., Fig. z_circle.
[B,A]=zp2tf(a,[b;c;conj(c)],1); %in column vectorrs
freqz(B,A,'whole')
subplot(211);
% first option:
xlabel('Normalized frequency $f_N$ ($\mathrm{rad}/\pi$)', 'Interpreter', 'latex');
subplot(212);
% second option (complete caption in latex):
xlabel('$\mathrm{Normalized\ frequency}\ f_N\ (\mathrm{rad}/\pi)$', ...
       'Interpreter', 'latex');
writeEPS('z_freqresponse')

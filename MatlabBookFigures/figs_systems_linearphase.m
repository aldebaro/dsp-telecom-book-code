function figs_systems_linearphase
% Generates Chapter 3 linear / non-linear phase and group delay figures:
%   - ex_linear_phase
%   - ex_nonlinear_phase
%   - groupDelayLinearPhase
%   - groupDelayNonLinearPhase
%   - compensatingFIRChannel
%   - compensatingButterworthChannel

close all
N=50; N1=15; %is the period and N1 the duty cicle
N0=4; %system delay
k=0:N-1;
xn=[ones(1,N1) zeros(1,N-N1)]; %used by FFT and for the plot
Xk=fft(xn)/N; %calculate the DTFS of xn

%two cases
summedPhase = -2*pi/N*N0*k;
Yk=Xk.*exp(1j*summedPhase);
yn=ifft(Yk)*N;
subplot(311), stem(xn)
xlabel('n'); ylabel('x[n]');
ak_add3dots
subplot(312), stem(real(summedPhase))
xlabel('k'); ylabel('phase');
ak_add3dots
subplot(313), stem(real(yn))
xlabel('n'); ylabel('y[n]');
axis([0 50 0 1.1])
ak_add3dots
max(abs(imag(yn))) %debugging purpose: check Hermitian symmetry
writeEPS('ex_linear_phase','font12Only');

%other case:
clf
summedPhase = -2*[0 ones(1,N/2-1) 0 -ones(1,N/2-1)]; %in rad
Yk=Xk.*exp(1j*summedPhase);

yn=ifft(Yk)*N;
subplot(211), stem(real(summedPhase))
xlabel('k'); ylabel('phase');
ak_add3dots
subplot(212), stem(real(yn))
xlabel('n'); ylabel('y[n]');
ak_add3dots
max(abs(imag(yn))) %debugging purpose: check Hermitian symmetry
writeEPS('ex_nonlinear_phase','font12Only');

% Group delay of linear-phase and non-linear-phase FIR filters
clf
h=[0.3 -0.4 0.5 0.8 0.5 -0.4 0.3];
ak_plotGroupDelay(h,1)
writeEPS('groupDelayLinearPhase');

clf
h=[0.3 -0.4 0.5 0.8 -0.2 0.1 0.5];
ak_plotGroupDelay(h,1)
writeEPS('groupDelayNonLinearPhase');

% ISI comparison: linear-phase FIR vs. non-linear-phase Butterworth IIR
clf
h=fir1(10,0.8);
plotISIExample(h, 1);
writeEPS('compensatingFIRChannel');

clf
[B,A]=butter(5,0.8);
plotISIExample(B, A);
writeEPS('compensatingButterworthChannel');

end

function plotISIExample(B, A)
symbols = [1 -1 1 1 -1 -1]; %binary symbols
L = 4; %oversampling
N = L * length(symbols); %number of samples
x=zeros(N,1); %allocate space
x(1:L:end) = symbols; %create upsampled signal
p=ones(1,L); %shaping pulse
x=filter(p,1,x); %convolve p and x

Px=mean(x.^2);

y = filter(B,A,x); %pass x through the channel
Py=mean(y.^2);
%mimic perfect automatic gain control (AGC) and scale output
factor = sqrt(Px/Py);
y = factor*y;

myAxis = [0 N -1.5 1.5];
subplot(411), stem(0:N-1,x), axis(myAxis), ylabel('x[n]')
subplot(412), stem(0:N-1,y), axis(myAxis), ylabel('y[n]')
subplot(413), impz(B,A), ylabel('h[n]'), title([])
subplot(414), grpdelay(B,A)
end
%% Book figure [discrete_cosine]: Example of a discrete-time cosine generated with Listing
%  snip_signals_signal_generation.
close all

%generate example of signal
snip_signals_signal_generation
xlabel('n');
ylabel('x[n]');
grid
writeEPS('discrete_cosine');

%generate plots of sinc
%% Book figure [sinc_plot]: Graph of a continuous-time sinc function centered at $t=0.5$ s, obtained
%  with Listing snip_signals_sinc.
close all
snip_signals_sinc
grid; axis tight; xlabel('t (s)'); ylabel('x(t)')
writeEPS('sinc_plot');

%generate plots of rects
%% Book figure [rect_plots]: Graphs of continuous and discrete-time signals obtained with the rect
%  function in Listing snip_signals_rect.
snip_signals_rect
writeEPS('rect_plots');

%signal with 3 rect functions
%% Book figure [three_rects]: Graph of the signal described in Eq. three_rects.
snip_signals_three_rects
axis tight
grid
writeEPS('three_rects');

%generate example of oversampled signal
%% Book figure [oversampled_cosine]: Example of discrete-time cosines generated with sampling
%  intervals of $125$ \mus (top) and 625 ns (bottom) to illustrate the better representation
%  achieved by using a smaller sampling interval $\ts$, which corresponds to adopting a larger
%  oversampling factor.
snip_signals_oversampling
subplot(211)
ylabel('x(t)'), axis tight
subplot(212)
xlabel('t (s)')
ylabel('x_o(t)'), axis tight
writeEPS('oversampled_cosine');

%show reconstruction of a cosine
%% Book figure [cosine_reconstruction_steps]: Sampling and sinc-based perfect reconstruction of a
%  cosine as implemented in function ak_sinc_reconstruction.m.
close all
snip_signals_cosine_reconstruction
figure(1)
writeEPS('cosine_reconstruction_steps','font12Only');
%% Book figure [cosine_reconstruction_parcels]: All individual parcels in dashed lines corresponding
%  to each sinc and the summation as reconstructed signal (solid line) of Listing
%  snip_signals_cosine_reconstruction.
figure(2)
writeEPS('cosine_reconstruction_parcels','font12Only');
%% Book figure [sinc_reconstruction_steps]: Sampling and reconstruction of $x(t) = \sinc(t/0.2) -
%  3\sinc((t-0.2)/0.2) + 3 \sinc((t-0.4)/0.2)$ using $\ts = 0.1$ s.
close all

%reconstruction of sincs
close all
snip_signals_reconstruction_sinc
figure(1)
writeEPS('sinc_reconstruction_steps','font12Only');
%% Book figure [sinc_reconstruction_parcels]: Sinc parcels used in the reconstruction of $x(t)$ of
%  Fig. sinc_reconstruction_steps.
figure(2)
writeEPS('sinc_reconstruction_parcels','font12Only');

%failed reconstruction of cosine
%% Book figure [failed_cosine_reconstruction]: Example of failing to reconstruct the signal $x(t) =
%  4\cos (2 \pi \times 2.5 t - 0.5 \pi)$ using $\fs = 2 f_{max} = 5$ Hz.
close all
snip_signals_failed_cosine_reconstruction
figure(1)
subplot(412)
myaxis = axis;
myaxis(3)=-1;
myaxis(4)=1;
axis(myaxis)
subplot(413)
myaxis = axis;
myaxis(3)=-1;
myaxis(4)=1;
axis(myaxis)
writeEPS('failed_cosine_reconstruction','font12Only');

%show failed reconstruction of rects
%% Book figure [failed_reconstruction_steps]: Reconstruction of signal given by Eq. three_rects
%  fails because the sampling theorem is not obeyed.
close all
snip_signals_reconstruction_failure
figure(1)
writeEPS('failed_reconstruction_steps','font12Only');
%% Book figure [failed_reconstruction_parcels]: Sinc parcels used in the signal reconstructed as
%  depicted in Fig. failed_reconstruction_steps.
figure(2)
writeEPS('failed_reconstruction_parcels','font12Only');

%show a single sinc parcel when reconstructing a cosine
%% Book figure [cosine_reconstruction_single_parcel]: Single sinc parcel from Fig.
%  cosine_reconstruction_parcels corresponding to the sinc centered at $t=-0.8$ s as dashed line and
%  the reconstructed signal as a solid line.
close all
snip_signals_cosine_reconstruction
[x_reconstructed, x_parcels, t_oversampled, ...
    t_oversampled_expanded] = ak_sinc_reconstruction(n,xn,Ts,oversampled_n,oversampled_xn,textra);
plot(t_oversampled_expanded,x_reconstructed,'LineWidth',1.5);
hold on
i = 5; %choose specific sinc parcel
plot(t_oversampled_expanded,x_parcels(i,:),'--','Color','k');
%stem(n*Ts,xn,'Color','k');
plot(n(i)*Ts,xn(i),'x','MarkerSize',20,'Color','k');
y_zeros = t_oversampled_expanded(1):Ts:t_oversampled_expanded(end);
stem(y_zeros,zeros(1,length(y_zeros)),'o','Color','k');
xlabel('t (s)');
ylabel('Reconstructed x(t)')
hold off
axis tight
%ak_changeFigureSize(1.5, 1.5) %expand figure
writeEPS('cosine_reconstruction_single_parcel','font12Only');
%% Book figure [timereversal]: Representation of signals related by $y[n]=x[-n]$.
close all

%generate example of y[n]=x[-n]
x=[3 0 4 0 5];
y=fliplr(x);
n1=0:4;
n2=-4:0;
subplot(211); stem(n1,x); title('x[n]'); axis([-5 5 -1 6]); ak_add3dots
subplot(212); stem(n2,y); title('y[n]'); axis([-5 5 -1 6]); ak_add3dots
xlabel('n');
writeEPS('timereversal');

%generate impulse train
%% Book figure [impulsetrain]: An impulse train with unitary areas and $\ts = 125$ \mus.
clf
Ts=125e-6;
N=6;
t=-N*Ts:Ts:N*Ts;
x=ones(1,length(t));
ak_impulseplot(x,t,[]);
axis([-8e-4 8e-4 0 1.5])
ak_add3dots
writeEPS('impulsetrain');

%some random signal
%% Book figure [analogsignal]: Example of analog signal. Note the abscissa is continuous and the
%  amplitude is not quantized, assuming an infinite number of possible values.
clf
randn('state',0);
y=randn(1,50);
b=ones(1,20);
y=filter(b,1,y);
%y=filter(b,1,y); %filter again to smooth more
t=0:Ts:(length(y)-1)*Ts;
ak_timeplot(t,y,'Color','k');
ak_add3dots
grid
writeEPS('analogsignal');

%digital version of the analog signal
%% Book figure [digitalsignal]: Example of digital signal obtained by digitizing the analog signal
%  in Fig. analogsignal. Note both the abscissa (dimensionless indices) and amplitude of the digital
%  signal are discrete. In this case, the quantized amplitudes assume $M=10$ possible values from
%  $\setM=\{-3,-2,\ldots,5,6\}$.
n=0:length(y)-1;
stem(n,round(y)) %use round to quantize with quantization step = 1
grid
xlabel('Sample (n)')
ylabel('Amplitude')
ak_add3dots
writeEPS('digitalsignal','font12Only');

%sampled signal
%% Book figure [sampledanalog]: Example of a sampled signal obtained from Fig. analogsignal. Note
%  that the abscissa is continuous, while the amplitudes of the impulses go to infinity.
%  Conventionally, the impulse height is used to indicate the impulse area and the contour created
%  by the arrowheads resembles the original analog signal.
clf
ak_impulseplot(y,t,[]);
hold on
ak_timeplot(t,y,'Color','k','LineStyle',':');
ak_add3dots
writeEPS('sampledanalog','font12Only');

%discrete-time signal
%% Book figure [discrete_timesignal]: Example of discrete-time signal $x[n]$. Note the abscissa is
%  discrete, but the amplitude (ordinate) is not quantized.
clf
stem(n,y) %do NOT use round
grid
xlabel('Sample (n)')
ylabel('Amplitude')
ak_add3dots
writeEPS('discrete_timesignal','font12Only');

%show an undersampled signal
%% Book figure [undersampled]: Example of a sampled signal obtained with a sampling frequency
%  smaller than required to accurately represent the original signal (shown in dotted lines).
clf
newt=t(1:4:end);
newy=y(1:4:end);
ak_impulseplot(newy,newt,[]);
hold on
ak_timeplot(t,y,'Color','k','LineStyle',':');
xx = 0.004875 + 0.4e-3;
yy = 3.841;
text(xx,yy,'\leftarrow notice','fontsize',18);
ak_add3dots
writeEPS('undersampled');
%

%% Illustrate ZOH
%% Book figure [zoh_reconstruction]: Example of ZOH reconstruction using the signals of Example
%  sd_conversion with $\ts=0.2$ s. In this case, $x[n] = 0.5\delta[n] -2.8\delta[n-1] +
%  1.3\delta[n-2]+ 3.5\delta[n-3] -1.7\delta[n-4] + 1.1\delta[n-5] + 4\delta[n-6]$.
close all
clf
subplot(131)
xn=[0.5 -2.8   1.3  3.5 -1.7  1.1  4];
N=length(xn);
stem(0:N-1,xn)
xlabel('Discrete-time n')
ylabel('x[n]')
grid
subplot(132)
%xs
%T=0.2; ak_sampledsignalsplot(x,[],T,'color','r')
Ts=0.2; ak_sampledsignalsplot(xn,[],Ts)
ylabel('x_s(t)')
grid
subplot(133)
L=200; xt=ak_zeroOrderHolder(xn, L);
t=linspace(0,N*Ts,length(xt));
plot(t,xt)
xlabel('Time (s)')
ylabel('x(t)')
%myaxis=axis
%subplot(132)
%axis(myaxis)
grid
%To resize and make a figura shorter:
x=get(gcf, 'Position'); %get figure's position on screen
x(4)=floor(x(4)*0.5); %adjust the size making it "taller"
set(gcf, 'Position',x);
writeEPS('zoh_reconstruction');


%% Illustrate perfect sinc reconstruction
%% Book figure [sinc_reconstruction]: Example of D/A of signal
%  $x_q[n]=\delta[n]-3\delta[n-1]+3\delta[n-2]$ (with quantized amplitudes) with DT/S (in this case
%  the discrete-time signal is digital) using $\ts=0.2$ s and reconstruction using sinc functions.
close all
clf
max_n = 4; %n varies from -max_n to max_n
subplot(311)
xn=[1 -3   3];
N=length(xn);
xn_extended=zeros(1,2*max_n+1);
xn_extended(max_n+1:max_n+N)=xn;
stem(-max_n:max_n, xn_extended)
%hold on
%stem(0:N-1,xn)
xlabel('Discrete-time n')
ylabel('x[n]')
grid
subplot(312)
%xs
%T=0.2; ak_sampledsignalsplot(x,[],T,'color','r')
Ts=0.2; ak_sampledsignalsplot(xn,[],Ts,'color','b')
hold on
t=(-max_n:max_n)*Ts;
plot(t,zeros(1,length(t)),'color','b');
ylabel('x_s(t)')
axis tight
grid
subplot(313)
[xt, t, x_parcels] = ak_sinc_interpolation(xn,Ts,0,max_n*Ts);
plot(t,xt); %,'--','LineWidth',1.5);
ylabel('x(t)')
xlabel('Time (s)')
writeEPS('sinc_reconstruction','font12Only');

%% Show the parcels (each sinc) in sinc reconstruction
%% Book figure [sum_sinc_reconstruction]: Identification of the individual scaled sinc functions
%  (dashed lines) after DT/S with $\ts=0.2$ s and signal reconstruction of
%  $x_q[n]=\delta[n]-3\delta[n-1]+3\delta[n-2]$ in Fig. sinc_reconstruction.
clf
ak_sinc_interpolation(xn,Ts,0,max_n*Ts);
writeEPS('sum_sinc_reconstruction','font12Only');
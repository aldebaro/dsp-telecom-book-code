%shows some results with upsampling a signal and calculating
%autocorrelation. Test with random signals and a cosine

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%test with a cosine signal
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear all
%% Book figure [realizationsUpShiftedSine]: Three realizations of the random process corresponding
%  to upsampling by 2 and randomly shifting a sinusoid of period $N=4$ and amplitude $A=4$. Note the
%  original sinusoid already had zero values and one could think the upsampling factor was 4. The
%  random shift $\rvk$ is such that any sample of the original sinusoid can occur at $n=1$, for
%  example.
clf
figure(1)
rand('seed',0);
%show cyclostationary autocorrelation
S=2; %oversampling (upsampling in this context) factor
numRealizations = 10000; %number of sequences (realizations)
numSamples = 8; %number of samples
N = 4; %period
extraSamples = N;
%matrix X represents the random process, add extra samples
x=4*sin(2*pi/N*(0:numSamples-1+extraSamples))';

X=repmat(x,1,numRealizations);
Xup_shifted=ak_upsampleRandomShift(X, S, N); %add random phase

clf
Z=16;
subplot(311); stem(0:Z-1, Xup_shifted(1:Z,6))
subplot(312); stem(0:Z-1, Xup_shifted(1:Z,22)); ylabel('Amplitude')
subplot(313); stem(0:Z-1, Xup_shifted(1:Z,31))
xlabel('n'); 
writeEPS('realizationsUpShiftedSine');

%% Book figure [correlationUpShiftedSine]: Correlation of the WSS process corresponding to Fig.
%  realizationsUpShiftedSine: an upsampled sinusoid with random phase. It can be seen the
%  characteristics of a WSS process.
clf;
%[Rxx,n1,n2] = ak_correlationEnsemble(Xu,200);
[Rxx,n1,n2] = ak_correlationEnsemble(Xup_shifted);
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%view([-9.5 20]);
makedatatip(mesh1,1); %could not use makedatatip work properly in this case
writeEPS('correlationUpShiftedSine');

[Rxx_tau, lags] = ak_convertToWSSCorrelation(Rxx);
%figure(2);

%stem(Rxx_tau)
stem(fftshift(abs(fft(Rxx_tau))))

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%test with a binary random signal
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear all
%% Book figure [sampledSignalACFUnipolar]: Autocorrelation of the cyclostationary $m_u[n]$ unipolar
%  signal obtained with upsampling by $L=4$.
clf
rand('seed',0);
%show cyclostationary autocorrelation
S=4; %oversampling (upsampling in this context) factor
numRealizations = 5000; %number of sequences (realizations)
numSamples = 200; %number of samples
%matrix X represents the random process, add S extra samples
if 0 %polar
    X=2*[floor(2*rand(numSamples+S,numRealizations))-0.5];
else %unipolar%shows some results with upsampling a signal and calculating
    X=floor(2*rand(numSamples+S,numRealizations));
end
%upsampling:
Xu=zeros(S*numSamples,numRealizations); %pre-allocate space
%get first numSamples samples
Xu(1:S:end,:)=X(1:numSamples,:); %generate upsampled realizations
[Rxx,n1,n2] = ak_correlationEnsemble(Xu,15);  %autocorrelation
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
view([-9.5 20]);
makedatatip(mesh1,[1 1; 15 15]); %could not use makedatatip properly in this case
writeEPS('sampledSignalACFUnipolar');



clear all
%% Book figure [sampledSignalACFPolar]: Autocorrelation of the cyclostationary $m_u[n]$ polar signal
%  upsampled by $L=4$.
clf
rand('seed',0);
%show cyclostationary autocorrelation
S=4; %oversampling (upsampling in this context) factor
numRealizations = 5000; %number of sequences (realizations)
numSamples = 200; %number of samples
%matrix X represents the random process, add S extra samples
if 1 %polar
    X=2*[floor(2*rand(numSamples+S,numRealizations))-0.5];
else %unipolar%shows some results with upsampling a signal and calculating
    X=floor(2*rand(numSamples+S,numRealizations));
end
%upsampling:
Xu=zeros(S*numSamples,numRealizations); %pre-allocate space
%get first numSamples samples
Xu(1:S:end,:)=X(1:numSamples,:); %generate upsampled realizations
[Rxx,n1,n2] = ak_correlationEnsemble(Xu,15);  %autocorrelation
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
view([-9.5 20]);
makedatatip(mesh1,[1 1; 15 15]); %could not use makedatatip properly in this case
writeEPS('sampledSignalACFPolar');


%use random shift
%% Book figure [sampledSignalACFAfterUnifPhase]: ACF for the same polar process that generated the
%  realizations in Fig. cyclostationaryRealizations. It can be seen that it has the characteristics
%  of a WSS process ACF.
clf
Xup_shifted=ak_upsampleRandomShift(X, S);
[Rxx,n1,n2] = ak_correlationEnsemble(Xup_shifted,15); 
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%view([-9.5 20]);
makedatatip(mesh1,1); %could not use makedatatip properly in this case
writeEPS('sampledSignalACFAfterUnifPhase');

%% Book figure [cyclostationaryRealizations]: Realizations of an upsampled polar signal ($L=4$) with
%  random initial sample.
clf
Z=30;
subplot(311); stem(0:Z-1, Xup_shifted(1:Z,10))
subplot(312); stem(0:Z-1, Xup_shifted(1:Z,20)); ylabel('Amplitude')
subplot(313); stem(0:Z-1, Xup_shifted(1:Z,30))
xlabel('n'); 
writeEPS('cyclostationaryRealizations');


%% Now generate some realizations without the random shift
%% Book figure [polarWithoutRandomPhase]: Realizations of polar signal $m_u[n]$ after upsampling by
%  $L=4$ samples.
Z=30;
subplot(311); stem(0:Z-1, Xu(1:Z,10))
subplot(312); stem(0:Z-1, Xu(1:Z,20)); ylabel('Amplitude')
subplot(313); stem(0:Z-1, Xu(1:Z,30))
xlabel('n'); 
writeEPS('polarWithoutRandomPhase');
%execute this script from its directory or use the function run
%this is needed to find the ECG data files without providing an
%absolute path.
%run changes the current directory to be the one in which the script
%file resides, executes the script, and sets the current directory back
%to what it was.
%% Book figure [ecg_signal]: A segment of one channel of the original ECG data.
clf
PATH='./ecg_data'; %directory of interest (where the files are)
FILENAME='12531_04'; %file name
SAMPLES2READ = inf; %number of samples to read. Use inf for all
shouldPlot = 0; %if 0 does not show plot, but if 1 it does show
[M, TIME,sfreq,bitres,gain,zerovalue] = ak_rddata(PATH, FILENAME, SAMPLES2READ, shouldPlot);
N=1500;
plot(TIME(1:N),M(1:N,1))
xlabel('Time (s)'); ylabel('Voltage (mV)');
writeEPS('ecg_signal');
sfreq,bitres,gain,zerovalue
delta = (1/gain(1)) * (10^-3) %quantization step in Volts


%% Book figure [ecg_reconstructedsignal]: Original and reconstructed ECG signals with DCT of $N=32$
%  points and discarding 26 (high-frequency) coefficients. Therefore, the error is predominant in
%  high-frequency regions as indicated in the plot.
clf
x=M(1:250,1);
N=32;
Ainverse=octave_dctmtx(N); %dctmtx outputs matrices for the direct transform
A=inv(Ainverse); %DCT matrix
%simple example of encoding/decoding
K=6; %K is the number of coefficient that should be kept (the
%others are discarded)
X=ak_1dBlockCoding(x,Ainverse,K); %encoding
x2=ak_1dBlockDecoding(X,A,K); %decoding
%analysis
x=x(1:length(x2));
error = x-x2; %calculate the error
abscissa=(1:length(x2))/sfreq;
clf; %clear previous figure, if exists
h = plot(abscissa,x, abscissa,x2, abscissa,error); %show plots
ak_styleCurves(h);
grid on;
legend('original','reconstructed','error');
xlabel('Time (s)'); ylabel('Voltage (mV)');
writeEPS('ecg_reconstructedsignal','font12Only');

%rate distortion
%% Book figure [ecg_ratedistortion]: Performance of five DCT-based ECG coding schemes. The number of
%  points is varied $N \in \{4,8,32,64,128\}$ and $K=1,2,\ldots,N-1$. The larger $N$, the better the
%  coding performance but the higher the computational cost.
clf
[h1,signalPower]=ak_testBlockCodingRateDistortionCurve(4);
hold on
h2=ak_testBlockCodingRateDistortionCurve(8);
h3=ak_testBlockCodingRateDistortionCurve(32);
h4=ak_testBlockCodingRateDistortionCurve(64);
h5=ak_testBlockCodingRateDistortionCurve(128);
ak_styleCurves([h1 h2 h3 h4 h5]);
grid on;
makedatatip(h5,[10]) %example value
legend('N=4','8','32','64','128');

writeEPS('ecg_ratedistortion');

%estimate quantization SNR
RSR = signalPower / ((delta^2)/12)
RSRdB = 10 * log10(RSR) 

close all
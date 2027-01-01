clear all
%% Book figure [zeromean_randomsignal]: Waveform representation of a random signal with 100 samples
%  drawn from a Gaussian distribution $\calN(0,1)$.
clf
%use the state method for number generation and set seed to 1
randn('state',1);
N=100; %number of random samples
x=randn(1,N); %generate samples according to Gaussian distribution

plot(0:N-1, x);
xlabel('n'); ylabel('x[n]');
writeEPS('zeromean_randomsignal');

%% Book figure [simple_histogram]: Histogram of the signal in Fig. zeromean_randomsignal with 10
%  bins.
hist(x) %plot histogram with default values (e.g., 10 bins)
xlabel('x'); ylabel('# occurrences');
writeEPS('simple_histogram');

%use function that normalizes histogram
%% Book figure [normalized_simple_histogram]: PDF estimate from the histogram in Fig.
%  simple_histogram. The histogram values were divided by the product of the total number of samples
%  and bin width. A standard Gaussian PDF is superimposed for the sake of comparison.
B=10; %number of bins
[n2,x2] = ak_normalize_histogram(x,B);
%use range of [-3std, 3std] around the mean:
a=-3:0.1:3;
h = plot(x2,n2, a,octave_normpdf(a));
ak_styleCurves(h);
xlabel('x'); ylabel('likelihood');
legend('normalized histogram','Gaussian')
grid on
writeEPS('normalized_simple_histogram');

%with more samples, larger number of bins, new mean and variance
%% Book figure [normalized_histogram]: Comparison of normalized histogram and the correct Gaussian
%  $\calN(4,0.09)$ when using 10,000 samples and 100 bins. Note that the probability density can be
%  larger than one because it is a density, not a probability.
newMean=4;
newVariance=0.09;
N=10000; %number of random samples
x=sqrt(newVariance)*randn(1,N)+newMean;
B=100; %number of bins
[n2,x2] = ak_normalize_histogram(x,B);
a=newMean+(-3:0.1:3)*sqrt(newVariance);
h = plot(x2,n2, a,octave_normpdf(a,newMean,sqrt(newVariance)));
ak_styleCurves(h);
xlabel('x'); ylabel('likelihood');
legend('normalized histogram','Gaussian')
grid on
writeEPS('normalized_histogram');


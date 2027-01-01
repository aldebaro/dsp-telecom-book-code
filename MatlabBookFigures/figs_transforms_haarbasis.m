%generate figure with Haar basis functions
N=32;

mydir = pwd;
cd('../MatlabOctaveThirdPartyFunctions/');
Ah=haarmtx(N);
cd(mydir);
A=Ah'; %the inverse is the Hermitian

%%%%%%%% first basis %%%%%%
%% Book figure [firsthaarbasis]: The first four ($k=0,1,2,3$) and the last ($k=31$) basis functions
%  for a 32-point Haar. Note that the frequency increases with $k$.
clf
h = plot(0:N-1,A(:,[1 2 3 4 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Create legend
mylegend = legend('k=0','k=1','k=2','k=3','k=31');
set(mylegend,'Position',[0.354 0.1583 0.1554 0.1889]);

writeEPS('firsthaarbasis','font12Only');

%%%%%%%% last basis %%%%%%
%% Book figure [lasthaarbasis]: Basis functions $k=0,16$ (labeled $k=17$ in 1-based indexing in the
%  legend) and the last four ($k=28,29,30,31$) for a 32-point Haar. The support (range of non-zero
%  samples) of the last 16 functions ($k \ge 16$) is just two samples.
clf
h = plot(0:N-1,A(:,[1 17 N-3 N-2 N-1 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Create legend
mylegend = legend('k=0','k=17','k=28','k=29','k=30','k=31');
set(mylegend,'Position',[0.354 0.183 0.1554 0.1889]);

writeEPS('lasthaarbasis','font12Only');
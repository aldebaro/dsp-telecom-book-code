%generate figure with Haar basis functions
N=32;

mydir = pwd;
cd('../MatlabOctaveThirdPartyFunctions/');
Ah=haarmtx(N);
cd(mydir);
A=Ah'; %the inverse is the Hermitian

%%%%%%%% first basis %%%%%%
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
clf
h = plot(0:N-1,A(:,[1 17 N-3 N-2 N-1 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Create legend
mylegend = legend('k=0','k=17','k=28','k=29','k=30','k=31');
set(mylegend,'Position',[0.354 0.183 0.1554 0.1889]);

writeEPS('lasthaarbasis','font12Only');
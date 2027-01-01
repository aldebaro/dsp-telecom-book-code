%generate figure with DCT basis functions
N=32;

Ah=ak_dctmtx(N);
A=Ah'; %the inverse is the Hermitian
%% Book figure [dctbasis]: The first three ($k=0,1,2$) and the last ($k=31$) basis functions for a
%  32-point DCT. Note that the frequency increases with $k$.
clf
h = plot(0:N-1,A(:,[1 2 3 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Create legend
mylegend = legend('k=0','k=1','k=2','k=31');
set(mylegend,'Position',[0.7354 0.1583 0.1554 0.1889]);

writeEPS('dctbasis');
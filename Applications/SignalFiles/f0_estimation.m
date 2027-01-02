[y,Fs]=readwav('WeWereAway.wav');
Ts=1/Fs;
minF0Frequency=80; %frequência F0 mínima em Hz
maxF0Frequency=300; %frequência F0 mínima em Hz
minF0Period = 1/minF0Frequency; %F0 correspondente (s)
maxF0Period = 1/maxF0Frequency; %F0 correspondente (s)
Nbegin=round(maxF0Period/Ts);%número de defasagens (lags) para a freq. máx.
Nend=round(minF0Period/Ts); %número de defasagens (lags) para a freq. mín.
subplot(211); plot(Ts*[0:length(y)-1],y);
xlabel('time (s)'); ylabel('Signal y(t)')
[R,lags]=xcorr(y,Nend,'biased'); %ACF com defasagem (lag) máxima Nend
subplot(212); %autocorrelação com abscissa normalizada
plot(lags*Ts,R); xlabel('lag (s)');
ylabel('Autocorrelation of y(t)')
firstIndex = find(lags==Nbegin); %encontrar o índice da defasagem (lag)
Rpartial = R(firstIndex:end); %apenas a região de interesse
[Rmax, relative_index_max]=max(Rpartial);
%Rpartial era apenas parte de R, portanto é necessário recalcular o índice:
index_max = firstIndex - 1 + relative_index_max;
lag_max = lags(index_max); %obter a defasagem (lag) correspondente ao índice
hold on; %mostrar o ponto:
plot(lag_max*Ts,Rmax,'xr','markersize',20);
F0 = 1/(lag_max*Ts); %frequência F0 estimada (Hz)
fprintf('Rmax=%g lag_max=%g T=%g (s) Freq.=%g Hz\n',...
    Rmax,lag_max,lag_max*Ts,F0);
%t=0:Ts:2; soundsc(cos(2*pi*3*F0*t),Fs); %play freq. 3*F0

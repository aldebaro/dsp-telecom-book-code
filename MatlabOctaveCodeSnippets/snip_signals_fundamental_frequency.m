Fs=44100; %frequência de amostragem
Ts=1/Fs; %intervalo de amostragem
minF0Frequency=80; %frequência F0 mínima em Hz
maxF0Frequency=300; %frequência F0 máxima em Hz
maxF0Period = 1/minF0Frequency; %período F0 máximo (seg)
minF0Period = 1/maxF0Frequency; %período F0 mínimo (seg)
Nbegin=round(minF0Period/Ts);%número de defasagens (lags) para a freq. máx.
Nend=round(maxF0Period/Ts); %número de defasagens (lags) para a freq. mín.
if 0 %gravar som ou testar com cosseno de 300 Hz
    r = audiorecorder(Fs, 16, 1);%objeto audiorecorder
    disp('Started recording. Say a vowel a, e, i, o or u')
    recordblocking(r,2);%gravar 2 s e armazenar no objeto r
    disp('finished recording');
    y=double(getaudiodata(r, 'int16'));%obter os dados gravados
else %testar com um cosseno
    y=cos(2*pi*300*[0:2*Fs-1]*Ts); %300 Hz, duração de 2 s
end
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
t=0:Ts:2; soundsc(cos(2*pi*3*F0*t),Fs); %reproduz a freq. 3*F0


snip_appprobability_modulatednoise %gerar WGN modulado
x=X(:,1); %tomar uma realização
maxTau=3*P; %valor máximo de defasagem (lag) (P é o período da senoide)
numCycles=4*P; %a resolução do ciclo é então 2*pi/numCycles
[Cxx,alphas,lags]=ak_cyclicCorrelation(x,maxTau,numCycles);

onlyPositiveCycles=1; exclude0Alpha=1; %levar em conta apenas alpha>0
[peakValue,peakAlpha,peakLag] = ak_peakOfCyclicCorrelation(Cxx, ...
    alphas,lags,exclude0Alpha,onlyPositiveCycles); %obter o pico
WEstimated=peakAlpha/2; %frequência estimada em rad
phaseEstimated = angle(peakValue)/2; %fase em rad
phaseOffset=wrapToPi(Phc) - wrapToPi(phaseEstimated); %força [-pi,pi]
periodEstimated=round(2*pi/WEstimated); %estimar período (amostras)

disp(['Peak value=' num2str(abs(peakValue)) '*exp(' ...
    num2str(angle(peakValue)) 'j)'])
disp(['Period:  Correct=' num2str(P) ', Estimated=' ...
    num2str(periodEstimated) ' (samples)'])
disp(['Cycle:  Correct=' num2str(Wc) ', Estimated=' ...
    num2str(WEstimated) '(rad). Error=' num2str(Wc-WEstimated)])
disp(['Phase:  Correct=' num2str(Phc) ', Estimated=' ...
    num2str(phaseEstimated) '(rad). Error=' num2str(phaseOffset)])

%% Plotar gráficos
Cmag=abs(Cxx);
if 0 %queremos limpar a fase
    smallMagIndices = find(Cmag<max(Cmag(:))/1e2);
    Sphase(smallMagIndices)=0;
end

%imagesc(alpha,f,abs(S(1:nfft/2,:))),axis xy
mesh(lags,alphas,Cmag);
xlabel('lag l'); ylabel('cycle \alpha'); zlabel('|Cx|')
hold on
plot(peakLag,peakAlpha,'or','MarkerSize',15);
hold off

if abs(phaseOffset)>0.1 %o erro é tipicamente múltiplo de pi
    disp(['Phase offset dividided by pi = ' num2str(phaseOffset/pi)])
end
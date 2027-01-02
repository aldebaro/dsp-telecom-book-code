%Nota: dentro de cada quadro GSM há 8 slots de tempo de 576.92 ?s
%cada (por timeslot) (577 ?s em números redondos).
%folder='C:/gits/Latex/ak_dspbook/Code/Applications/GSM_PHY_Analysis/GSMSignalFiles/';
burstDurationInms=576.92e-3; %em ms

[r_original, information] = ak_getGSMDataFromFile(fileNumber,folder);
ak_step1a; %obter o sinal filtrado r

%decimar:
%Não há para BT=0.3, mas para BT=0.25, tem-se 99% da potência em
%0.86 Rsym e 99.9 em 1.09 Rsym e 99.99% em 1.37 Rsym
desiredBandwidth=1.5*SymbolRate;
[Interpolation,Decimation]=rat(desiredBandwidth/SampleRate);
r = resample(r,Interpolation,Decimation); %t está na taxa de símbolos
r=r(58:end); %remover o transitório
newFs = Interpolation*SampleRate/Decimation;
disp(['New sampling frequency: ' num2str(newFs)]);
samplingFrequency=newFs;
if 1 %Sintaxe do specgram da MathWorks
    nfft=1024;
    HanningWindowLength=190;
    noverlap=0; %HanningWindowLength-40;
    thresholdIndB=30;
    preemphasisCoefficient=0;
    verbosity=1;
    [b,f,t]=ak_specgramOriginalSyntax(r,nfft,...
        samplingFrequency,HanningWindowLength,noverlap,thresholdIndB,...
        preemphasisCoefficient, verbosity);
else %outro tipo de sintaxe (de ak_specgram)
    filterBWInHz=5000;
    windowShiftInms=burstDurationInms/4;
    thresholdIndB=40;
    preemphasisCoefficient=0;
    
    [b,f,t]=ak_specgram(r,samplingFrequency,filterBWInHz,...
        windowShiftInms,thresholdIndB,...
        preemphasisCoefficient);
end
figure(1)
imagesc(t*1000,f/1000,b);axis xy; colormap(jet)
xlabel('miliseconds'); ylabel('kHz');
colorbar
disp(['burstDurationInms: ' num2str(burstDurationInms)]);

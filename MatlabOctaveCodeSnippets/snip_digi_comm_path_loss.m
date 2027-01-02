hbs=53; %altura efetiva da antena da estação rádio base [m]
hms=1.5; %altura da antena da estação móvel [m]
freq=2000; %frequência [MHz]
category=1; %1: cidade de médio porte/suburbana ou 2: área metropolitana
dist=linspace(1,20,30); %distância entre antenas [km]
cost231PathLossdB = ak_pathLossCost231(hbs,hms,freq,dist,category);
freeSpaceLossdB=32.45+20*log10(dist)+20*log10(freq);%em km e MHz
clf; plot(dist,cost231PathLossdB,'rx-',dist,freeSpaceLossdB,'bo-');
xlabel('distance (km)'); ylabel('Path loss (dB)'), 
legend('COST Hata','Free space','Location','SouthEast'), grid
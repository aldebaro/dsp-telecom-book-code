g=[0.1 1e-10]; %magnitudes quadráticas do canal
deltaf = 4.13125e3; %BW do subcanal (emprestado do padrão ADSL)
N0 = 1e-17; %PSD do ruído em Watts/Hz, correspondendo a -140 dBm/Hz
noisePowerPerTone = N0 * deltaf; %potência do ruído em cada tom
totalPower=1e-3; %potência total (Watts) a ser compartilhada entre os tons
[powerPerTone,waterlevel,SNR]=ak_simplewaterfill(g,...
  noisePowerPerTone,totalPower) %solução fornecida por waterfilling
bitsPerTone = log2(1 + (powerPerTone.*g)/noisePowerPerTone) %bits

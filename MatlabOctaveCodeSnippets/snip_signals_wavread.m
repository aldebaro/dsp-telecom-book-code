%% Obter amostras usando fread e pulando o cabeçalho:
fp=fopen('c:/temp/myvoice.wav','rb'); %abre para leitura em binário
x=fread(fp,Inf,'int16'); %ler todas as amostras como 16 bits com sinal
fclose(fp);  %fechar o arquivo
x(1:22)=[]; %eliminar o cabeçalho de 44 bytes de um arquivo Microsoft RIFF
%% Agora usando readwav na pasta MatlabOctaveThirdPartyFunctions:
[x2,Fs,wmode,fidx]=readwav('c:/temp/myvoice.wav','r'); % amostras brutas
b = fidx (7); % núm. de bits por amostra
x2=double(x2); %converter inteiro para double para facilitar a manipulação
isequal(x,x2) %o resultado deve ser 1, indicando que os vetores são idênticos
%% Agora usando audioread do MATLAB (não disponível no Octave):
%[x3, fs] = audioread('c:/temp/myvoice.wav', 'native');
%isequal(x,x3) %o resultado deve ser 1, indicando que os vetores são idênticos
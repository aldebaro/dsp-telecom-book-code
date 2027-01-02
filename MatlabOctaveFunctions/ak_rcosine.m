function p=ak_rcosine(Fd,Fs,type_flag,r,delay)
% function p=ak_rcosine(Fd,Fs,type_flag,r,delay)
% Projetar um filtro cosseno elevado para sinais na frequência de amostragem Fs
% assumindo que os "símbolos" embutidos nos sinais têm taxa de baud Fd.
%   Fd: Taxa de símbolos (às vezes chamada de bauds)
%   Fs: Frequência de amostragem, onde Fs/Fd é o fator de "sobreamostragem"
%   type_flag: Instruções específicas de projeto do filtro
%   	'fir/normal'    Projeta filtro cosseno elevado regular (padrão)
%   	'fir/sqrt'      Projeta filtro raiz de cosseno elevado
%   r:          Fator de roll-off, o valor padrão é 0.5
%   delay:      Atraso de grupo em símbolos (não em amostras), valor padrão
%               é 3. O atraso de grupo e o fator de sobreamostragem L
%               determina a ordem do filtro P, onde P=2*delay*L + 1
%
% Informações adicionais:
%         http://en.wikipedia.org/wiki/Raised-cosine_filter
%         http://www.michael-joost.de/rrcfilter.pdf
%
% Exemplo de uso:
%    Fd = 8000; % Symbol rate (bauds)
%    Fs = 24000; % Sampling frequency (Hz)
%    r = 0.25; % Roll-off factor
%    P = 31; % Pulse duration in samples, an odd integer
%    L = Fs/Fd; %oversampling factor
%    delay = (P-1)/(2*L); %group delay in symbols for given P and L
%    %obs: atraso=5 símbolos, o que corresponde a L*5=6*5=30 amostras.
%    p = ak_rcosine(Fd,Fs,'fir/sqrt',r,delay); %square-root RC
% ou usar diretamente em "tempo discreto"
%    p = ak_rcosine(1,L,'fir/sqrt',r,delay); %square-root RC

%Estabelecer valores padrão:
if nargin < 5
    delay = 3; %atraso de grupo padrão
end
if nargin < 4
    r = 0.5; %fator de roll-off padrão
end
if nargin < 3 || isempty(type_flag)
    type_flag = 'fir/normal'; %o padrão é um RC normal (não raiz)
end

%Verifica a entrada (poderia incluir muitos outros testes, como delay > 0, etc.)
if ~isequal(type_flag,'fir/normal') && ~isequal(type_flag,'fir/sqrt')
    error('Supports only type_flag equals fir/normal or fir/sqrt')
end

L = Fs/Fd; %fator de sobreamostragem
if (ceil(L)~=L) || (L<=1) || ~isreal(L)
    error('Oversampling Fs/Fd must be an integer greater than 1.')
end
if ceil(delay) ~= delay
    error('Delay (which is in samples) must be an integer number!')
end
n = -delay*L:delay*L; %Instantes de amostragem

if isequal(type_flag,'fir/normal')
    p = (sin(pi*n/L)./(pi*n/L)).*(cos(r*pi*n/L) ./ ...
        (1-(2*r*n/L).^2));
    p(1:L:end)=0; %corrigir erros numéricos: forçar zeros
    %p tem singularidade em t=0 e pode ter em
    %n=L/(2r) and -L/(2r) in case they are integers
    centralSample = delay*L+1; %correspondente a t=0
    p(centralSample)=1; %recuperar o valor devido a 0/0
    indexWithValue = find(abs(n - L/(2*r)) < sqrt(eps),1,'last');
    if ~isempty(indexWithValue) %corrigir singularidades
        temp=(sin(pi/(2*r))./(pi/(2*r)))*pi/4; %pela regra de L'Hospital
        p(indexWithValue) = temp; %amostrar na singularidade n=L/(2r)
        p(centralSample-(indexWithValue-(centralSample))) = temp;
    end
elseif isequal(type_flag,'fir/sqrt')
    %Note que o firrcos.m da Mathwork usa outras equações e estratégias
    %para lidar com erros numéricos.
    p = (sin(pi*n/L*(1-r)) + ...
        4*r*n/L.*cos(pi*n/L*(1+r)))./(pi*n/L.*(1-(4*r*n/L).^2));
    %p tem 3 singularidades: em t=0, 1/(4r) e -1/(4r)
    centralSample = delay*L+1; %correspondente a t=0
    p(centralSample)= (1-r)+4*r/pi; %recuperar o valor em t=0
    indexWithValue = find(abs(n - L/(4*r)) < sqrt(eps),1,'last');
    if ~isempty(indexWithValue)
        temp = r/sqrt(2)*((1+2/pi)*sin(pi/(4*r))+...
            (1-2/pi)*cos(pi/(4*r))); %corrigir o valor em +/- 1/(4r)
        p(indexWithValue) = temp; %amostrar em 1/(4r), e t=-1/(4r):
        p(centralSample-(indexWithValue-(centralSample))) = temp;
    end
    p=p./sqrt(sum(p.^2)); %Normalização para energia unitária
end
